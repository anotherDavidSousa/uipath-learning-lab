[CmdletBinding()]
param(
    [string]$Topic = '',
    [string]$Project = '',
    [string]$RepositoryRoot
)

. (Join-Path $PSScriptRoot 'common.ps1')

$root = Get-LabRoot -RepositoryRoot $RepositoryRoot
$studyRoot = Join-Path $root '.study'
$sessionPath = Join-Path $studyRoot 'session.json'

if (Test-Path -LiteralPath $sessionPath) {
    $existing = Get-Content -Raw -LiteralPath $sessionPath | ConvertFrom-Json
    if ($existing.state -eq 'active') {
        throw "Study session '$($existing.id)' is already active. Finish it before starting another session."
    }
}

$insideRepo = Invoke-LabGit -Root $root -Arguments @('rev-parse', '--is-inside-work-tree') -AllowFailure
if ($insideRepo.ExitCode -ne 0) {
    throw "The selected repository root is not a Git work tree: $root"
}

$startedAt = [DateTimeOffset]::Now
$sessionId = $startedAt.ToString('yyyyMMdd-HHmmss')
$branchResult = Invoke-LabGit -Root $root -Arguments @('branch', '--show-current') -AllowFailure
$commitResult = Invoke-LabGit -Root $root -Arguments @('rev-parse', 'HEAD') -AllowFailure
$statusResult = Invoke-LabGit -Root $root -Arguments @('status', '--porcelain=v1') -AllowFailure

$gitDirectory = Join-Path $root '.git'
$uipathFiles = @(
    Get-ChildItem -LiteralPath $root -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object {
            $_.FullName -notlike "$gitDirectory*" -and
            ($_.Extension -eq '.xaml' -or $_.Name -eq 'project.json')
        } |
        ForEach-Object { [System.IO.Path]::GetRelativePath($root, $_.FullName).Replace('\', '/') } |
        Sort-Object
)

$sessionDirectory = Join-Path $studyRoot (Join-Path 'sessions' $sessionId)
New-Item -ItemType Directory -Force -Path $sessionDirectory | Out-Null

$session = [ordered]@{
    schemaVersion = 1
    id = $sessionId
    topic = $Topic
    project = $Project
    startedAt = $startedAt.ToString('o')
    completedAt = $null
    state = 'active'
    git = [ordered]@{
        branch = if ($branchResult.ExitCode -eq 0) { $branchResult.Output -join '' } else { $null }
        baseCommit = if ($commitResult.ExitCode -eq 0) { $commitResult.Output -join '' } else { $null }
        initialStatus = @($statusResult.Output)
    }
    uipathFilesAtStart = $uipathFiles
    artifacts = [ordered]@{
        events = ".study/sessions/$sessionId/events.jsonl"
        evidence = ".study/sessions/$sessionId/evidence.json"
        chroniclerPrompt = ".study/sessions/$sessionId/chronicler-prompt.md"
    }
}

Write-JsonFile -Path $sessionPath -Value $session
Write-Host "Study session started: $sessionId"
if ($Topic) { Write-Host "Topic: $Topic" }
if ($Project) { Write-Host "Project: $Project" }
Write-Host 'Use record-study-event.ps1 for meaningful difficulties, decisions, and resolutions.'
