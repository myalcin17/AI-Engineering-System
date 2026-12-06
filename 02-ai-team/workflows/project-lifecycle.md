# Project Lifecycle & Project Context

## 1. Purpose

This document defines the Layer 3 project context: which documents a project repository contains, who owns them, when they are created and updated, and how a project moves from idea to maintenance.

It complements:

- `agent-coordination.md`
- `agent-skill-mapping.md`
- `task-decomposition-and-dependency-management.md`
- `integration-review.md`

Layer boundaries:

- Layer 1 (global rules and infrastructure policies) defines general behavior, Git, security, MCP, and Hooks rules.
- Layer 2 (Agents, Skills, and workflows) defines roles, technical procedures, and coordination.
- Layer 3 contains only project-specific facts: scope, requirements, stack, commands, conventions, architecture, and decisions.

Project documents must not repeat Layer 1 or Layer 2 content. Reference it instead.

## 2. Project Repository Structure

Every project has its own repository. Project documents live in that repository, next to the code, not in the AI-Engineering-System management repository.

```
<project-repo>/
├── README.md                  core
├── CLAUDE.md                  core
├── CLAUDE.local.md            optional, personal, ignored by Git
├── CHANGELOG.md               triggered
├── .claude/rules/*.md         triggered
└── docs/
    ├── requirements.md        core
    ├── architecture.md        created in Phase 1
    ├── adr/NNNN-<title>.md    triggered
    ├── designs/<feature>.md   triggered
    ├── test-strategy.md       triggered
    ├── ui-guidelines.md       triggered
    └── operations.md          triggered
```

Core documents exist from Phase 0. `docs/architecture.md` is created in Phase 1. Every other document is created only when its trigger in Section 5 occurs. Do not create empty or placeholder documents.

## 3. Single Source of Truth

Each kind of information has exactly one authoritative location. Other documents reference it by path or ID and never copy its content.

| Information | Authoritative source | Not in Markdown |
|---|---|---|
| API contract | OpenAPI generated from code, or a committed `openapi.yaml` in contract-first projects | No hand-written endpoint lists |
| Database schema | Migration files (Flyway or Liquibase) | No table or column documentation |
| Test coverage and results | Test code and test reports | No copied test results |
| Dependencies and versions | Build file (`pom.xml` or `build.gradle`) | Only the stack summary in `README.md` |
| Commands and configuration names | `README.md` | Not repeated in `CLAUDE.md` (imported instead) |
| Requirements and business rules | `docs/requirements.md` (IDs `FR-xx`, `NFR-xx`, `BR-xx`) | Designs and tests reference IDs, not text |
| Assumptions, minor decisions, and changes to approved requirements | Decision Log in `docs/requirements.md` (IDs `D-xx`) | Not repeated in handoffs or `CLAUDE.md`; referenced by ID |
| Architecture overview | `docs/architecture.md` | Rationale belongs in ADRs |
| Significant decisions | `docs/adr/` | Not re-explained elsewhere; the Decision Log references the ADR |
| Feature designs | `docs/designs/` | Not copied into requirements |

## 4. Document Ownership

Each document has one owner. Other agents contribute through the Orchestrator, as defined in `agent-coordination.md`.

| Document | Owner | Contributors / approval |
|---|---|---|
| `README.md` | Orchestrator creates; Spring Boot Backend Developer maintains commands and configuration names | — |
| `CLAUDE.md` | Orchestrator | User approves changes |
| `docs/requirements.md` | Orchestrator | User approves; QA Expert reviews testability |
| `docs/architecture.md` | Software Architect | Database Architect provides data input; user approves |
| `docs/adr/` | Software Architect; Database Architect for detailed database decisions | User approves significant decisions |
| `docs/designs/` | Agent applying `feature-design` (see `agent-skill-mapping.md`); Frontend Developer for the UI section | User approves before implementation |
| `docs/test-strategy.md` | QA Expert | Test Automator provides automation input |
| `docs/ui-guidelines.md` (project design system) | Frontend Developer | QA Expert performs the design review; user approves with the gate in which it is created |
| `docs/operations.md` | Spring Boot Backend Developer | — |
| `CHANGELOG.md` | Orchestrator | — |
| `.claude/rules/*.md` | Orchestrator | User approves |
| Migration files | Database Architect | — |

