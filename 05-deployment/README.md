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

## Turkish quick-start guide

For the step-by-step explanation in Turkish, including the three core rules, installation on a second computer, project startup, and sequential developer handoff, see [İki Bilgisayarda Kurulum ve Kullanım](IKI-BILGISAYAR-KURULUM-VE-KULLANIM.md).

## Quick guide: using the system on two computers

The three rules to remember:

1. `AI-Engineering-System` is the source folder where the reusable system is maintained.
2. `%USERPROFILE%\.claude` is the installed copy Claude Code reads on that computer.
3. `update.ps1` copies approved source changes into the installed copy.

To install on another Windows computer, copy or clone the complete `AI-Engineering-System` repository to that computer, open its root folder in VS Code, and run the preview and install commands above. Each computer has its own `.claude` directory and its own Claude Code login. Install the same approved repository version on both computers.

**Keep the two Git repositories separate:**

- The `AI-Engineering-System` GitHub repository stores the reusable agents, skills, workflows, templates, and deployment scripts.
- Each application or software project has its own GitHub repository. The two developers share that project repository; they do not put application code inside the AI-Engineering-System repository.

**Sequential two-person workflow:**

1. At project startup, open the project's own repository in VS Code and start Claude Code there. A short prompt is enough, for example:

   ```text
   Use the installed AI Engineering System to start this project. Inspect the existing requirements and follow the project bootstrap workflow. Before planning development, ask whether this is an individual or team project.
   ```

   The Orchestrator asks whether one person or a team will develop the project. For a team, provide the team size and responsibilities; the answer is recorded in the project's `CLAUDE.md`.
2. The default team mode is sequential: only one person edits the project at a time.
3. Before pausing, the active developer asks Claude to run the pause/checkpoint workflow, update the project's `CLAUDE.md` Resume Point, run relevant checks, and inspect `git status` and the diff.
4. After the handoff is ready, the active developer commits and pushes the agreed changes to the project's shared repository/branch. Do not include secrets or local environment files.
5. The next developer pulls that branch, reads the Resume Point, runs the recorded health check, and continues from the next step.
6. Repeat the same handoff in the opposite direction.

The Resume Point records what to do next; Git transfers the actual code and documents. Both are required. The full rules are in `AI-Engineering-System/workflows/agent-coordination.md` Section 13 and `project-lifecycle.md` Section 9.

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

Expected current counts: 7 Agent Markdown files, 17 `SKILL.md` files, 5 workflow files, and 3 template files. If the source repository changes later, verify against the current source rather than relying on these historical counts.

After Claude Code is installed, start it from a project and use `/agents` to inspect the available subagents. Use `/status` to inspect loaded settings. Claude Code may require a new session to discover some configuration changes.
