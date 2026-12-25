# Run on the Oracle host using an OS-authenticated Oracle administrator account.
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('configure', 'level0', 'level1', 'archivelog', 'verify')]
    [string]$Mode,
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[A-Za-z0-9_]+$')]
    [string]$OracleSid,
    [Parameter(Mandatory = $true)]
    [string]$BackupDirectory,
    [switch]$CheckSyntax
)
$ErrorActionPreference = 'Stop'
# Limit the template value to a local Windows path with no RMAN metacharacters.
if ($BackupDirectory -notmatch '^[A-Za-z]:[\\/][A-Za-z0-9_ .\\/-]+$') {
    throw 'Use an absolute local Windows directory with letters, digits, spaces, _, - and dots.'
}
$backupPath = (Resolve-Path -LiteralPath $BackupDirectory).ProviderPath
if (-not (Test-Path -LiteralPath $backupPath -PathType Container)) {
    throw 'BackupDirectory must be an existing directory on the Oracle host.'
}
$rman = (Get-Command rman.exe -ErrorAction Stop).Source
$template = Join-Path $PSScriptRoot "rman/$Mode.rman"
$logDirectory = Join-Path $backupPath 'logs'
New-Item -ItemType Directory -Path $logDirectory -Force | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss_fff'
$jobName = "${Mode}_${stamp}_$PID"
$commandFile = Join-Path $logDirectory "$jobName.rman"
$logFile = Join-Path $logDirectory "$jobName.log"
$contents = (Get-Content -LiteralPath $template -Raw).Replace('&1', $backupPath.Replace('\', '/'))
[System.IO.File]::WriteAllText($commandFile, $contents, [System.Text.Encoding]::ASCII)
$previousSid = $env:ORACLE_SID
try {
    $env:ORACLE_SID = $OracleSid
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
}