Test Automator owns test code and test results, not Markdown documents. Code Reviewer owns no document; it reports outdated or missing documentation as review findings within its existing role.

## 5. Document Creation Triggers

| Document | Create when |
|---|---|
| `docs/architecture.md` | Phase 1 begins. Use only the arc42 sections the project needs, with C4 context and container diagrams in Mermaid. |
| `docs/adr/NNNN-<title>.md` | A decision is costly to reverse: technology stack, new infrastructure or technology, security model, module boundaries, data ownership, or deviation from an established convention. ADR-0001 records the initial stack in Phase 1. |
| `docs/designs/<feature>.md` | The `feature-design` Skill applies, according to its own When to Use section. |
| `docs/test-strategy.md` | Before the first release is planned or when the second significant feature starts, whichever happens first. |
| `docs/ui-guidelines.md` | The project has a web user interface: in Phase 1, before any UI implementation. In an existing project without one, before the next UI change. |
| `docs/operations.md` | The application is first run outside a local development environment. |
| `CHANGELOG.md` | The first versioned release is prepared. |
| `.claude/rules/<topic>.md` | A convention applies only to specific paths and has had to be repeated. Use `paths` frontmatter. |

At every G5 and at the end of each phase, the Orchestrator checks this table and has due
documents created by their owners in the same cycle. If a due document is postponed, the
Orchestrator records it with the reason in the Resume point.

### ADR Format

Use the Nygard format: Title, Status, Context, Decision, Consequences.

- Number ADRs sequentially (`0001`, `0002`, ...). Never reuse a number.
- Keep each ADR to one decision and one or two pages.
- Do not edit an accepted ADR's decision. Record a change as a new ADR and mark the old one `Superseded by NNNN`.
- List ADRs in the decisions section of `docs/architecture.md`.

## 6. Documentation Update Rules

Update documentation in the same change set as the code that makes it outdated. Before an integration is reported as passed, the Orchestrator performs this documentation impact check:

| Change | Update | Owner |
|---|---|---|
| New, changed, or removed requirement; assumption or minor decision reported in a handoff | `docs/requirements.md`, including the Decision Log | Orchestrator |
| Build, test, run command, or configuration name | `README.md` | Spring Boot Backend Developer; Frontend Developer for frontend commands, routes, and environment variables |
| Module boundary, integration, or crosscutting concept | `docs/architecture.md` | Software Architect |
| Significant decision (Section 5) | New ADR | Software Architect or Database Architect |
| Test levels, environments, or release criteria | `docs/test-strategy.md` | QA Expert |
| Design direction, tokens, components, patterns, screen designs, or the screen and state catalog | `docs/ui-guidelines.md` | Frontend Developer |
| Deployment, environment variables, or recovery steps | `docs/operations.md` | Spring Boot Backend Developer |
| Stack, project convention, approval point, or active conditional Skill | `CLAUDE.md` | Orchestrator |
| Lifecycle phase change | `CLAUDE.md` | Orchestrator |

Rules:

- Do not update documents for changes that do not affect them.
- Remove outdated statements instead of adding contradicting ones.
- When a document is created, add it to the Documentation section of `README.md`.
- Keep `CLAUDE.md` under 200 lines.
- During the documentation impact check, review new or changed ADRs that exceed the Section 5 length target for repetition, unnecessary detail, and content copied from other authoritative sources (Section 3). Length alone is not a reason to reject an ADR or to split an existing one.

## 7. Lifecycle Phases

Delegation, handoffs, and integration in every phase follow the existing Layer 2 workflows. Actions that require approval under the security policy still require it in every phase.

