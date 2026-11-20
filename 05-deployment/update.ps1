[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [switch]$SkipBackup,
    [string]$ClaudeHome = (Join-Path $HOME '.claude')
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$agentsSource = Join-Path $repoRoot '02-ai-team/agents'
$skillsSource = Join-Path $repoRoot '02-ai-team/skills'
$sourceMap = @(
    @{ Source = $agentsSource; Destination = (Join-Path $ClaudeHome 'agents') },
    @{ Source = (Join-Path $repoRoot '01-infrastructure'); Destination = (Join-Path $ClaudeHome 'AI-Engineering-System/infrastructure') },
    @{ Source = (Join-Path $repoRoot '02-ai-team/workflows'); Destination = (Join-Path $ClaudeHome 'AI-Engineering-System/workflows') },
    @{ Source = (Join-Path $repoRoot '03-projects/templates'); Destination = (Join-Path $ClaudeHome 'AI-Engineering-System/templates') }
)

foreach ($entry in $sourceMap) {
    if (-not (Test-Path -LiteralPath $entry.Source)) { throw "Required source path is missing: $($entry.Source)" }
}
if (-not (Test-Path -LiteralPath $skillsSource)) { throw "Required source path is missing: $skillsSource" }

$skillGroups = @(Get-ChildItem -LiteralPath $skillsSource -Directory)
$skillFolders = @(
    foreach ($group in $skillGroups) {
        Get-ChildItem -LiteralPath $group.FullName -Directory
    }
)
if ($skillFolders.Count -eq 0) { throw "No Skill folders found under: $skillsSource" }
foreach ($skill in $skillFolders) {
    if (-not (Test-Path -LiteralPath (Join-Path $skill.FullName 'SKILL.md'))) {
        throw "SKILL.md is missing from Skill folder: $($skill.FullName)"
    }
}
$duplicateNames = @($skillFolders | Group-Object Name | Where-Object Count -gt 1)
if ($duplicateNames.Count -gt 0) {
    throw "Duplicate Skill folder names found across core/ and conditional/: $($duplicateNames.Name -join ', ')"
}

if (-not $SkipBackup -and (Test-Path -LiteralPath $ClaudeHome)) {
    & (Join-Path $PSScriptRoot 'backup.ps1') -ClaudeHome $ClaudeHome -WhatIf:$WhatIfPreference
}

foreach ($entry in $sourceMap) {
    if ($PSCmdlet.ShouldProcess($entry.Destination, "Update files from $($entry.Source)")) {
        New-Item -ItemType Directory -Path $entry.Destination -Force | Out-Null
        Copy-Item -Path (Join-Path $entry.Source '*') -Destination $entry.Destination -Recurse -Force
    }
}

$skillsDestination = Join-Path $ClaudeHome 'skills'
foreach ($skill in $skillFolders) {
    $destination = Join-Path $skillsDestination $skill.Name
    if ($PSCmdlet.ShouldProcess($destination, "Update Skill '$($skill.Name)' from $($skill.FullName)")) {
        New-Item -ItemType Directory -Path $destination -Force | Out-Null
        Copy-Item -Path (Join-Path $skill.FullName '*') -Destination $destination -Recurse -Force
    }
}

if ($WhatIfPreference) {
    Write-Host 'Update preview completed. No files were copied or changed.'
}
else {
    Write-Host 'Update completed. Existing files not present in the source were intentionally not deleted.'
}
Write-Host 'Global CLAUDE.md was intentionally not overwritten by the update script.'
Write-Host 'MCP and Hooks remain inactive; no settings.json was modified.'
