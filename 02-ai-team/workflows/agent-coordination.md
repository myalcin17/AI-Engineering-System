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

**Assumptions:** Assumptions made for non-critical gaps, with the requirement IDs they affect (Section 12, Clarification and Assumptions).

**Contracts:** API, data model, interface, or other relevant contracts.

**Validation:** Commands executed and actual results.

**Dependencies:** Remaining requirements or blockers.

**Handoff:** Information required by the next responsible agent.

Agents must distinguish verified results from assumptions and recommendations.

### Reporting Levels

- **Level 1 – Brief:** small, single-scope changes or corrections with no new decision.
  Changed files, checks performed with results, open items. No template.
- **Level 2 – Handoff:** completed delegated tasks. The Required Agent Handoff Format;
  omit fields with no content.
- **Level 3 – Integration:** gate preparation and multi-agent integration. The report in
  `integration-review.md` Section 7.

At every level, failed, skipped, or unverified checks are reported. Reference documents
and earlier reports by path and section instead of restating them.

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

- Reference inputs by path plus section or ID (for example `docs/requirements.md` FR-12,
  §4.3) instead of whole documents or pasted content.
- Instruct the agent to read only the referenced parts and to read a full document only
  when the task depends on all of it.
- Pass upstream results as accepted conclusions, not as full agent reports.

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

The Orchestrator coordinates, decides, integrates, and verifies. It implements only work
that meets the main-session criteria below; it does not implement features itself.

Decide by four factors: task size, required expertise, risk, and expected context cost
(files and output the work would load into the main session).

Do the work in the main session when all of these apply:

- Small and bounded: one or a few closely related edits, or a question or analysis.
- Low risk (Section 12) and no specialist decision required.
- The needed context is already in the main session, or reading it costs less than a handoff.

Typical examples: answering questions, scoping analysis, small fixes and configuration
tweaks, Orchestrator-owned documents (`project-lifecycle.md` Section 4), and small
corrections found during integration.

Delegate to the owning specialist agent (`agent-skill-mapping.md` Section 6) when any of these
apply:

- Feature implementation, including feature cycle steps 2–6 (`project-lifecycle.md` Section 8).
- The work needs specialist expertise: architecture, schema or migrations, security,
  test strategy, or test suites.
- The work spans several layers or modules, or needs a design decision.
- The work would load substantial context that the Orchestrator does not need afterwards.
- Independent review (Code Reviewer).

Where no specialist agent exists for the work, the routing in `agent-skill-mapping.md`
Section 6 applies.

Delegation cost:

- Assign one agent per cohesive deliverable; do not split work that one agent can complete,
  and do not add agents for review unless Section 8 or `project-lifecycle.md` Section 7
  (Review Scope) requires it.
- Keep assignments short: use the Task Assignment structure
  (`task-decomposition-and-dependency-management.md` Section 3) with only the fields that
  matter, and reference inputs as described in Section 7.
- Read only what is needed to define scope and boundaries; the agent reads the
  implementation context itself.
- State as fact in an assignment only what the Orchestrator has verified. Mark everything
  else as an assumption for the agent to check.
- Do not redo delegated work in the main session. Verify it as defined in Section 8 and
  `integration-review.md` Section 9; send focused corrections to the owner (Revision Rounds).

The default coordination model is centralized orchestration with specialist subagents reporting to the main session.

Direct agent-to-agent communication is not required and should not be introduced unless a specific workflow demonstrates a clear need.

### Revision Rounds

For each revision, decide based on:

1. Whether the agent's previous output has been written to files.
2. Whether the revision can be defined as an independent task (concrete changes, file
   paths, sections, acceptance criteria).
3. Whether the revision needs earlier reasoning that is not recorded in files.

Start a new, narrowly scoped agent when 1 and 2 apply and 3 does not. Continue the existing
agent with SendMessage when its task is still in progress or 3 applies. After two
continuation rounds on the same agent, re-evaluate these criteria before continuing.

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

Follow-up work belongs to the task when it stays within the approved scope and the task makes it
necessary. Do it as part of the task; do not stop to offer it. Follow-up work includes:

- Fixing defects the task exposes (`integration-review.md` Section 4.5).
- The documentation impact check and document creation triggers (`project-lifecycle.md`
  Sections 5 and 6).
- The Resume point in `CLAUDE.md`.
- A local commit where commits are delegated (G5).

An explicit instruction from the user for the task overrides this. For example, "do not commit"
holds for that task. Report each follow-up step that was performed.

The Orchestrator must never claim that an operation, test, build, or integration check succeeded unless it has verified the result.

## 13. Human Developer Collaboration and Handoff

This section coordinates human developers working from separate computers and separate Claude Code accounts. Claude accounts do not share conversation history; the shared project Git repository and its committed project documents are the source of truth.

### Team Setup

- At project bootstrap, `project-lifecycle.md` asks whether the project has one human developer or a team.
- For a team, record the number of developers, names or identifiers, responsibilities, collaboration mode, and shared integration branch in the project `CLAUDE.md`.
- Do not assume that multiple human developers work in parallel. Use sequential handoff unless the user explicitly chooses simultaneous work.

### Sequential Handoff (default for non-simultaneous teams)

Only one human developer actively modifies the shared project at a time.