| Phase | Agents | Outputs | Gate |
|---|---|---|---|
| 0. Initiation | Orchestrator with the user; QA Expert reviews testability | Project repository, `README.md`, `CLAUDE.md`, `docs/requirements.md` covering every Requirements Discovery topic (Section 9), including the UI quality target and references for a web UI (`ui-design-and-visual-qa`) | **G1:** Scope and requirements approved; this is the requirements baseline |
| 1. Architecture | Software Architect; Database Architect for the initial data model; Frontend Developer for the design system, reviewed by QA Expert | `docs/architecture.md`, ADR-0001, further ADRs when triggered, the API contract approach for a project with a frontend and a backend (generated or contract-first, Section 3), `docs/ui-guidelines.md` for a web UI, including information architecture and key user flows | **G2:** Architecture and ADRs approved |
| 2. Project skeleton | Spring Boot Backend Developer; Database Architect for the first migration; Frontend Developer for the frontend skeleton when the project has one | Buildable project, first migration, CI when required, commands in `README.md` | **G3:** New dependencies or tools approved; first commit authorized |
| 3. Feature cycle (repeats) | See Section 8 | Code, migrations, tests, updated documents, integration report | **G4:** Design approved · **G5:** Commit or merge authorized |
| 4. Release | QA Expert for release readiness, including a full visual quality assessment of the catalog; Spring Boot Backend Developer for `docs/operations.md`; Orchestrator for `CHANGELOG.md` | Release readiness assessment, operational documentation | **G6:** Release or deployment approved |
| 5. Maintenance | Specialist owning the affected area, using `debugging-root-cause-analysis` for defects | Fixes, superseding ADRs when decisions change | Gates G4–G6 as applicable |

G4 applies only when a design document was created under Section 5.

### Session Boundaries

Durable project files, not conversation history, carry state between sessions.

- After a gate is approved and after each completed feature cycle (G5), the Orchestrator
  completes the required document updates, updates the Resume point in `CLAUDE.md`, and
  recommends that the user start a new session with a short resume prompt (phase, next
  step, files to read first). This is a Planned Checkpoint.
- A new session reads `CLAUDE.md` (with its imports) and only the inputs of the next step.
  It does not re-read completed phase outputs unless the next step depends on them.
- A session that will change code or tests first runs the project's health check, as named in
  the Resume point. A failure is classified (`integration-review.md` Section 4.5) and fixed or
  reported before new work starts. The result updates the Resume point's Last verified line.
- Persist only phase and gate status, the Resume point, decisions (in `docs/requirements.md`
  or ADRs), and working preferences (in memory). Do not persist reports, review
  transcripts, or intermediate discussion.
- Within a phase, a new session is safe once all accepted decisions are written to their
  authoritative documents.

A new session is the primary way to end accumulated context. `/compact` is a secondary,
optional alternative used only when the user chooses it; its summary is not durable state, so
the Resume point is updated before it as before a new session. The Orchestrator recommends a
checkpoint; the user decides. It does not start a new session or run `/compact` unless the
user asks.

#### Checkpoint Types

| Checkpoint | Trigger | Orchestrator action |
|---|---|---|
| Planned Checkpoint | A gate is approved or a feature cycle completes (G5) | Document updates, Resume point, new-session recommendation (first rule above) |
| User-Initiated Pause | The user asks to pause or stop at any point, in any wording (for example "ara verelim", "bugünlük bu kadar", "burada duralım", "let's stop here") | Pause procedure below; no new work step starts |
| Context-Based Checkpoint | Observable signals of accumulated context at a safe boundary within a long phase | Context checkpoint procedure below |

**User-Initiated Pause.** A pause request obliges the Orchestrator to update the Resume point:

1. Check the state of running agent tasks and in-progress operations (builds, tests,
   migrations, multi-file changes, commits).
2. Complete what can be finished safely within the approved scope; start nothing new. Stop or
   leave the rest and record each item's actual state and how to continue. Never report an
   operation that did not run or did not finish as completed. A pause does not authorize a
   commit or any action that otherwise needs approval.
3. Write accepted decisions to their authoritative documents, or list them as open in the
   Resume point when that cannot be done now.
4. Update the Resume point (contents below), then read it back to verify the write succeeded.
5. Give the user a short summary: working state, open items, next step, and a resume prompt.

**Context-Based Checkpoint.** The Orchestrator cannot see its own context size directly, so it
uses observable signals. 150k tokens is an operational warning threshold confirmed by the
user's `/context` output, not a hard technical limit. Signals:

- A meaningful work stage of a long phase completed, such as an integrated feature-cycle step
  (Section 8) or a finished revision loop.
