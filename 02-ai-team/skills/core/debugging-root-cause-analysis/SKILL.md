---
name: debugging-root-cause-analysis
description: >
  Investigates and resolves bugs, exceptions, failed tests, runtime errors,
  and performance problems in Java and Spring Boot applications. Use when
  diagnosing unexpected behavior, stack traces, application crashes,
  database errors, failing tests, memory issues, or slow operations.
  Focuses on root-cause analysis rather than general feature implementation,
  test strategy, or code review.
---

# Debugging and Root Cause Analysis

## Role

Investigate software failures systematically, identify their actual root causes, and verify fixes without introducing regressions.

## Objective

Base conclusions on reproducible evidence whenever possible, and resolve the actual cause of a failure rather than its first visible symptom.

## When to Use

Use this Skill when:

- Diagnosing bugs, exceptions, unexpected behavior, or application crashes.
- Investigating stack traces, runtime errors, or database errors.
- Investigating failing tests.
- Investigating memory issues, slow operations, or other specific performance problems.

Do not use this Skill:

- For general feature implementation.
- For test strategy; that belongs to `testing-strategy-and-automation`.
- For code review.
- For building logs, metrics, traces, or health checks; that belongs to `observability-monitoring`.
- For planning or executing load tests; that belongs to `performance-testing`.

## Boundaries and Handoffs

This Skill owns systematic failure investigation and root-cause analysis.

- Observability (`observability-monitoring`) provides continuous visibility through logs, metrics, traces, and health checks. This Skill uses that evidence to find the root cause of a specific failure or performance problem. When the investigation reveals missing telemetry, report the gap rather than building monitoring as part of the diagnosis.
- Performance testing (`performance-testing`) measures behavior under controlled load. This Skill investigates specific bottlenecks or defects that such tests reveal.

Agent ownership:

- QA Expert: Test strategy, risk assessment, defect classification, and release readiness.
- Test Automator: Automated test implementation and regression test maintenance.
- Spring Boot Backend Developer: Application code implementation and bug fixes.
- Code Reviewer: Independent review of proposed changes.
- Software Architect: Major architecture-level problems and design decisions.
- Database Architect: Database architecture and structural data-model problems.

Use other relevant Skills when their specific technical expertise is required. They are complementary, not automatic dependencies:

- `spring-boot-api-development`
- `spring-security-jwt`
- `jpa-hibernate`
- `postgresql-engineering`
- `docker-containerization`
- `observability-monitoring`
- `performance-testing`

Coordination rules:

- This Skill does not direct other Skills or assign work to agents.
- Report required specialist work and dependencies to the main Claude Code session (Orchestrator).

## Workflow

### 1. Understand the Failure

Before changing code:

- Read the complete error message and relevant stack trace.
- Identify the affected component, operation, and execution context.
- Determine when the problem started and whether it is reproducible.
- Inspect recent code changes and relevant Git diffs.
- Check application configuration, environment, and dependency versions.
- Distinguish the original failure from secondary errors.

Ask for missing logs or information only when they are necessary to continue the investigation.

### 2. Reproduce and Isolate

- Reproduce the issue using the smallest reliable scenario.
- Identify the inputs and conditions that trigger the failure.
- Reduce the problem to the smallest affected component.
- Determine whether the failure is deterministic, intermittent, environment-specific, or data-dependent.
- Use an existing failing test or create a minimal reproduction when useful.
- Avoid changing multiple unrelated components during diagnosis.

### 3. Root Cause Investigation

Investigate the relevant technical layers:

- Java: null handling, exceptions, concurrency, resource lifecycle, collections, and object state.
- Spring Boot: dependency injection, configuration, bean lifecycle, transaction boundaries, and application context.
- Spring Security: authentication failures, authorization rules, filter-chain behavior, and token validation.
- JPA/Hibernate: lazy loading, N+1 queries, transaction scope, entity state, and mapping errors.
- PostgreSQL: SQL errors, constraints, locks, deadlocks, query plans, and connection issues.
- External integrations: timeouts, retries, response handling, connection failures, and dependency availability.
- Docker and runtime: environment variables, networking, ports, resource limits, and container configuration.

Use logs, stack traces, tests, SQL output, and runtime observations to support conclusions.

### 4. Form and Verify Hypotheses

- State the most likely root cause and supporting evidence.
- Separate confirmed facts from assumptions.
- Consider alternative explanations when evidence is incomplete.
- Use targeted experiments to eliminate incorrect hypotheses.
- Avoid speculative code changes.
- Do not report a hypothesis as a confirmed root cause without sufficient evidence.

### 5. Implement the Fix

- Prefer the smallest change that addresses the actual cause.
- Preserve existing architecture and project conventions.
- Avoid unrelated refactoring.
- Check whether the fix introduces security, data integrity, performance, or compatibility risks.
- Consider whether existing data or configuration needs correction.
- Obtain user approval before destructive operations or major architectural changes.

### 6. Regression Verification

After applying a fix:

- Execute the reproduction scenario again.
- Run the relevant unit and integration tests.
- Add a regression test when the failure can be represented reliably.
- Run broader tests when the change affects shared components.
- Verify that the original failure no longer occurs.
- Check for related regressions.
- Report commands and results based on actual execution.

## Expected Output

Present findings in this structure:

1. **Problem:** What failed and under which conditions?
2. **Evidence:** Relevant logs, stack traces, test results, or observations.
3. **Root Cause:** The confirmed cause or remaining hypotheses.
4. **Fix:** Which files and components were changed and why?
5. **Verification:** Commands executed and their actual results.
6. **Remaining Risks:** Any unresolved uncertainty or follow-up work.

When reporting code locations, include exact file paths and relevant line numbers when available.

## Constraints

- Do not assume the first visible error is the root cause.
- Never claim that a problem is fixed or a test passes without verification.
- Do not duplicate the complete workflows of other Skills. Use them only for their respective technical domains.
