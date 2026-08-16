[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateSet('topic', 'difficulty', 'decision', 'error', 'resolution', 'experiment', 'next-step')]
    [string]$Type,

    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$Topic,

    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$Description,

    [string]$RepositoryRoot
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

$eventsPath = Join-Path $root $session.artifacts.events
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $eventsPath) | Out-Null
$event = [ordered]@{
    schemaVersion = 1
    sessionId = $session.id
    timestamp = Get-IsoTimestamp
    type = $Type
    topic = Protect-StudyText $Topic
    description = Protect-StudyText $Description
}

$event | ConvertTo-Json -Compress | Add-Content -LiteralPath $eventsPath -Encoding utf8
Write-Host "Recorded $Type event for '$Topic'."