- Several agent hand-backs or revision rounds integrated in this session.
- Large outputs read in this session: full documents, long diffs, logs, test reports, or
  screenshots.
- The session already spans more than one feature cycle, or compaction has occurred.

When the signals are present at a safe boundary, the Orchestrator recommends that the user check
`/context`. At or above about 150k, it recommends a checkpoint at a safe boundary. Below the
threshold, it does not recommend a split on its own, and work continues. The user's explicit
decision applies regardless of the threshold: when the user accepts the recommendation or asks to
continue in a new session, the Orchestrator performs the same steps as a Planned Checkpoint and
gives a resume prompt for the new session. Split Boundaries still apply: during a critical
operation the checkpoint waits for the next safe boundary, and a request to pause follows the
User-Initiated Pause procedure, which records the unfinished state.

#### Split Boundaries

- Do not split during a critical operation: running agents whose results are not integrated, a
  partially applied migration, an unfinished multi-file change, a fix in progress for a failing
  build, or a commit in progress. Wait for the next safe boundary. A User-Initiated Pause is not
  delayed; its procedure records the unfinished state instead.
- Avoid unnecessary splits: not for short tasks, and not when the remaining step is short and
  depends on the current context.
- Before the transition to a new session, verify that the Resume point is current and
  sufficient: a new session can continue from `CLAUDE.md` and the listed files alone, the next
  step is concrete, and no accepted decision exists only in the conversation.

#### Resume Point Contents

The Resume point records the current state only, not a history, and stays short (`CLAUDE.md`
under 200 lines). It references authoritative sources (Section 3) instead of copying them.

- Completed work since the last checkpoint.
- Work in progress and pending work, with each item's actual state.
- Significant changed files, as paths. Include `CLAUDE.md` when the Resume point update leaves
  it with uncommitted changes.
- Technical and architectural decisions taken, by requirement ID, Decision Log ID, or ADR;
  decisions not yet written there are marked as open.
- Known defects and blockers.
- The next concrete step.
- Pause reason and working state (for example uncommitted changes or interrupted operations).
- Health check and Last verified, as defined above.

### Approved Gates

An approved gate is not re-reviewed. It is reopened only when the user requests it, a later
change contradicts an approved requirement, ADR, or contract, or a defect is found that the
approved output cannot satisfy. When reopened, only the affected requirement IDs, ADRs, or
sections are reviewed, and the change is recorded according to Section 6.

### Requirements Baseline

The `docs/requirements.md` approved at G1 is the requirements baseline. Agents and the
Orchestrator work from it and its Decision Log; a question it answers is not asked again
(`agent-coordination.md` Section 12, Clarification and Assumptions). After G1:

- A change to an approved requirement is recorded as a Decision Log entry of type Change with
  the affected IDs, and the requirement is updated in place. A change that affects scope,
  security, or a significant architecture decision needs the user's approval first; other
  changes are recorded and reported at the next gate.
- New requirements receive new IDs; removed ones are marked `Dropped`, never deleted or reused.

### Review Scope

The Agents column defines the complete review set for a phase. An additional review is added
only when the user requests it or when the Orchestrator names a specific risk the listed
reviewers do not cover, states it to the user, and limits the review to that risk. Agents
review only within their defined role.

## 8. Feature Cycle

1. Orchestrator links the feature to requirement IDs and confirms that their acceptance criteria are testable.
2. Software Architect produces the design when `feature-design` applies; for a feature with a user interface, Frontend Developer writes its UI section, and QA Expert reviews it against the design system and the rubric. For a feature with a frontend and a backend, the design fixes the API contract (operations, request and response shapes, errors, authorization) as the shared integration point. Contract changes during implementation go through the Orchestrator to both sides. Gate G4.
3. Database Architect designs and writes required migrations.
4. Spring Boot Backend Developer implements the backend with its tests. Frontend Developer implements the user interface with its component tests, in parallel once the API contract for the feature is fixed. In parallel, QA Expert prepares test scenarios, including UI scenarios. For a changed user interface, the visual quality loop of `ui-design-and-visual-qa` follows: Test Automator provides the screenshot evidence, QA Expert scores it, and Frontend Developer fixes the findings until the verdict is pass.
5. Test Automator implements and runs the approved automated tests, including integration tests and end-to-end tests against the running backend for features with a user interface.
6. Code Reviewer reviews independently.
7. Orchestrator performs `integration-review.md`, including requirement coverage and the documentation impact check (Section 6), and records reported assumptions in the Decision Log. Gate G5.

