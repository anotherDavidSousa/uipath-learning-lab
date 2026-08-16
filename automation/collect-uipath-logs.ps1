[CmdletBinding()]
param(
    [Parameter(Mandatory)][DateTimeOffset]$Since,
    [string]$LogPath = (Join-Path $env:LOCALAPPDATA 'UiPath\Logs'),
    [string]$OutputPath,
    [int]$MaximumEntries = 500
)

. (Join-Path $PSScriptRoot 'common.ps1')

$warnings = [System.Collections.Generic.List[string]]::new()
$entries = [System.Collections.Generic.List[object]]::new()
$filesScanned = 0

if (-not (Test-Path -LiteralPath $LogPath)) {
    $warnings.Add('UiPath log directory was not found; the session evidence is partial.')
}
else {
    $candidateFiles = @(
        Get-ChildItem -LiteralPath $LogPath -File -Recurse -ErrorAction SilentlyContinue |
            Where-Object { $_.LastWriteTime -ge $Since.LocalDateTime } |
            Sort-Object LastWriteTime
    )

    foreach ($file in $candidateFiles) {
        $filesScanned++
        foreach ($line in (Get-Content -LiteralPath $file.FullName -ErrorAction SilentlyContinue)) {
            if ($entries.Count -ge $MaximumEntries) { break }

            $timestamp = $null
            if ($line -match '(?<timestamp>\d{4}-\d{2}-\d{2}[T ][0-9:.+-]+)') {
                $parsed = [DateTimeOffset]::MinValue
                if ([DateTimeOffset]::TryParse($Matches.timestamp, [ref]$parsed)) {
                    $timestamp = $parsed
                    if ($parsed -lt $Since) { continue }
                }
            }

            $severity = if ($line -match '(?i)\b(fatal|error|exception)\b') {
                'error'
            }
            elseif ($line -match '(?i)\bwarn(?:ing)?\b') {
                'warning'
            }
            elseif ($line -match '(?i)\b(success|completed|finished)\b') {
                'success'
            }
            else {
                $null
            }

            if ($severity) {
                $entries.Add([ordered]@{
                    timestamp = if ($timestamp) { $timestamp.ToString('o') } else { $null }
                    severity = $severity
                    source = $file.Name
                    message = Protect-StudyText $line
                })
            }
        }
        if ($entries.Count -ge $MaximumEntries) { break }
    }

    if ($entries.Count -ge $MaximumEntries) {
        $warnings.Add("Log summary was limited to $MaximumEntries relevant entries.")
    }
}

$result = [ordered]@{
    schemaVersion = 1
    since = $Since.ToString('o')
    filesScanned = $filesScanned
    executionSummary = [ordered]@{
        relevantEntries = $entries.Count
        errors = @($entries | Where-Object severity -eq 'error').Count
        warnings = @($entries | Where-Object severity -eq 'warning').Count
        successes = @($entries | Where-Object severity -eq 'success').Count
    }
    entries = @($entries)
    warnings = @($warnings)
}

if ($OutputPath) {
    Write-JsonFile -Path $OutputPath -Value $result
}

[pscustomobject]$result
