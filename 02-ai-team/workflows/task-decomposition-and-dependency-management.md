# Task Decomposition & Dependency Management

## 1. Purpose

This document defines how the Orchestrator decomposes complex requests into manageable tasks and determines their execution order.

Its objectives are to:

- Create clearly scoped and independently executable tasks.
- Prevent overlapping agent responsibilities.
- Identify dependencies before execution.
- Enable safe parallel execution where beneficial.
- Minimize unnecessary coordination and context usage.
- Ensure all task outputs can be integrated into a consistent result.

This document complements:

- `agent-coordination.md`
- `agent-skill-mapping.md`

## 2. Task Decomposition

The Orchestrator must analyze the user's request before assigning work.

A complex request should be decomposed into tasks based on:

1. Functional boundaries.
2. Technical responsibilities.
3. Module and file ownership.
4. Dependencies between deliverables.
5. Required expertise.
6. Validation requirements.

Each task should have one clearly defined objective and one primary responsible agent.

Avoid creating tasks that are too small to justify delegation or so broad that their ownership and completion criteria become unclear.

### Decomposition Rules

- Divide work by responsibility and deliverable, not merely by file count.
- Keep tightly coupled implementation work together when separation would create unnecessary coordination.
- Separate independent research, design, implementation, and testing tasks where practical.
- Identify shared contracts before assigning dependent implementation work.
- Treat UI design as its own deliverable. The design system or the UI section (`ui-design-and-visual-qa`) and its design review block the UI implementation. The visual quality assessment is a separate task, owned by an agent other than the implementer.
- Avoid assigning the same implementation responsibility to multiple agents.
- Preserve the approved project architecture and existing technical decisions.
- Do not create additional work that is outside the user's requested scope.

## 3. Task Definition

Every delegated task must have a sufficiently clear assignment.

Use the following structure:

### Task Assignment

**Task ID:** Unique identifier within the current workflow.

**Objective:** What must be achieved?

**Owner:** The primary responsible agent.

**Scope:** What is included in the task?

**Out of Scope:** What must not be changed or implemented?

**Inputs:** Requirements, contracts, decisions, and files needed, referenced as described in `agent-coordination.md` Section 7.

**File Ownership:** Files or modules the agent may create or modify.

**Dependencies:** Tasks or deliverables that must be completed first.

**Skills:** Only the relevant Skills for this assignment.

**Expected Deliverables:** Concrete outputs expected from the agent, including the reporting level (`agent-coordination.md` Section 5).

**Acceptance Criteria:** Conditions that determine whether the task is complete.

**Validation:** Required checks or tests.

The Orchestrator may simplify this structure for small tasks. Do not add unnecessary fields when they provide no practical value.

## 4. Dependency Identification

Before execution, the Orchestrator must identify dependencies between tasks.

A dependency exists when a task requires an output, decision, contract, or implementation from another task before it can proceed safely.

Classify dependencies as follows:

### Blocking Dependency

The dependent task cannot start until the required output is available.

Example:

Backend implementation depends on an approved API contract.

### Non-Blocking Dependency

The task can begin independently but requires another task's output before final completion.

Example:

QA can prepare preliminary test scenarios while backend implementation is in progress.

### Shared Constraint

Multiple tasks must follow the same architectural decision, business rule, or technical contract.

Example:

Backend implementation and automated tests must use the same approved API response structure.

Shared constraints must be communicated to every affected agent.

## 5. Execution Planning

The Orchestrator should represent complex task dependencies as a directed acyclic graph (DAG).

Execution rules:

1. Identify tasks without unresolved blocking dependencies.
2. Determine which tasks can safely execute in parallel.
3. Execute dependent tasks only after their required inputs are available.
4. Collect and validate outputs before releasing dependent tasks.
5. Recalculate the execution plan when requirements or dependencies change.
6. Avoid parallel execution when agents would modify overlapping files.
7. Prefer sequential execution when technical decisions are still unresolved.

Parallel execution must be based on actual task independence, not on the number of available agents.

## 6. Parallel Execution Criteria

Two or more tasks may execute in parallel when:

- Their objectives are independently defined.
- Their required inputs are available.
- Their file ownership does not conflict.
- They do not depend on unfinished decisions from each other.
- Their outputs can be integrated through explicit contracts.
- Parallel execution provides a meaningful efficiency benefit.

Do not parallelize tasks merely to reduce apparent execution time.

When two tasks need to modify the same file, assign a single owner or execute the changes sequentially.

## 7. Contract Readiness

Before releasing a dependent implementation task, the Orchestrator must verify that its required contracts are sufficiently defined.

Relevant contracts may include:

- API endpoints and request/response structures.
- Entity relationships and database constraints.
- Service interfaces and module boundaries.
- Business rules and validation requirements.
- Authentication and authorization requirements.
- Event schemas and external integration requirements.

A contract does not need to define every implementation detail.

It must define enough information for the receiving agent to proceed without making conflicting assumptions.

If a required contract is incomplete, the Orchestrator must request clarification or assign the missing design work first.

## 8. Failure and Dependency Reassessment

When a task fails, becomes blocked, or produces an incompatible deliverable:

1. Identify the failed task and its dependent tasks.
2. Stop only the affected downstream tasks.
3. Keep unrelated independent tasks running when safe.
4. Determine whether the failure requires a revised task, contract, or technical decision.
5. Reassign work only when necessary.
6. Update the dependency plan.
7. Resume blocked tasks after the required condition is satisfied.

Do not restart the entire workflow when only one independent branch has failed.

Report unresolved blockers and their impact to the user when they require a decision or prevent completion.

## 9. Completion and Handoff

A task is ready for handoff when:

- Its assigned objective has been addressed.
- Expected deliverables are available.
- Modified files are identified.
- Acceptance criteria have been checked.
- Required validation has actual results.
- Remaining limitations and blockers are disclosed.

The Orchestrator must validate the deliverable before allowing dependent tasks to rely on it.

A task marked completed by an agent must not automatically be treated as integrated or accepted.

Final integration is governed by `agent-coordination.md`.

## 10. Scope Control

The Orchestrator must keep task decomposition aligned with the user's requested scope.

- Do not introduce optional infrastructure without a justified requirement.
- Do not expand a feature into unrelated refactoring.
- Do not add technologies solely because a corresponding Skill exists.
- Do not silently change approved architecture or business rules.
- Request user approval for decisions that materially change scope, cost, security, or architecture.

The smallest coherent task plan that satisfies the user's objective is preferred.