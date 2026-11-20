# AI Engineering System – Deployment

This package deploys the management repository's reusable Agents and Skills to the user-level Claude Code configuration directory on Windows.

## Source of truth

`AI-Engineering-System` remains the source of truth. Do not edit the deployed copies under `%USERPROFILE%\.claude` as your primary workflow; make changes in this repository and run `update.ps1` again.

## Destination layout

- `02-ai-team/agents/` → `%USERPROFILE%\.claude\agents\`
- `02-ai-team/skills/core/<skill-name>/` and `conditional/<skill-name>/` → `%USERPROFILE%\.claude\skills\<skill-name>\` (the `core`/`conditional` grouping folders are not copied; each Skill is deployed directly under `skills`)
- `01-infrastructure/` → `%USERPROFILE%\.claude\AI-Engineering-System\infrastructure\`
- `02-ai-team/workflows/` → `%USERPROFILE%\.claude\AI-Engineering-System\workflows\`
- `03-projects/templates/` → `%USERPROFILE%\.claude\AI-Engineering-System\templates\` (project bootstrap templates used by `project-lifecycle.md`)
- `01-infrastructure/global-rules/CLAUDE.md` → `%USERPROFILE%\.claude\CLAUDE.md` only if no global file exists, unless `-ReplaceGlobalInstructions` is explicitly supplied.

Agents and Skills are deployed globally so they can be reused across projects. Project-specific Layer 3 context is deliberately not deployed globally; it lives in each project's own repository. Only the reusable, project-neutral templates are deployed. The CLAUDE template is named `CLAUDE.template.md` so Claude Code does not load it as instructions.

## Before Claude Code is installed

You can prepare and inspect this package now. The scripts do not require the `claude` executable. They only copy files to the standard user configuration directory.

## Preview the initial deployment

From the repository root in the VS Code integrated PowerShell terminal:

```powershell
.\05-deployment\install.ps1 -WhatIf
```

`-WhatIf` previews copy operations. The backup helper is called only when an existing Claude configuration directory is found; run the preview before running the actual install.

## Initial deployment

```powershell
.\05-deployment\install.ps1
```

If `%USERPROFILE%\.claude\CLAUDE.md` already exists, it is preserved. The script warns instead of overwriting it. Review both files and integrate the repository's global instructions manually, or explicitly replace the existing file only after backing it up:

```powershell
.\05-deployment\install.ps1 -ReplaceGlobalInstructions
```

## Update after changing Agents or Skills

```powershell
.\05-deployment\update.ps1
```

The update script backs up the current `.claude` directory first, copies current source files, does not delete deployed files that no longer exist in the source, and never overwrites global `CLAUDE.md`.

## Backup only

```powershell
.\05-deployment\backup.ps1
```

Backups are stored outside the repository in `%USERPROFILE%\AI-Engineering-System-Backups\` with a timestamped folder.

## Safety boundaries

- No MCP server is installed or enabled.
- No Hooks are registered or executed.
- No `settings.json` permissions are created or modified.
- No project files are modified.
- No Layer 3 project context is copied globally; only project-neutral templates are.
- No stale destination files are automatically deleted.
- Existing global `CLAUDE.md` is preserved by default.

## Verification after deployment

```powershell
Get-ChildItem "$HOME\.claude\agents" -Filter *.md
Get-ChildItem "$HOME\.claude\skills" -Directory | ForEach-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') } | Measure-Object -Sum
Get-ChildItem "$HOME\.claude\AI-Engineering-System" -Recurse
```

Expected current counts: 6 Agent Markdown files, 16 `SKILL.md` files, 5 workflow files, and 3 template files. If the source repository changes later, verify against the current source rather than relying on these historical counts.

After Claude Code is installed, start it from a project and use `/agents` to inspect the available subagents. Use `/status` to inspect loaded settings. Claude Code may require a new session to discover some configuration changes.
