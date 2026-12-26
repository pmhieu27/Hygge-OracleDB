# Parse configuration as data, never as PowerShell code.
function Read-DotEnv {
    param([Parameter(Mandatory = $true)][string]$Path)
    $values = @{}
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $values }
    $lineNumber = 0
    foreach ($line in Get-Content -LiteralPath $Path -Encoding UTF8) {
        $lineNumber++
        $text = $line.Trim()
        if (-not $text -or $text.StartsWith('#')) { continue }
        if ($text -notmatch '^([A-Z][A-Z0-9_]*)\s*=\s*(.*)$') {
            throw "Invalid .env entry at line $lineNumber. Use KEY=VALUE."
        }
        $key = $Matches[1]
        $value = $Matches[2].Trim()
        if ($value.StartsWith('"') -or $value.StartsWith("'")) {
            if ($value.Length -lt 2 -or $value[-1] -ne $value[0]) {
                throw "Unmatched .env quotes at line $lineNumber."
            }
            $value = $value.Substring(1, $value.Length - 2)
        }
        if ($values.ContainsKey($key)) { throw "Duplicate .env key: $key" }
        $values[$key] = $value
    }
    return $values
}
