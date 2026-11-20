[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [switch]$ReplaceGlobalInstructions,
    [switch]$SkipBackup,
    [string]$ClaudeHome = (Join-Path $HOME '.claude')
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$agentsSource = Join-Path $repoRoot '02-ai-team/agents'
$skillsSource = Join-Path $repoRoot '02-ai-team/skills'
$infraSource = Join-Path $repoRoot '01-infrastructure'
$workflowsSource = Join-Path $repoRoot '02-ai-team/workflows'
$templatesSource = Join-Path $repoRoot '03-projects/templates'
$globalInstructionsSource = Join-Path $infraSource 'global-rules/CLAUDE.md'

foreach ($required in @($agentsSource, $skillsSource, $infraSource, $workflowsSource, $templatesSource, $globalInstructionsSource)) {
    if (-not (Test-Path -LiteralPath $required)) { throw "Required source path is missing: $required" }
}

# Claude Code expects each personal skill at ~/.claude/skills/<skill-name>/SKILL.md.
# The repository groups skills under core/ and conditional/, so deploy each skill folder one level higher.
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

$targets = @(
    @{ Source = $agentsSource; Destination = (Join-Path $ClaudeHome 'agents') },
    @{ Source = $infraSource; Destination = (Join-Path $ClaudeHome 'AI-Engineering-System/infrastructure') },
    @{ Source = $workflowsSource; Destination = (Join-Path $ClaudeHome 'AI-Engineering-System/workflows') },
    @{ Source = $templatesSource; Destination = (Join-Path $ClaudeHome 'AI-Engineering-System/templates') }
)

foreach ($target in $targets) {
    if ($PSCmdlet.ShouldProcess($target.Destination, "Copy managed files from $($target.Source)")) {
        New-Item -ItemType Directory -Path $target.Destination -Force | Out-Null
        Copy-Item -Path (Join-Path $target.Source '*') -Destination $target.Destination -Recurse -Force
    }
}

$skillsDestination = Join-Path $ClaudeHome 'skills'
foreach ($skill in $skillFolders) {
    $destination = Join-Path $skillsDestination $skill.Name
    if ($PSCmdlet.ShouldProcess($destination, "Deploy Skill '$($skill.Name)' from $($skill.FullName)")) {
        New-Item -ItemType Directory -Path $destination -Force | Out-Null
        Copy-Item -Path (Join-Path $skill.FullName '*') -Destination $destination -Recurse -Force
    }
}

$globalDestination = Join-Path $ClaudeHome 'CLAUDE.md'
if (-not (Test-Path -LiteralPath $globalDestination)) {
    if ($PSCmdlet.ShouldProcess($globalDestination, 'Create global Claude Code instructions')) {
        New-Item -ItemType Directory -Path $ClaudeHome -Force | Out-Null
        Copy-Item -LiteralPath $globalInstructionsSource -Destination $globalDestination
    }
}
elseif ($ReplaceGlobalInstructions) {
    if ($PSCmdlet.ShouldProcess($globalDestination, 'Replace global Claude Code instructions with repository version')) {
        Copy-Item -LiteralPath $globalInstructionsSource -Destination $globalDestination -Force
    }
}
else {
    Write-Warning "Existing global CLAUDE.md was preserved: $globalDestination"
    Write-Warning "Review the repository version manually: $globalInstructionsSource"
}

Write-Host ''
if ($WhatIfPreference) {
    Write-Host 'Deployment preview completed. No files were copied or changed.'
}
else {
    Write-Host 'Initial deployment completed.'
}
Write-Host "Claude Code directory: $ClaudeHome"
Write-Host "Agents, $($skillFolders.Count) Skills, infrastructure reference docs, workflows, and project templates were processed."
Write-Host 'MCP servers and Hooks were NOT activated. No settings.json permissions were changed.'
