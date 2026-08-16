[CmdletBinding()]
param(
    [string]$RepositoryRoot,
    [string]$UiPathLogPath
)

. (Join-Path $PSScriptRoot 'common.ps1')

$root = Get-LabRoot -RepositoryRoot $RepositoryRoot
$sessionPath = Join-Path $root '.study/session.json'
if (-not (Test-Path -LiteralPath $sessionPath)) {
    throw 'No study session exists. Run study-start.ps1 first.'
}

$session = Get-Content -Raw -LiteralPath $sessionPath | ConvertFrom-Json
if ($session.state -ne 'active') {
    throw 'No active study session exists. Run study-start.ps1 first.'
}

$warnings = [System.Collections.Generic.List[string]]::new()
$status = Invoke-LabGit -Root $root -Arguments @('status', '--porcelain=v1') -AllowFailure
$diffStat = Invoke-LabGit -Root $root -Arguments @('diff', '--stat', '--', '.') -AllowFailure
$nameStatus = Invoke-LabGit -Root $root -Arguments @('diff', '--name-status', '--', '.') -AllowFailure
$untracked = Invoke-LabGit -Root $root -Arguments @('ls-files', '--others', '--exclude-standard') -AllowFailure

foreach ($result in @($status, $diffStat, $nameStatus, $untracked)) {
    if ($result.ExitCode -ne 0) {
        $warnings.Add('One or more Git evidence commands failed; Git evidence is partial.')
        break
    }
}

$changedPaths = [System.Collections.Generic.List[string]]::new()
foreach ($line in $status.Output) {
    if ($line.Length -gt 3) {
        $path = $line.Substring(3).Trim()
        if ($path -match ' -> ') { $path = ($path -split ' -> ')[-1] }
        $changedPaths.Add($path.Replace('\', '/'))
    }
}

$candidateFiles = @(
    $nameStatus.Output | ForEach-Object {
        if ($_ -match '^\S+\s+(.+)$') { $Matches[1].Trim().Replace('\', '/') }
    }
    $untracked.Output | ForEach-Object { $_.Trim().Replace('\', '/') }
)
$uipathChanges = @($candidateFiles | Where-Object { $_ -match '(?i)(^|/)(project\.json|[^/]+\.xaml)$' } | Sort-Object -Unique)
$events = @()
$eventsPath = Join-Path $root $session.artifacts.events
if (Test-Path -LiteralPath $eventsPath) {
    $events = @(
        Get-Content -LiteralPath $eventsPath |
            Where-Object { $_.Trim() } |
            ForEach-Object { $_ | ConvertFrom-Json }
    )
}

$sessionStart = if ($session.startedAt -is [DateTimeOffset]) {
    $session.startedAt
}
elseif ($session.startedAt -is [DateTime]) {
    [DateTimeOffset]::new($session.startedAt)
}
else {
    [DateTimeOffset]::Parse(
        [string]$session.startedAt,
        [System.Globalization.CultureInfo]::InvariantCulture,
        [System.Globalization.DateTimeStyles]::RoundtripKind
    )
}
$logArguments = @{ Since = $sessionStart }
if ($UiPathLogPath) { $logArguments.LogPath = $UiPathLogPath }
$logEvidence = & (Join-Path $PSScriptRoot 'collect-uipath-logs.ps1') @logArguments
foreach ($warning in $logEvidence.warnings) { $warnings.Add($warning) }

$completedAt = Get-IsoTimestamp
$evidence = [ordered]@{
    schemaVersion = 1
    session = [ordered]@{
        id = $session.id
        topic = $session.topic
        project = $session.project
        startedAt = $session.startedAt
        completedAt = $completedAt
        branch = $session.git.branch
        baseCommit = $session.git.baseCommit
    }
    git = [ordered]@{
        status = @($status.Output | ForEach-Object { Protect-StudyText $_ })
        diffStat = @($diffStat.Output | ForEach-Object { Protect-StudyText $_ })
        nameStatus = @($nameStatus.Output | ForEach-Object { Protect-StudyText $_ })
        untrackedFiles = @($untracked.Output | ForEach-Object { Protect-StudyText $_ })
        changedPaths = @($changedPaths | ForEach-Object { Protect-StudyText $_ })
    }
    uipath = [ordered]@{
        changedFiles = $uipathChanges
        logs = $logEvidence
    }
    events = $events
    privacy = [ordered]@{
        rawLogsIncluded = $false
        diffContentIncluded = $false
        reviewRequired = $true
    }
    warnings = @($warnings | Sort-Object -Unique)
}

$evidencePath = Join-Path $root $session.artifacts.evidence
Write-JsonFile -Path $evidencePath -Value $evidence -Depth 20

$promptPath = Join-Path $root $session.artifacts.chroniclerPrompt
$prompt = @"
# Learning Chronicler request

Finalize study session $($session.id) according to `AGENTS.md`.

1. Read `.study/sessions/$($session.id)/evidence.json`.
2. Inspect the current Git status and diff directly; do not trust generated summaries alone.
3. Update only public documentation supported by evidence.
4. Do not copy raw logs, local paths, credentials, personal data, or raw conversations.
5. Show `git diff` for human review.
6. Do not commit and do not push.
"@
$prompt | Set-Content -LiteralPath $promptPath -Encoding utf8

$session.state = 'completed'
$session.completedAt = $completedAt
Write-JsonFile -Path $sessionPath -Value $session -Depth 12

Write-Host "Study session completed: $($session.id)"
Write-Host "Evidence: .study/sessions/$($session.id)/evidence.json"
Write-Host "Prompt: .study/sessions/$($session.id)/chronicler-prompt.md"
Write-Host ''
Write-Host 'Next: ask Codex to read the generated prompt and finalize the session.'
Write-Host 'Then review git diff before any commit. Push only with explicit authorization.'
