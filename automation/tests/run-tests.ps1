[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$automationRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("uipath-learning-lab-tests-" + [guid]::NewGuid().ToString('N'))
$repo = Join-Path $tempRoot 'repo'
$logs = Join-Path $tempRoot 'logs'
$passed = 0

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { throw "Assertion failed: $Message" }
    $script:passed++
}

function Invoke-TestScript {
    param([string]$Name, [string[]]$Arguments)
    $scriptPath = Join-Path $automationRoot $Name
    $output = & pwsh -NoProfile -File $scriptPath @Arguments 2>&1
    [pscustomobject]@{ ExitCode = $LASTEXITCODE; Output = @($output) }
}

try {
    New-Item -ItemType Directory -Force -Path $repo, $logs | Out-Null
    & git -C $repo init -b main | Out-Null
    & git -C $repo config user.email 'test@example.invalid'
    & git -C $repo config user.name 'Study Automation Test'
    'baseline' | Set-Content -LiteralPath (Join-Path $repo 'README.md')
    & git -C $repo add README.md
    & git -C $repo commit -m baseline | Out-Null

    $missingFinish = Invoke-TestScript 'study-finish.ps1' @('-RepositoryRoot', $repo, '-UiPathLogPath', $logs)
    Assert-True ($missingFinish.ExitCode -ne 0) 'Finishing without an active session must fail.'

    $start = Invoke-TestScript 'study-start.ps1' @('-RepositoryRoot', $repo, '-Topic', 'Arguments', '-Project', '001-arguments')
    Assert-True ($start.ExitCode -eq 0) 'A session should start successfully.'
    Assert-True (Test-Path (Join-Path $repo '.study/session.json')) 'session.json should be created.'

    $secondStart = Invoke-TestScript 'study-start.ps1' @('-RepositoryRoot', $repo)
    Assert-True ($secondStart.ExitCode -ne 0) 'A second active session must be rejected.'

    $badEvent = Invoke-TestScript 'record-study-event.ps1' @('-RepositoryRoot', $repo, '-Type', 'invalid', '-Topic', 'Arguments', '-Description', 'invalid')
    Assert-True ($badEvent.ExitCode -ne 0) 'An invalid event type must be rejected.'

    $goodEvent = Invoke-TestScript 'record-study-event.ps1' @('-RepositoryRoot', $repo, '-Type', 'difficulty', '-Topic', 'Arguments', '-Description', 'Understanding In and Out')
    Assert-True ($goodEvent.ExitCode -eq 0) 'A valid event should be recorded.'

    $projectDir = Join-Path $repo 'projects/001-arguments'
    New-Item -ItemType Directory -Force -Path $projectDir | Out-Null
    '{"name":"arguments"}' | Set-Content -LiteralPath (Join-Path $projectDir 'project.json')
    '<Activity />' | Set-Content -LiteralPath (Join-Path $projectDir 'Main.xaml')
    $unicodeProjectDir = Join-Path $repo 'projects/002-automação'
    New-Item -ItemType Directory -Force -Path $unicodeProjectDir | Out-Null
    '<Activity />' | Set-Content -LiteralPath (Join-Path $unicodeProjectDir 'Main.xaml')
    $now = [DateTimeOffset]::Now.ToString('o')
    @(
        "$now ERROR SelectorNotFoundException path=C:\Users\PrivateUser\secret"
        "$now SUCCESS Workflow completed"
    ) | Set-Content -LiteralPath (Join-Path $logs 'Execution.log')

    $finish = Invoke-TestScript 'study-finish.ps1' @('-RepositoryRoot', $repo, '-UiPathLogPath', $logs)
    if ($finish.ExitCode -ne 0) { $finish.Output | Write-Host }
    Assert-True ($finish.ExitCode -eq 0) 'A session with changes and logs should finish.'

    $session = Get-Content -Raw (Join-Path $repo '.study/session.json') | ConvertFrom-Json
    $evidencePath = Join-Path $repo $session.artifacts.evidence
    $promptPath = Join-Path $repo $session.artifacts.chroniclerPrompt
    Assert-True (Test-Path $evidencePath) 'evidence.json should be generated.'
    Assert-True (Test-Path $promptPath) 'chronicler-prompt.md should be generated.'
    $evidence = Get-Content -Raw $evidencePath | ConvertFrom-Json
    Assert-True ($evidence.uipath.changedFiles.Count -eq 3) 'UiPath changes, including paths with non-ASCII characters, should be detected.'
    Assert-True ($evidence.uipath.logs.executionSummary.errors -eq 1) 'One error should be summarized.'
    Assert-True ($evidence.uipath.logs.executionSummary.successes -eq 1) 'One success should be summarized.'
    Assert-True (($evidence | ConvertTo-Json -Depth 20) -notmatch 'PrivateUser') 'User paths should be redacted.'

    $secondSession = Invoke-TestScript 'study-start.ps1' @('-RepositoryRoot', $repo, '-Topic', 'No logs')
    Assert-True ($secondSession.ExitCode -eq 0) 'A new session should start after completion.'
    $missingLogPath = Join-Path $tempRoot 'missing-logs'
    $partialFinish = Invoke-TestScript 'study-finish.ps1' @('-RepositoryRoot', $repo, '-UiPathLogPath', $missingLogPath)
    if ($partialFinish.ExitCode -ne 0) { $partialFinish.Output | Write-Host }
    Assert-True ($partialFinish.ExitCode -eq 0) 'Missing logs should not discard the session.'
    $latest = Get-Content -Raw (Join-Path $repo '.study/session.json') | ConvertFrom-Json
    $partialEvidence = Get-Content -Raw (Join-Path $repo $latest.artifacts.evidence) | ConvertFrom-Json
    Assert-True ($partialEvidence.warnings.Count -gt 0) 'Missing logs should create a warning.'

    Write-Host "All $passed assertions passed."
}
finally {
    if (Test-Path -LiteralPath $tempRoot) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force
    }
}
