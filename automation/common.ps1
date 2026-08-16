Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-LabRoot {
    param([string]$RepositoryRoot)

    if ($RepositoryRoot) {
        return [System.IO.Path]::GetFullPath($RepositoryRoot)
    }

    return [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
}

function Get-IsoTimestamp {
    return [DateTimeOffset]::Now.ToString('o')
}

function Invoke-LabGit {
    param(
        [Parameter(Mandatory)][string]$Root,
        [Parameter(Mandatory)][string[]]$Arguments,
        [switch]$AllowFailure
    )

    # Keep non-ASCII paths readable so evidence collection can match them to
    # files on disk instead of receiving Git's escaped representation.
    $output = & git -c core.quotePath=false -C $Root @Arguments 2>&1
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0 -and -not $AllowFailure) {
        throw "Git command failed: git $($Arguments -join ' ')`n$($output -join [Environment]::NewLine)"
    }

    [pscustomobject]@{
        ExitCode = $exitCode
        Output = @($output | ForEach-Object { $_.ToString() })
    }
}

function Write-JsonFile {
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)]$Value,
        [int]$Depth = 12
    )

    $parent = Split-Path -Parent $Path
    if ($parent) {
        New-Item -ItemType Directory -Force -Path $parent | Out-Null
    }
    $Value | ConvertTo-Json -Depth $Depth | Set-Content -LiteralPath $Path -Encoding utf8
}

function Protect-StudyText {
    param([AllowNull()][string]$Text)

    if ($null -eq $Text) { return $null }

    $safe = $Text
    $safe = $safe -replace '(?i)(authorization\s*[:=]\s*(?:bearer\s+)?)[^\s,;]+', '$1[REDACTED]'
    $safe = $safe -replace '(?i)((?:password|passwd|pwd|token|secret|api[_-]?key|connectionstring)\s*[:=]\s*)[^\s,;]+', '$1[REDACTED]'
    $safe = $safe -replace '(?i)Bearer\s+[A-Za-z0-9._~+/=-]+', 'Bearer [REDACTED]'
    $safe = $safe -replace '(?i)[A-Z]:\\Users\\[^\\\s]+', '[USER_HOME]'
    $safe = $safe -replace '(?i)\\\\[^\\\s]+\\[^\s]+', '[NETWORK_PATH]'
    return $safe
}
