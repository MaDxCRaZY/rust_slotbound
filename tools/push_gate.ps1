<#
.SYNOPSIS
Wait until the current commit is confirmed on the remote, notify, then
optionally commit and push the next set of changes (and confirm that too).

.EXAMPLE
.\tools\push_gate.ps1
    Wait for the current HEAD to appear on origin/master and beep when it does.

.EXAMPLE
.\tools\push_gate.ps1 -CommitMessage "vendor luajit + compile guide"
    Wait for the current HEAD, notify, then git add -A / commit / push that
    message, wait for the NEW commit to appear on the remote, and notify again.

.NOTES
Uses only git and the credentials already configured on this machine.
#>
param(
    [string]$Repo = (Split-Path $PSScriptRoot -Parent),
    [string]$Remote = 'origin',
    [string]$Branch = 'master',
    [string]$CommitMessage = '',
    [int]$WaitSeconds = 900,
    [int]$PollSeconds = 5
)

# Git writes progress/warnings to stderr; do not let PowerShell turn those into
# terminating errors. Every git call below checks $LASTEXITCODE explicitly.
$ErrorActionPreference = 'Continue'

function Get-LocalSha {
    (git -C $Repo rev-parse HEAD 2>$null).Trim()
}

function Get-RemoteSha {
    $line = git -C $Repo ls-remote $Remote "refs/heads/$Branch" 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $line) { return $null }
    ($line -split '\s+')[0]
}

function Wait-ForRemote([string]$Sha, [string]$Label) {
    $sw = [Diagnostics.Stopwatch]::StartNew()
    while ($true) {
        $remoteSha = Get-RemoteSha
        if ($remoteSha -eq $Sha) {
            Write-Host "[PUSH-GATE] CONFIRMED $Label $Sha is on $Remote/$Branch"
            try { [Console]::Beep(880, 150); [Console]::Beep(1175, 250) } catch {}
            return
        }
        if ($sw.Elapsed.TotalSeconds -ge $WaitSeconds) {
            throw "[PUSH-GATE] TIMEOUT after $WaitSeconds s: $Label $Sha not on $Remote/$Branch (remote=$remoteSha)"
        }
        Write-Host "[PUSH-GATE] waiting for $Label $Sha ... $([int]$sw.Elapsed.TotalSeconds)s"
        Start-Sleep -Seconds $PollSeconds
    }
}

$current = Get-LocalSha
if (-not $current) { throw '[PUSH-GATE] no local HEAD' }
Write-Host "[PUSH-GATE] local HEAD=$current branch=$Branch remote=$Remote"

# Phase 1: make sure the current commit is actually pushed before touching anything else.
Wait-ForRemote $current 'current commit'

if (-not $CommitMessage) {
    Write-Host '[PUSH-GATE] no -CommitMessage supplied; stopping after confirmation.'
    return
}

# Phase 2: commit and push the next change set.
git -C $Repo add -A 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) { throw '[PUSH-GATE] git add failed' }
$pending = (git -C $Repo status --porcelain)
if (-not $pending) {
    Write-Host '[PUSH-GATE] nothing to commit; working tree clean.'
    return
}

$out = git -C $Repo -c user.name='MaDxCRaZY' -c user.email='priyanshusingh0831@gmail.com' commit -m $CommitMessage 2>&1
if ($LASTEXITCODE -ne 0) { throw "[PUSH-GATE] commit failed:`n$out" }
$next = Get-LocalSha
Write-Host "[PUSH-GATE] committed $next : $CommitMessage"

$out = git -C $Repo push $Remote "$Branch" 2>&1
if ($LASTEXITCODE -ne 0) { throw "[PUSH-GATE] push failed:`n$out" }
Write-Host "[PUSH-GATE] push issued for $next"

# Phase 3: confirm the next commit landed too.
Wait-ForRemote $next 'next commit'
Write-Host '[PUSH-GATE] DONE: both commits verified on remote.'
