# AI Engineering System

A version-controlled configuration system for [Claude Code](https://code.claude.com/docs) that turns a single Claude Code session into a coordinated AI software team for Java and Spring Boot backend development.

## Project Overview

**Purpose.** This repository is the single source of truth for the global rules, specialist agents, skills, workflows, and project templates used with Claude Code across all projects.

**Problem it solves.** Without shared configuration, every project and session starts from scratch: rules are repeated in each prompt, responsibilities between design, implementation, testing, and review blur, and project documentation either goes missing or grows into unmaintained Markdown. This system defines these concerns once, versions them in Git, and deploys them to Claude Code's user-level configuration so they apply consistently to every project.

**Relationship to Claude Code.** The repository uses standard Claude Code extension points:

| Repository content | Deployed to | Claude Code feature |
|---|---|---|
| Global rules | `~/.claude/CLAUDE.md` | User-level memory (loaded in every session) |
| Agents | `~/.claude/agents/` | Subagents |
| Skills | `~/.claude/skills/<name>/SKILL.md` | Skills |
| Workflows, policies, templates | `~/.claude/AI-Engineering-System/` | Reference documents read on demand |

No MCP servers or Hooks are configured by this system; the infrastructure layer only defines the policies for introducing them.

## System Architecture

The system is organized into three layers. Each layer owns a distinct kind of information and does not repeat the others.

| Layer | Name | Contains | Scope |
|---|---|---|---|
| 1 | AI Engineering Infrastructure | Global behavior rules, Git, security, MCP, and Hooks policies | All projects |
| 2 | AI Software Team | Specialist agents, skills, and coordination workflows | All projects |
| 3 | Project Context | Project-specific facts: requirements, stack, commands, conventions, architecture, decisions | One project |

```mermaid
flowchart TD
    L1["Layer 1 – Infrastructure<br/>global rules and policies"]
    L2["Layer 2 – AI Software Team<br/>agents, skills, workflows"]
    L3["Layer 3 – Project Context<br/>lives in each project's repository"]
    L1 --> L2
    L2 --> L3
```

- **Layer 1** defines how Claude Code behaves everywhere: correctness, scope control, approval requirements, and safety.
- **Layer 2** defines who does what and how: agent responsibilities, technical procedures, and coordination rules.
- **Layer 3** holds only what is specific to one project. Layers 1 and 2 are deployed globally; Layer 3 lives in each project's own repository, and only its project-neutral templates are deployed.

## Repository Structure

```
AI-Engineering-System/
├── 01-infrastructure/            Layer 1
│   ├── global-rules/CLAUDE.md    Global Claude Code instructions
│   ├── git-workflow/             Git practices
│   ├── security/                 Security and permissions policy
│   ├── mcp/                      MCP integration policy
│   └── hooks/                    Hooks policy
├── 02-ai-team/                   Layer 2
│   ├── agents/                   7 specialist agent definitions
│   ├── skills/
│   │   ├── core/                 10 core skills
│   │   └── conditional/          7 conditional skills
│   └── workflows/                5 coordination and lifecycle workflows
├── 03-projects/
│   └── templates/                Layer 3 project templates
│       ├── README.md
│       ├── CLAUDE.template.md
│       └── docs/requirements.md
└── 05-deployment/                PowerShell deployment scripts and guide
```

| Folder | Responsibility |
|---|---|
| [`01-infrastructure/`](01-infrastructure/) | Global rules and governance policies. The policies document requirements; they do not activate any configuration. |
| [`02-ai-team/agents/`](02-ai-team/agents/) | Role, responsibility boundaries, and deliverables of each specialist agent. |
| [`02-ai-team/skills/`](02-ai-team/skills/) | Reusable technical procedures, grouped into `core` and `conditional`. Each skill follows the same seven-section structure. |
| [`02-ai-team/workflows/`](02-ai-team/workflows/) | Orchestration, routing, decomposition, integration, and project lifecycle rules. |
| [`03-projects/templates/`](03-projects/templates/) | Starting files for a new project repository. |
| [`05-deployment/`](05-deployment/) | Install, update, and backup scripts for the user-level Claude Code directory. |

## AI Software Team

### Orchestrator

The main Claude Code session acts as the **Orchestrator**. It interprets the request, decomposes complex work, selects agents and skills, assigns a single owner to each task and file, manages dependencies, integrates the results, and reports verified outcomes. Simple tasks are handled directly; delegation is used only when it adds value. Specialist agents report back to the Orchestrator and do not delegate to each other.

### Specialist Agents

| Agent | Responsibility |
|---|---|
| [software-architect](02-ai-team/agents/software-architect.md) | System architecture, module boundaries, API design, technology evaluation, architecture decision records |
| [database-architect](02-ai-team/agents/database-architect.md) | Relational schema design, migrations, data integrity, PostgreSQL performance |
| [spring-boot-backend-developer](02-ai-team/agents/spring-boot-backend-developer.md) | Java and Spring Boot implementation, REST APIs, persistence, security, debugging |
| [frontend-developer](02-ai-team/agents/frontend-developer.md) | UI design of features, web frontend implementation (React with TypeScript by default), component tests |
| [qa-expert](02-ai-team/agents/qa-expert.md) | Test strategy, risk analysis, test scenario design, release readiness |
| [test-automator](02-ai-team/agents/test-automator.md) | Implementation, execution, and maintenance of automated tests |
| [code-reviewer](02-ai-team/agents/code-reviewer.md) | Independent review for correctness, security, performance, and maintainability; does not modify files unless authorized |

### Skills

Skills provide procedures, not ownership. They are selected per task; none is loaded by default.

**Core skills** – used across typical backend projects:

| Skill | Area |
|---|---|
| [feature-design](02-ai-team/skills/core/feature-design/SKILL.md) | Feature analysis, design documents, implementation task plans |
| [spring-boot-api-development](02-ai-team/skills/core/spring-boot-api-development/SKILL.md) | REST controllers, DTOs, validation, pagination, response contracts |
| [jpa-hibernate](02-ai-team/skills/core/jpa-hibernate/SKILL.md) | Entities, relationships, repositories, fetch strategies, transactions |
| [postgresql-engineering](02-ai-team/skills/core/postgresql-engineering/SKILL.md) | Schemas, constraints, indexes, queries, Flyway/Liquibase migrations |
| [spring-security-jwt](02-ai-team/skills/core/spring-security-jwt/SKILL.md) | Authentication and authorization with first-party JWT tokens |
| [testing-strategy-and-automation](02-ai-team/skills/core/testing-strategy-and-automation/SKILL.md) | Test planning and JUnit 5, Mockito, MockMvc, Testcontainers tests |
| [debugging-root-cause-analysis](02-ai-team/skills/core/debugging-root-cause-analysis/SKILL.md) | Root-cause analysis of bugs, failures, and performance problems |
| [docker-containerization](02-ai-team/skills/core/docker-containerization/SKILL.md) | Dockerfiles, Compose, local container environments |
| [ci-cd-pipeline](02-ai-team/skills/core/ci-cd-pipeline/SKILL.md) | Build, test, and release pipelines (GitHub Actions by default) |
| [observability-monitoring](02-ai-team/skills/core/observability-monitoring/SKILL.md) | Structured logging, metrics, health checks, tracing |

**Conditional skills** – used only when the project explicitly requires the technology:

| Skill | Area |
|---|---|
| [redis-integration](02-ai-team/skills/conditional/redis-integration/SKILL.md) | Caching, key-value operations, distributed locks |
| [kafka-event-driven](02-ai-team/skills/conditional/kafka-event-driven/SKILL.md) | Event-driven messaging with Apache Kafka |
| [external-api-integration](02-ai-team/skills/conditional/external-api-integration/SKILL.md) | Third-party REST APIs, payment providers, webhooks |
| [file-storage-integration](02-ai-team/skills/conditional/file-storage-integration/SKILL.md) | File upload and download, local and S3-compatible storage |
| [react-frontend-development](02-ai-team/skills/conditional/react-frontend-development/SKILL.md) | React frontend development (used by the Frontend Developer) |
| [ui-design-and-visual-qa](02-ai-team/skills/conditional/ui-design-and-visual-qa/SKILL.md) | UI/UX design process (brief, direction, design system), measurable quality rubric, screenshot-based visual quality assessment |
| [performance-testing](02-ai-team/skills/conditional/performance-testing/SKILL.md) | Load, stress, spike, soak, and capacity testing |

### Agent and Skill Coordination

[`agent-skill-mapping.md`](02-ai-team/workflows/agent-skill-mapping.md) defines which skills each agent typically uses and routes common task types to agents. A shared skill never transfers ownership. For example, QA Expert and Test Automator both use `testing-strategy-and-automation`, but QA Expert owns the strategy and Test Automator owns the implementation.

## Workflow System

| Workflow | Defines |
|---|---|
| [agent-coordination.md](02-ai-team/workflows/agent-coordination.md) | Orchestrator responsibilities, single ownership, contract-based handoffs, context minimization, conflict handling |
| [agent-skill-mapping.md](02-ai-team/workflows/agent-skill-mapping.md) | Agent-to-skill routing and skill selection rules |
| [task-decomposition-and-dependency-management.md](02-ai-team/workflows/task-decomposition-and-dependency-management.md) | Task assignment format, dependency types, DAG-based execution, parallelization criteria |
| [integration-review.md](02-ai-team/workflows/integration-review.md) | Consistency checks, integration statuses, final integration report |
| [project-lifecycle.md](02-ai-team/workflows/project-lifecycle.md) | Layer 3 documents, ownership, triggers, update rules, lifecycle phases, and bootstrap |

A typical multi-agent task flows as follows:

1. **Decompose** – The Orchestrator splits the request into tasks with one owner, explicit inputs, file ownership, and acceptance criteria.
2. **Plan** – Dependencies are classified and ordered; independent tasks may run in parallel when their files do not overlap.
3. **Execute** – Agents work within their roles and return a structured handoff report.
4. **Integrate** – The Orchestrator checks contracts, data model, tests, build results, and documentation impact; Code Reviewer reviews independently.
5. **Report** – Only verified results are reported as successful.

The project lifecycle covers six phases, each ending at a user approval gate where applicable:

| Phase | Main output | Gate |
|---|---|---|
| 0. Initiation | `README.md`, `CLAUDE.md`, `docs/requirements.md` | G1: requirements approved |
| 1. Architecture | `docs/architecture.md`, ADR-0001 | G2: architecture approved |
| 2. Project skeleton | Buildable project, first migration, CI when required | G3: dependencies approved, first commit |
| 3. Feature cycle | Code, migrations, tests, updated documents | G4: design approved, G5: commit or merge |
| 4. Release | Release readiness, operations documentation | G6: release approved |
| 5. Maintenance | Fixes, superseding ADRs | G4–G6 as applicable |

## Project Context – Layer 3

Every project has its own Git repository. Project documentation lives next to the project code, not in this repository.

**Initial structure:**

```
<project-repo>/
├── README.md              Purpose, stack, commands, configuration names, document list
├── CLAUDE.md              Lifecycle phase, project conventions, approvals, active conditional skills
└── docs/
    └── requirements.md    Scope, roles, FR/NFR requirements with IDs, open questions
```

The project `CLAUDE.md` imports `README.md`, so commands are written once and remain available to Claude Code. The template is stored as `CLAUDE.template.md` so that Claude Code does not load it as instructions before it is copied into a project.

**Documents created when needed:**

| Document | Created when |
|---|---|
| `docs/architecture.md` | The architecture phase begins (arc42-based sections with C4 diagrams, as needed) |
| `docs/adr/NNNN-<title>.md` | A decision is costly to reverse: stack, new infrastructure, security model, module boundaries |
| `docs/designs/<feature>.md` | The `feature-design` skill applies |
| `docs/test-strategy.md` | Before the first release, or when the second significant feature starts |
| `docs/operations.md` | The application first runs outside local development |
| `CHANGELOG.md` | The first versioned release is prepared |
| `.claude/rules/<topic>.md` | A convention applies only to specific paths |

**Single source of truth.** Each kind of information has one authoritative location. API contracts come from OpenAPI, the database schema from migration files, and test results from test code and reports; none of these is duplicated in Markdown. Other documents reference requirements and decisions by ID or path instead of copying them. See [project-lifecycle.md](02-ai-team/workflows/project-lifecycle.md) for document ownership and update rules.

## Working Across Multiple Computers

Install the same approved version of this system on each developer's computer. Each person uses their own Claude Code account. The AI-Engineering-System repository is only the reusable AI-team configuration; each application has a separate Git repository shared by its developers. For teams, project bootstrap asks for the developer count and records responsibilities and the collaboration mode in the project `CLAUDE.md`. Sequential handoff is the default unless parallel work is explicitly selected. See [the two-computer quick guide](05-deployment/README.md#quick-guide-using-the-system-on-two-computers) and [Agent Coordination Section 13](02-ai-team/workflows/agent-coordination.md).

## Installation and Deployment

**Prerequisites:** Windows, Windows PowerShell, Git, and Claude Code. The scripts copy files only and do not require the `claude` executable.

The scripts deploy this repository to `%USERPROFILE%\.claude`. Run them from the repository root:

| Command | Effect |
|---|---|
| `.\05-deployment\install.ps1 -WhatIf` | Preview the initial deployment without changing files |
| `.\05-deployment\install.ps1` | Back up an existing `.claude` directory, then deploy agents, skills, infrastructure documents, workflows, and templates; create the global `CLAUDE.md` only if none exists |
| `.\05-deployment\install.ps1 -ReplaceGlobalInstructions` | Same as above, but replace an existing global `CLAUDE.md` |
| `.\05-deployment\update.ps1` | Back up, then copy all current source files again; never overwrites the global `CLAUDE.md` |
| `.\05-deployment\backup.ps1` | Create a backup only |

Common parameters: `-SkipBackup` (install and update), `-ClaudeHome <path>` (all scripts), `-BackupRoot <path>` (backup), and `-WhatIf` (all scripts).

Safety behavior:

- Do not edit deployed files directly; change this repository and run `update.ps1` again.
- MCP servers, Hooks, and `settings.json` permissions are not created or modified.
- Files removed from the source are not deleted from the destination.
- Backups are written to `%USERPROFILE%\AI-Engineering-System-Backups\<timestamp>\`. A backup is a full copy of the `.claude` directory, which can include local credentials and session history; store it accordingly.

The full deployment guide, including the destination layout and verification commands, is in [05-deployment/README.md](05-deployment/README.md).

## Starting a New Project

1. **Create a separate repository** for the project. Never create project code or documents inside this repository.
2. **Open Claude Code** in the new project directory.
3. **Bootstrap from the templates** deployed to `~/.claude/AI-Engineering-System/templates/`:
   - `README.md` → `README.md`
   - `CLAUDE.template.md` → `CLAUDE.md`
   - `docs/requirements.md` → `docs/requirements.md`
4. **Fill in the templates** with confirmed information only; mark unknown values `TBD` and remove guidance comments and unused sections.
5. **Add `CLAUDE.local.md` to `.gitignore`** for personal, uncommitted instructions.
6. **Answer the requirements discovery questions once** (each comes with a recommended default), then **approve the requirements** (Gate G1). The approved document is the requirements baseline; later non-critical gaps are resolved as recorded assumptions in its Decision Log instead of new questions. Continue with the architecture phase.

The Orchestrator follows these steps when asked to start a project. The authoritative procedure is section 9 of [project-lifecycle.md](02-ai-team/workflows/project-lifecycle.md).

## Design Principles

- **Modular architecture.** Three layers with separate responsibilities; a modular monolith is preferred for projects when it satisfies the requirements.
- **Specialized agents.** Each agent has explicit boundaries, one owner per task and file, and coordination through the Orchestrator instead of agent-to-agent communication.
- **Need-based skill usage.** Skills are selected per task. Conditional skills, and technologies such as Redis, Kafka, or microservices, are introduced only for a justified requirement.
- **No unnecessary documentation.** A project starts with three documents; others are created only when a defined trigger occurs. Information that can be derived from code is not duplicated in Markdown.
- **Security and controlled deployment.** Least-privilege policies, explicit user approval for consequential or destructive actions, no secrets in configuration, backups before deployment, and no automatic activation of MCP servers or Hooks.