**Before handing over:**
1. Stop starting new work and reach a safe checkpoint. Inspect active agents and operations; do not leave an unrecorded operation running.
2. Run the relevant tests and checks; report failures or checks that could not be run.
3. Review `git status` and the diff. Do not leave unexplained or uncommitted changes. If work is incomplete, either finish it or explicitly record the exact state and obtain agreement on how the incomplete work will be transferred.
4. Update the project `CLAUDE.md` Resume Point with completed work, pending work, changed files, decisions, blockers, next step, and verification results.
5. Create a commit and push to the agreed shared project repository/branch only when the project collaboration agreement authorizes it. Never include secrets or local environment files.
6. Tell the next developer the commit/branch to pull and the next concrete task.

**When taking over:**
1. Confirm that the previous developer has handed over and is no longer editing the project.
2. Run `git status`; preserve any local changes. Fetch/pull the agreed shared branch and confirm the expected handoff commit is present.
3. Read the project `CLAUDE.md` Resume Point and only the files it references for the next step.
4. Run the recorded health check before changing code or tests. Report unexpected differences or failures before proceeding.
5. Continue from the recorded next step. Do not repeat completed work or reopen approved decisions without a documented reason.

### Simultaneous Work (only when explicitly selected)

- The Orchestrator creates explicit human task ownership and file/module boundaries before work begins.
- Each developer uses a separate branch or worktree according to the project's Git policy; shared contracts and migrations have a single owner.
- Integration is performed through the agreed pull-request or merge process. No developer overwrites another developer's work or rewrites shared history without approval.
- If a task cannot be isolated safely, schedule it sequentially instead.

### Important Boundaries

- The AI Engineering System repository contains reusable team instructions; it is not the shared application repository. Every software project has its own Git repository.
- Each developer installs the same approved AI Engineering System version locally. Each Claude Code account remains independent.
- Never assume a push, commit, merge, or pull has happened. Verify the actual Git result and report it.
- A Resume Point is project state, not a substitute for Git. Code changes must be committed and shared through Git before another computer can receive them.

## 12. Execution Autonomy and Approval Proportionality

Scale planning, questions, approvals, delegation, verification, and reporting to the risk
and size of the work. This is the default working approach, not an additional process step.

| Work | How to proceed |
|---|---|
| Low risk: clear scope, reversible, no new decision | Do it directly, without an upfront plan or approval request. Report at Level 1 (Section 5). |
| Medium: several files or steps, clear goal, some open choices | Proceed. Ask only about ambiguities or choices that materially change the result. Share a plan only when it helps the user decide. |
| High risk: actions listed in `security-policy.md` Section 2; scope, cost, security, or architecture changes (`task-decomposition-and-dependency-management.md` Section 10); data loss or irreversible operations | Obtain approval before execution. |

- When the risk level is unclear, treat the work as the next higher level.
- Do small, low-risk, bounded work in the main session; delegate feature and specialist
  work as described in Section 10. Do not coordinate multiple agents when one is sufficient.
- Do not resubmit approved decisions for approval. An approval covers the agreed scope,
  including all steps of an approved multi-step plan. Stop and report only on unexpected
  risk, a required out-of-scope change, or an unresolved problem. Reopening approved gates
  follows `project-lifecycle.md` Section 7 (Approved Gates).
- Choose verification depth by risk (`integration-review.md` Section 9). Failed, skipped,
  or unverified checks are always reported.
- Provide a detailed analysis, plan, or report when the user explicitly asks for one.

### Clarification and Assumptions

Requirements are gathered once, at the start (`project-lifecycle.md` Section 9, Requirements
Discovery). Afterwards, agents and the Orchestrator do not ask the user what the project
documents already answer.

1. Before asking, check the approved `docs/requirements.md` (including its Decision Log),
   `docs/architecture.md`, ADRs, and the feature design.
2. Ask the user only when the gap affects security or authorization, scope (adding, removing,
   or changing an approved requirement), a significant architecture decision
   (`project-lifecycle.md` Section 5, ADR triggers), data loss or retention, or cost. Collect
   such questions and ask them together, each with a recommended answer.
3. Otherwise, choose the conventional option that best fits the approved requirements, state
   it in the handoff under Assumptions, and continue. Agents escalate a gap to the
   Orchestrator, not to the user.
4. The Orchestrator records each assumption and minor decision in the Decision Log of
   `docs/requirements.md` as part of integration. The user can review or override them at
   the next gate; an override is recorded as a change, not as a new question.

### Token and Usage Budget

Usage is limited. These rules add to Section 10 (main session versus delegation; no agents
for small work) and `project-lifecycle.md` Section 7 (checkpoints), which are not repeated here.

- Verify only the area a change affects. Do not request tests or reviews after every change;
  run them where Section 8 and `integration-review.md` Section 9 require.
- Do not rerun a passed test or check unless the behavior it covers has changed.
- Read large files and logs only in the needed parts (search, line ranges, counts); do not load
  whole logs or generated output into the main session.
- Do not generate large synthetic data. Measure with a small sample first.
- When one operation (a request, tool output, pasted input, or agent run) is expected to exceed
  about 50k tokens, state the estimate and obtain user approval first.
- Plan expensive real high-context tests as a separate task with an estimated cost and a stop
  condition, approved in advance; do not run them inside another task.
- Before a large task, consider the Orchestrator's accumulated context and recommend a
  checkpoint at a safe boundary (`project-lifecycle.md` Section 7).
- Keep reports and verification requests proportionate (Section 5, Reporting Levels); do not
  ask the user to check what the Orchestrator can check itself.
