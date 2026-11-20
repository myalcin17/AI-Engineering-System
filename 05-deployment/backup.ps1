[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$ClaudeHome = (Join-Path $HOME '.claude'),
    [string]$BackupRoot = (Join-Path $HOME 'AI-Engineering-System-Backups')
)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $ClaudeHome)) {
    Write-Host "Claude Code configuration directory not found: $ClaudeHome"
    Write-Host 'There is nothing to back up yet.'
    exit 0
}

$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$destination = Join-Path $BackupRoot $timestamp
if ($PSCmdlet.ShouldProcess($ClaudeHome, "Back up to $destination")) {
    New-Item -ItemType Directory -Path $destination -Force | Out-Null
    Copy-Item -LiteralPath $ClaudeHome -Destination (Join-Path $destination '.claude') -Recurse -Force
    Write-Host "Backup created: $destination"
}
