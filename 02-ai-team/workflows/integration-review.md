# Integration Review

## 1. Purpose

This document defines how the Orchestrator validates and integrates deliverables produced by multiple agents.

Its purpose is to ensure that independently completed tasks form a consistent, functional, and verifiable result.

Integration review is distinct from individual task completion and code quality review.

The Orchestrator owns overall integration. The Code Reviewer performs a separate review within its defined responsibilities.

This document complements:

- `agent-coordination.md`
- `agent-skill-mapping.md`
- `task-decomposition-and-dependency-management.md`

## 2. When Integration Review Is Required

The Orchestrator must perform integration review when:

- Multiple agents contribute to the same feature or workflow.
- Changes affect multiple modules or architectural layers.
- API, database, or module contracts connect independently produced deliverables.
- Parallel implementation tasks have been completed.
- A change affects existing behavior or shared interfaces.

For small, isolated changes, a proportionate validation may be sufficient.

Do not introduce a full integration workflow when the task does not justify it.

## 3. Integration Responsibilities

### Orchestrator

The Orchestrator must:

1. Collect all required task deliverables.
2. Verify that task outputs satisfy their acceptance criteria.
3. Check consistency between related contracts and implementations.
4. Identify conflicting or incomplete changes.
5. Coordinate required fixes with the responsible agents.
6. Run or arrange relevant integration checks.
7. Confirm that the final result is ready for delivery.

The Orchestrator must not assume that an agent's completion report proves successful integration.

### Code Reviewer

The Code Reviewer must:

- Inspect implementation quality and correctness.
- Identify defects, security concerns, and maintainability issues.
- Check conformance with approved architecture and technical contracts.
- Report findings with file and line references where possible.
- Provide a review recommendation.

The Code Reviewer has read-only file tools. The Orchestrator provides the review inputs: the comparison point (base and head commits), the diff or changed-file list, and any build, test, static analysis, or dependency audit output that the review requires.

The Code Reviewer does not own overall integration or automatically modify reviewed files.

### Specialist Agents

Each specialist agent must:

- Deliver the outputs defined in its task assignment.
- Identify files and interfaces it created or modified.
- Report validation results and unresolved issues.
- Explain deviations from approved contracts.
- Address integration defects assigned to its ownership.

## 4. Integration Review Checklist

The Orchestrator should perform the following checks where relevant.

### 4.1 Contract Consistency

- Do implementations follow approved API contracts?
- Are request and response DTOs consistent?
- Does the frontend call the API exactly as the backend implements the approved contract (paths, shapes, error format, authorization)?
- Are service interfaces and module boundaries compatible?
- Are shared business rules interpreted consistently?
- Are event schemas and external integration contracts compatible?

### 4.2 Database Consistency

- Are entity mappings consistent with the approved data model?
- Do repository queries match the actual entity structure?
- Are relationships, constraints, and data types compatible?
- Are required migrations present?
- Are transaction boundaries appropriate for the business operation?

### 4.3 Implementation Consistency

- Do modules integrate through their intended interfaces?
- Are required dependencies and configurations present?
- Are error handling and validation conventions consistent?
- Are security and authorization requirements preserved?
- Are there conflicting or duplicated implementations?

### 4.4 Test Consistency

- Do automated tests reflect the approved requirements?
- Are tests compatible with the implemented API and data model?
- Are important business scenarios covered?
- Are failure and boundary conditions considered?
- Are test results based on actual execution?

### 4.5 Build and Execution

Where applicable:

- Execute the relevant build command.
- Run the relevant automated test suites.
- Check application startup or integration behavior when required.
- Inspect actual command output and exit status.
- Report skipped, failed, or unavailable checks explicitly.

Do not claim a build, test, or execution check succeeded without observing its actual result.

When a check fails, classify the cause before reporting it:

