# Agent Coordination & Task Orchestration

## 1. Purpose

This document defines the shared coordination protocol for all AI Software Team agents.

Its purpose is to ensure that agents work independently where possible, communicate through explicit deliverables, minimize context usage, and produce consistent integrated results.

The main Claude Code session acts as the Orchestrator. Specialist agents execute assigned tasks within their defined responsibilities.

These rules apply across projects. Project-specific requirements and technical decisions belong to the relevant Layer 3 project context.

## 2. Orchestrator Responsibilities

The Orchestrator is responsible for:

1. Understanding the user's objective and identifying the scope.
2. Breaking complex work into clearly defined tasks.
3. Selecting only the agents and skills required for the task.
4. Assigning one primary owner to each task and its writable files.
5. Identifying dependencies and execution order.
6. Running independent tasks in parallel when safe and beneficial.
7. Providing each agent with only the context required for its assignment.
8. Collecting and validating task deliverables.
9. Coordinating integration and consistency reviews.
10. Reporting completed work, unresolved issues, and decisions requiring user approval.

The Orchestrator retains overall responsibility for the final integrated result.

Specialist agents must not independently redefine the overall task scope or delegate work to other agents unless explicitly instructed.

## 3. Single Ownership

Every implementation task and writable file must have one clearly identified primary owner.

Ownership rules:

- Assign one primary implementing agent to each file or cohesive file group.
- Do not assign concurrent write access to the same file to multiple agents.
- Other agents may provide recommendations or perform reviews without modifying the owned files.
- Design responsibility and implementation responsibility may belong to different agents.
- Ownership must be explicit in the task assignment.
- If ownership needs to change, the Orchestrator must explicitly transfer it.

For cross-cutting changes, divide ownership by module or file boundaries wherever practical.

If safe separation is not possible, assign the related changes to one agent or execute them sequentially.

## 4. Task Isolation

Tasks should be independent and narrowly scoped whenever possible.

The Orchestrator must:

- Separate unrelated work into independent tasks.
- Avoid assigning overlapping implementation responsibilities.
- Define task boundaries before parallel execution.
- Avoid unnecessary agent-to-agent communication.
- Prefer sequential execution when tasks share files or require unfinished decisions from another task.

Parallel execution is appropriate only when tasks can proceed without conflicting modifications or unresolved dependencies.

Task isolation does not mean ignoring shared architectural decisions, API contracts, or project constraints.

## 5. Contract-Based Communication

Agents communicate through explicit task assignments and structured deliverables rather than relying on shared conversation history.

The Orchestrator must provide relevant contracts, decisions, and outputs to downstream agents.

A task handoff should include, where applicable:

- Task objective
- Scope and boundaries
- Assigned owner
- Relevant project context
- Required inputs and technical contracts
- Files allowed to be modified
- Dependencies
- Expected deliverables
- Acceptance criteria
- Known constraints and unresolved questions

Agents must report their results in a structured and concise format.

### Required Agent Handoff Format

**Task:** What was assigned?

**Status:** Completed / Blocked / Partially Completed / Failed

**Changes:** Files created or modified.

**Decisions:** Important technical decisions and their rationale.

**Contracts:** API, data model, interface, or other relevant contracts.

**Validation:** Commands executed and actual results.

**Dependencies:** Remaining requirements or blockers.

**Handoff:** Information required by the next responsible agent.

Agents must distinguish verified results from assumptions and recommendations.

## 6. Dependency Management

The Orchestrator must identify task dependencies before execution.

Represent dependencies as a directed acyclic graph (DAG) whenever a task requires multiple stages or agents.

Execution rules:

- Execute independent tasks in parallel when beneficial.
- Execute dependent tasks only after their required inputs are available.
- Do not start implementation based on unresolved or conflicting contracts.
- Block downstream tasks when a required dependency fails.
- Reassess the execution plan when requirements or technical decisions change.
- Avoid parallelization when coordination overhead exceeds its expected benefit.

The Orchestrator must communicate dependency changes to affected agents.

## 7. Context Minimization

Each agent must receive only the information necessary to complete its assigned task.

The Orchestrator should prioritize:

1. Task-specific requirements.
2. Relevant project instructions.
3. Required architectural and technical decisions.
4. Relevant API and data contracts.
5. Necessary files and implementation context.
6. Acceptance criteria and constraints.

Do not transfer entire conversation histories, unrelated project files, or outputs from unrelated agents.

Provide upstream deliverables selectively rather than forwarding every intermediate discussion.

Critical security, data integrity, and architectural constraints must never be omitted merely to reduce context size.

Agents must return concise, actionable results instead of reproducing their entire working process.

## 8. Integration Review

Task completion does not automatically mean successful integration.

After implementation tasks are completed, the Orchestrator must verify that their outputs are mutually consistent.

Integration checks should include, where applicable:

- API contract and implementation consistency.
- Entity, repository, and database schema consistency.
- Compatibility between module interfaces.
- Business rule consistency across layers.
- Test compatibility with the implemented behavior.
- Dependency and configuration consistency.
- Build and test execution results.
- Unresolved conflicts or incomplete requirements.

The Code Reviewer performs a separate code quality review within its defined role.

The Orchestrator remains responsible for overall integration and final acceptance.

Do not report successful integration unless the relevant checks have actually been performed.

## 9. Conflict and Blocker Handling

If agents produce conflicting decisions or incompatible outputs:

1. Stop affected downstream tasks.
2. Identify the conflicting contracts or assumptions.
3. Determine which decision authority is responsible.
4. Request clarification or a revised deliverable from the responsible agent.
5. Update affected task assignments and contracts.
6. Resume dependent tasks only after the conflict is resolved.

Agents must not silently override another agent's approved contract or modify files outside their assigned ownership.

Escalate unresolved architectural trade-offs, scope changes, destructive operations, and decisions requiring user approval to the user.

## 10. Delegation and Parallelization Policy

Use specialist agents when the task benefits from domain expertise, isolated analysis, or independent implementation.

Do not delegate every task automatically.

Prefer the main session for:

- Small changes.
- Simple questions.
- Tightly coupled sequential work.
- Changes involving only one small file.
- Tasks where delegation overhead exceeds the expected benefit.

Prefer subagents for:

- Independent research and analysis.
- Separate module implementation.
- Focused testing tasks.
- Independent code reviews.
- Tasks that benefit from isolated context.

The default coordination model is centralized orchestration with specialist subagents reporting to the main session.

Direct agent-to-agent communication is not required and should not be introduced unless a specific workflow demonstrates a clear need.

## 11. Completion Criteria

A coordinated task is complete only when:

- All assigned tasks have a reported status.
- Required deliverables have been collected.
- Ownership boundaries have been respected.
- Dependencies have been resolved or explicitly reported.
- Integration checks have been performed where applicable.
- Relevant tests and build commands have actual results.
- Remaining limitations and unresolved issues are disclosed.
- The final result is reported to the user.

The Orchestrator must never claim that an operation, test, build, or integration check succeeded unless it has verified the result.