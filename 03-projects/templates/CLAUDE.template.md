# <Project Name>

<!-- Template: copied to the project root as CLAUDE.md during bootstrap.
Rules: ~/.claude/AI-Engineering-System/workflows/project-lifecycle.md (Sections 1, 6, 7 and 9). -->

@README.md

## Project Context

- Lifecycle phase: <0–5>, as defined in `~/.claude/AI-Engineering-System/workflows/project-lifecycle.md`
- Resume point: <!-- Current state only, not a history; keep short. Reference requirement IDs,
  ADRs, and paths instead of copying content. Rules: project-lifecycle.md Section 7,
  Resume Point Contents. -->
  - Next step: <one concrete step and the files to read first>
  - Completed: <work completed since the last checkpoint, or "None">
  - In progress / pending: <item: actual state and how to continue; postponed documents with reason, or "None">
  - Changed files: <significant paths, including CLAUDE.md when uncommitted, or "None">
  - Decisions: <requirement IDs, Decision Log IDs (D-xx), or ADRs; decisions not yet written there marked "open", or "None">
  - Blockers: <known defects and blockers, or "None">
  - Pause reason and working state: <checkpoint type or reason; uncommitted changes, interrupted operations, or "Clean">
  - Health check: <commands run at the start of a session that changes code or tests, and what they need (e.g. Docker)>
  - Last verified: <date and actual results of the last health check or full verification>

## Development Team

- Development mode: <Individual / Team>
- Human developers: <1 or team size; names or identifiers>
- Responsibilities: <owner and area for each developer, or "Not applicable">
- Collaboration mode: <Individual / Sequential handoff / Simultaneous with isolated tasks>
- Shared repository and integration branch: <Git remote and agreed branch, or TBD>
- Handoff rule: <For sequential teams, only one human developer edits at a time; use the handoff procedure in `agent-coordination.md` Section 13.>

## Project Conventions

<!-- Only conventions that differ from or add to the Agent and Skill defaults,
for example package structure, naming, or error response format. -->

- <convention>

## Project-Specific Approvals

<!-- Only approvals in addition to the global security policy, for example a shared database
or an external service that must not be called from tests. -->

- <approval point>

## Active Conditional Skills

<!-- Conditional Skills enabled by an approved project decision, with the ADR that approved them. -->

- None