Steps 2–6 are performed by the named agents, not by the Orchestrator. A change that meets
the main-session criteria in `agent-coordination.md` Section 10 is not a feature cycle.
Skip steps that the feature does not need. Task assignment, dependencies, and parallel execution follow `task-decomposition-and-dependency-management.md`.

## 9. Project Bootstrap

Templates are deployed to `~/.claude/AI-Engineering-System/templates/`.

1. Confirm the project's own repository location with the user. Never create a project inside the AI-Engineering-System management repository.
2. Copy the templates without overwriting existing files:
   - `README.md` → `README.md`
   - `CLAUDE.template.md` → `CLAUDE.md`
   - `docs/requirements.md` → `docs/requirements.md`
3. Fill in the placeholders from information confirmed by the user or found in the repository. Do not invent requirements, versions, or commands. Mark unknown values `TBD`.
4. Remove template guidance comments and sections that do not apply.
5. Add `CLAUDE.local.md` to `.gitignore`.
6. Set the lifecycle phase in `CLAUDE.md` to Phase 0.
7. Before planning the delivery workflow, ask the user: **"Bu projeyi kaç kişi geliştirecek: tek kişi mi, takım mı?"**
   - **One developer:** record `Development mode: Individual` in the project `CLAUDE.md` and use the standard lifecycle. Do not create team handoff procedures.
   - **Team:** ask how many human developers will participate and record their names or identifiers, responsibilities, and the agreed collaboration mode in the project `CLAUDE.md`.
   - For a team that works at different times (the default when no parallel work is requested), use **sequential handoff**: only one human developer actively changes the project at a time. Before handing over, the current developer completes a checkpoint, verifies the working tree, commits and pushes the agreed changes to the shared project repository, and updates the Resume Point. The next developer pulls the latest shared branch before starting.
   - If the user explicitly wants simultaneous work, do not assume sequential rules are sufficient. Define task/file ownership, branch and integration rules before implementation, and avoid concurrent edits to the same files.
8. Request Gate G1 after the team setup and requirements baseline are recorded. Team setup does not change the requirements approval gate.

### Requirements Discovery

Before G1, the Orchestrator clarifies requirements once, so that development does not stop for
questions later. Cover each topic, or record it as not applicable:

1. Goal, target users, and roles with their permissions.
2. Scope: in scope, out of scope, and the first release.
3. Functional requirements, each with acceptance criteria.
4. Business rules: calculations, validations, limits, and state transitions.
5. Data: main entities, ownership, retention, import and export, privacy.
6. Non-functional requirements: security and authentication, performance, availability,
   accessibility, language and localization, platforms and viewports, and for a web UI the
   UI quality target with references.
7. Integrations and constraints: external systems, stack, hosting, budget, deadline.

Rules:

- Derive what the user's description and the repository already state; do not ask it.
- Ask the remaining questions as topic groups with sub-questions, each with a recommended
  default the user can accept as is. Never re-ask decided items.
- An unanswered non-critical item takes its recommended default, recorded in the Decision
  Log as an assumption. Open Questions keep only items that block G1.
- Write each group's decisions to `docs/requirements.md` in one update after the group is
  answered. G1 approval makes the document the requirements baseline (Section 7).

For an existing project, inspect the code first, derive the documents from it, and merge into existing files instead of replacing them.

The user should not need to explain the AI Engineering System in a long prompt. When the user asks to start a project using the system, the Orchestrator follows this bootstrap section, reads the deployed templates and workflows, and asks only the project setup questions not already answered by the repository or user. The developer-count question above is asked once and the answer is persisted in the project `CLAUDE.md`.

## 10. Maintenance of This Workflow

Update this document only when:

- The document set, ownership, or triggers prove insufficient in real projects.
- An agent's responsibilities or a Skill's output location change.
- A Layer 1 or Layer 2 change affects project context.

Do not add documents to the core set unless every project needs them.
