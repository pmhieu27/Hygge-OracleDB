# Run on the Oracle host using an OS-authenticated Oracle administrator account.
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('configure', 'level0', 'level1', 'archivelog', 'verify')]
    [string]$Mode,
    [string]$OracleSid,
    [string]$BackupDirectory,
    [string]$OracleHome,
    [int]$RetentionDays,
    [string]$EnvFile = (Join-Path $PSScriptRoot '../.env'),
    [switch]$CheckSyntax
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '../scripts/read-env.ps1')
if ($PSBoundParameters.ContainsKey('EnvFile') -and -not (Test-Path -LiteralPath $EnvFile -PathType Leaf)) {
    throw 'The specified EnvFile does not exist.'
}
$config = Read-DotEnv -Path $EnvFile
# Explicit parameters > .env > current process environment.
if (-not $PSBoundParameters.ContainsKey('OracleSid')) {
    $OracleSid = if ($config['ORACLE_SID']) { $config['ORACLE_SID'] } else { $env:ORACLE_SID }
}
if (-not $PSBoundParameters.ContainsKey('OracleHome')) {
    $OracleHome = if ($config['ORACLE_HOME']) { $config['ORACLE_HOME'] } else { $env:ORACLE_HOME }
}
if (-not $PSBoundParameters.ContainsKey('BackupDirectory')) {
    $BackupDirectory = if ($config['BACKUP_DIRECTORY']) { $config['BACKUP_DIRECTORY'] } else { $env:BACKUP_DIRECTORY }
}
if (-not $PSBoundParameters.ContainsKey('RetentionDays')) {
    $retentionValue = if ($config['RMAN_RETENTION_DAYS']) { $config['RMAN_RETENTION_DAYS'] } else { $env:RMAN_RETENTION_DAYS }
    if (-not $retentionValue) { $retentionValue = '7' }
    if (-not [int]::TryParse($retentionValue, [ref]$RetentionDays)) { throw 'RMAN_RETENTION_DAYS must be an integer.' }
}
if ($OracleSid -notmatch '^[A-Za-z0-9_]+$') { throw 'Set a valid ORACLE_SID or pass -OracleSid.' }
if ($RetentionDays -lt 1 -or $RetentionDays -gt 3650) { throw 'RetentionDays must be between 1 and 3650.' }
# Limit the template value to a local Windows path with no RMAN metacharacters.
if ($BackupDirectory -notmatch '^[A-Za-z]:[\\/][A-Za-z0-9_ .\\/-]+$') {
    throw 'Use an absolute local Windows directory with letters, digits, spaces, _, - and dots.'
}
$backupPath = (Resolve-Path -LiteralPath $BackupDirectory).ProviderPath
if (-not (Test-Path -LiteralPath $backupPath -PathType Container)) {
    throw 'BackupDirectory must be an existing directory on the Oracle host.'
}
if ($OracleHome) {
    $rman = Join-Path $OracleHome 'bin/rman.exe'
    if (-not (Test-Path -LiteralPath $rman -PathType Leaf)) { throw 'ORACLE_HOME must contain bin/rman.exe.' }
} else {
    $rman = (Get-Command rman.exe -ErrorAction Stop).Source
    $OracleHome = Split-Path (Split-Path $rman -Parent) -Parent
}
$template = Join-Path $PSScriptRoot "rman/$Mode.rman"
$logDirectory = Join-Path $backupPath 'logs'
New-Item -ItemType Directory -Path $logDirectory -Force | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss_fff'
$jobName = "${Mode}_${stamp}_$PID"
$commandFile = Join-Path $logDirectory "$jobName.rman"
$logFile = Join-Path $logDirectory "$jobName.log"
$contents = (Get-Content -LiteralPath $template -Raw).Replace('&1', $backupPath.Replace('\', '/'))
$contents = $contents.Replace('&2', [string]$RetentionDays)
[System.IO.File]::WriteAllText($commandFile, $contents, [System.Text.Encoding]::ASCII)
$previousSid = $env:ORACLE_SID
$previousOracleHome = $env:ORACLE_HOME
try {
    $env:ORACLE_SID = $OracleSid
    $env:ORACLE_HOME = $OracleHome
    # RMAN receives quoted filenames even when the checkout/destination contains spaces.
    $rmanArgs = @("cmdfile='$commandFile'", "log='$logFile'")
    if ($CheckSyntax) { $rmanArgs = @('checksyntax') + $rmanArgs }
    else { $rmanArgs = @('target', '/') + $rmanArgs }
    & $rman @rmanArgs
    $result = $LASTEXITCODE
    Write-Output "RMAN log: $logFile"
    if ($result -ne 0) { throw "RMAN failed with exit code $result. Inspect $logFile" }
}
finally {
    $env:ORACLE_SID = $previousSid
    $env:ORACLE_HOME = $previousOracleHome
}
