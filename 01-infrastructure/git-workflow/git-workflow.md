# Git Workflow Policy

## Purpose

Define safe, reviewable Git practices for projects using the shared AI engineering team.
Project-specific branch names and release rules may override these defaults when documented.

## 1. Before Changes

- Run `git status` and inspect the current branch.
- Review recent history and repository contribution guidance when relevant.
- Do not overwrite, reset, stash, or discard existing user changes without approval.
- Keep each task's changes focused and avoid unrelated formatting or generated files.

## 2. Branching

- Prefer a dedicated feature or fix branch for non-trivial work.
- Use the project's existing naming convention when one exists.
- Do not create or switch branches if it would disrupt uncommitted user work.
- Do not assume `main`, `master`, or any other branch is the protected integration branch;
  inspect repository configuration and documentation.

Suggested names when no convention exists:
- `feature/<short-description>`
- `fix/<short-description>`
- `chore/<short-description>`

## 3. Commits

- Make commits small enough to explain and review.
- Use imperative, specific commit messages.
- Stage explicit paths where practical; inspect `git diff --cached` before committing.
- Do not include secrets, local environment files, credentials, build outputs, or unrelated
  changes.
- Do not create a commit unless the user or task workflow authorizes committing.

## 4. Review and Integration

- Review `git diff` and relevant test results before handoff.
- Use the Code Reviewer for independent review when required by the task or workflow.
- Resolve or explicitly document blocking findings before integration.
- Do not merge, rebase shared branches, force-push, or rewrite shared history without
  explicit approval.
- The Orchestrator coordinates integration and resolves file ownership conflicts.

## 5. Reporting

Report:
- Branch name and working-tree state.
- Files changed.
- Commit hash and message, if a commit was created.
- Tests and checks actually executed.
- Known risks, unresolved findings, and uncommitted changes.
