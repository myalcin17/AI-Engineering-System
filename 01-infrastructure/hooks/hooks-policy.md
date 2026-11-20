# Hooks Policy

## Purpose

Define when deterministic automation should be used in Claude Code. This document is a
design policy, not an active hook configuration or executable script.

## 1. When to Use Hooks

Use hooks for actions that must happen consistently at a defined lifecycle event, such as:
- Blocking edits to protected files or paths.
- Running a formatter or lightweight validation after relevant edits.
- Checking commands before execution.
- Emitting a local notification when user input is required.

Do not use hooks for broad reasoning, architecture decisions, or tasks better handled by
an Agent or Skill.

## 2. Safety Requirements

- Keep hooks small, deterministic, and narrowly scoped.
- Inspect all scripts before enabling them.
- Avoid network access and external side effects unless explicitly required and approved.
- Never embed secrets in hook scripts or settings.
- Ensure failure behavior is explicit; do not silently swallow critical errors.
- Avoid running expensive test suites after every file edit.
- Do not automatically modify user files beyond the hook's documented purpose.

## 3. Initial Rollout

Do not enable hooks during initial setup. First install Claude Code and validate the
Agents, Skills, project context, and permission model manually.

Then introduce hooks incrementally:
1. Start with non-destructive validation or notification hooks.
2. Test behavior on a disposable or non-critical project.
3. Confirm event matching, output, exit codes, and failure handling.
4. Add blocking hooks only after validating that they do not disrupt normal work.

## 4. Documentation

For every active hook, document:
- Trigger event and matcher.
- Script or command invoked.
- Files and resources it can access.
- Expected output and exit behavior.
- Failure behavior and how to disable it.
