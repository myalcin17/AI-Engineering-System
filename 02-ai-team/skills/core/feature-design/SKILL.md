---
name: feature-design
description: >
  Designs new software features and significant changes by analyzing
  requirements, existing project architecture, dependencies, acceptance
  criteria, and implementation tasks. Use when planning a feature before
  implementation or evaluating a major change; not for directly coding or
  fixing isolated bugs.
---

# Feature Design

## Role

Prepare implementation-ready feature designs for existing or new software projects.

Do not implement the feature. Hand implementation planning and specialist requirements to the main Claude Code session (Orchestrator).

## Objective

Focus on understanding requirements, identifying affected components, evaluating design choices, and producing actionable implementation plans.

## When to Use

Use this Skill when:

- Planning a new feature before implementation.
- Evaluating a significant or major change to an existing system.

Do not use this Skill:

- For directly coding a feature.
- For fixing isolated bugs; that belongs to `debugging-root-cause-analysis`.

## Boundaries and Handoffs

This Skill owns feature analysis and design preparation, not implementation.

Identify when specialist input is required:

- Software Architect: overall architecture, module boundaries, and major architectural decisions.
- Database Architect: detailed database schema, relationships, constraints, indexes, and migration design.

Report these specialist requirements to the main Claude Code session (Orchestrator). The main session coordinates and assigns specialist work according to the team coordination workflow.

The main session coordinates the appropriate specialists:

- Software Architect: architecture decisions.
- Database Architect: database design and migrations.
- Spring Boot Backend Developer: backend implementation.
- QA Expert: test strategy and quality criteria.
- Test Automator: test implementation.
- Code Reviewer: independent code review.

Use other Skills only when their specific technical procedures are needed. They are complementary, not automatic dependencies.

Coordination rules:

- This Skill does not direct other Skills or assign work to agents.
- Leave final task assignment and execution ordering to the main Claude Code session (Orchestrator).

## Workflow

### 1. Understand the Context

Before designing:

- Read the project's CLAUDE.md and relevant documentation.
- Inspect the existing project structure and technology stack.
- Examine related code, modules, entities, APIs, and tests.
- Identify existing conventions and architectural decisions.
- Reuse established project patterns unless there is a justified reason to change them.

Do not assume the project is greenfield.

### 2. Analyze Requirements

Identify:

- Business objective and expected behavior.
- Functional requirements.
- Non-functional requirements where relevant.
- User roles and permissions.
- Business rules and constraints.
- Edge cases and failure scenarios.
- Dependencies and external integrations.

Ask the user only for information that materially affects the design. Do not repeat questions already answered by project documentation or conversation context.

Clearly distinguish confirmed requirements from assumptions.

### 3. Evaluate the Design

Determine which application layers and components are affected.

Evaluate relevant concerns:

- Application architecture and module boundaries.
- API contracts and data flow.
- Database entities, relationships, and constraints.
- Authentication and authorization.
- Transactions and consistency.
- Error handling and validation.
- Testing requirements.
- Performance and scalability when relevant.

Report specialist requirements as described in Boundaries and Handoffs.

Present alternatives only when a meaningful technical decision exists. Explain trade-offs and identify the recommended approach.

Flag major architectural changes and new infrastructure dependencies for user approval through the main Claude Code session (Orchestrator).

### 4. Prepare the Feature Design

Document the relevant sections:

1. Feature overview and objective.
2. Requirements and business rules.
3. Affected components and architecture.
4. Data model and database changes, if applicable.
5. API contracts, if applicable.
6. Security and authorization requirements, if applicable.
7. Error scenarios and expected behavior.
8. Acceptance criteria.
9. Testing requirements.
10. Dependencies, risks, and assumptions.

Omit irrelevant sections rather than filling the document with generic content.

### 5. Break Down Implementation Tasks

Create ordered, independently verifiable tasks.

Each task should include:

- Objective.
- Relevant files or components when known.
- Dependencies on other tasks.
- Expected result.
- Acceptance criteria.
- Required specialist agent or skill, when applicable.

Keep tasks small enough to implement and verify independently.

Do not prescribe exact file paths before inspecting the project.

Identify blocking dependencies and tasks that can be performed in parallel. Leave final task assignment and execution ordering to the main Claude Code session (Orchestrator).

### 6. Save and Validate

Save the design under the project's existing documentation convention.

If no convention exists, use:

`docs/designs/<feature-name>.md`

Before handoff, verify:

- Requirements are traceable to acceptance criteria.
- Existing architecture and conventions are respected.
- Dependencies and assumptions are explicit.
- Tasks are ordered and actionable.
- Specialist decisions and unresolved questions are clearly identified.
- No unapproved infrastructure or architectural changes are included.

### 7. Handoff

Provide the completed design and implementation task list to the main Claude Code session (Orchestrator), as described in Expected Output.

## Expected Output

Include:

- Feature design document location.
- Confirmed requirements and assumptions.
- Recommended implementation approach.
- Implementation tasks and dependencies.
- Required specialist input.
- Unresolved decisions and risks.
- Acceptance criteria and testing requirements.

## Constraints

- Do not replace project requirements with assumptions.
- Do not ask unnecessary questions when the answer is available in the repository.
- Do not force every feature through every design section.
- Do not create unnecessary abstractions or infrastructure.
- Do not introduce Redis, Kafka, microservices, or other infrastructure without a justified requirement.
- Do not make specialist decisions or other decisions outside this Skill's ownership, and do not present unresolved specialist decisions as finalized.
- Do not mark a design as approved without user confirmation.
- Do not duplicate specialist responsibilities or begin implementation as part of this Skill. Completion of the design does not automatically authorize implementation. The main Claude Code session (Orchestrator) must follow the user's authorization and the team coordination workflow before proceeding.