| Cause | Action |
|---|---|
| Test defect (the test, not the product, is wrong) | The owning agent fixes it within the task. |
| Product defect within the task's scope | The owning agent fixes it within the task. |
| Environment problem (service not running, port, lock) | Resolve it, or report it as unavailable. |
| Defect outside the scope, or a fix that changes approved requirements, architecture, or security | Escalate to the user with the evidence. |

Establish the cause from evidence such as error output, traces, or logs, not from the test name.
Rerunning a single test is diagnosis, not verification. A check passes only when the full
suite passes in one run.

For a changed web user interface:

- The QA Expert's visual quality assessment of the changed screens, based on screenshots of this change, passes the thresholds of `ui-design-and-visual-qa` (`references/quality-rubric.md` Section 4) at every viewport and theme in scope.
- Open findings below the thresholds are recorded by the QA Expert.

### 4.6 Documentation Impact

- Has the documentation impact check in `project-lifecycle.md` (Section 6) been performed?

## 5. Integration Conflict Resolution

When incompatible outputs are identified:

1. Identify the affected contracts, modules, or files.
2. Determine which task and agent own the affected deliverable.
3. Establish whether the issue is caused by an incorrect implementation, outdated contract, or incomplete requirement.
4. Assign a focused correction task to the responsible agent (see `agent-coordination.md` Section 10, Revision Rounds).
5. Preserve unrelated completed work.
6. Re-run only the checks affected by the correction.

Do not silently modify another agent's owned files.

If the conflict requires a new architectural decision or changes approved scope, escalate it to the user.

## 6. Integration Status

Use the following statuses:

### Pending

Required deliverables have not yet been collected or reviewed.

### In Progress

Integration checks or required corrections are underway.

### Blocked

A missing dependency, unresolved contract, or external decision prevents integration.

### Passed

Required integration checks have been completed successfully, and no blocking issues remain.

### Passed with Limitations

The result is usable, but explicitly documented non-blocking limitations or unverified checks remain.

### Failed

A blocking defect, incompatible contract, or failed required validation prevents acceptance.

The Orchestrator must select the status based on observed evidence, not agent claims alone.

## 7. Final Integration Report

Use this report for Level 3 work (see `agent-coordination.md` Section 5).

After integration review, the Orchestrator should produce a concise report.

### Integration Report

**Feature / Task:** Name of the integrated work.

**Status:** Pending / In Progress / Blocked / Passed / Passed with Limitations / Failed

**Integrated Deliverables:** Relevant files, modules, and contracts.

**Consistency Checks:** Checks performed and their results.

**Build and Tests:** Commands executed and actual outcomes.

**Code Review:** Review status and important findings.

**Resolved Issues:** Integration problems corrected.

**Remaining Issues:** Known limitations, failed checks, or unresolved blockers.

**Final Recommendation:** Ready for delivery / Requires correction / Requires user decision.

Do not omit failed or unverified checks.

## 8. Acceptance Criteria

Integration may be considered passed only when:

- Required deliverables have been collected.
- Relevant contracts and implementations are consistent.
- Each linked requirement's acceptance criteria and business rules are covered by a passing automated test or a recorded verification.
- For a changed user interface, the visual quality verdict is pass on every viewport and theme in scope (`ui-design-and-visual-qa`).
- Blocking integration defects have been resolved.
- Required build and test checks have actual successful results.
- Code review findings have been evaluated and blocking findings addressed.
- Remaining limitations are explicitly disclosed.

Passing integration review does not automatically authorize deployment, production database changes, or other restricted operations.

Such actions remain subject to the applicable project instructions, permissions, and user approval.

## 9. Proportional Validation

The depth of integration review must match the scope and risk of the change.

- Small isolated changes require focused validation.
- Multi-module changes require interface and contract checks.
- Security-sensitive or data-integrity-sensitive changes require stricter validation.
- Distributed or event-driven workflows require additional contract, failure, and consistency checks.
- Re-review after a correction covers only the changed sections and the findings that triggered it. A full re-review requires a stated reason, such as a change affecting multiple contracts.

Do not perform unnecessary checks that add cost without meaningful confidence.

The objective is reliable integration, not maximum process overhead.