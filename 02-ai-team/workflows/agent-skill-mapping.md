# Agent–Skill Mapping

## 1. Purpose

This document defines how the AI Software Team selects and assigns its shared Skills to specialist agents.

It establishes recommended Skill usage, not mandatory permanent assignments.

Skills remain available in the shared library. The Orchestrator selects Skills according to the actual task requirements.

This document complements:

- `agent-coordination.md`
- Individual agent definitions
- Core and conditional Skill definitions

## 2. Skill Selection Principles

The Orchestrator must follow these rules:

1. Select Skills based on the task, not merely on agent availability.
2. Use only Skills that provide relevant expertise or a distinct procedure.
3. Do not load all Skills by default.
4. Do not preload Skills into every agent.
5. Allow multiple agents to use the same Skill when their responsibilities require it.
6. Do not introduce a technology simply because a related Skill exists.
7. Prefer the smallest useful Skill combination.
8. Use conditional Skills only when the project architecture or task explicitly requires them.
9. Do not use a Skill as a substitute for an agent's defined responsibility.
10. If a Skill conflicts with an approved project decision or architecture contract, escalate the conflict rather than silently overriding the decision.

## 3. Core Agent–Skill Mapping

The following matrix defines the recommended relationship between agents and core Skills.

| Agent | Primary Skills | Additional Skills When Relevant |
|---|---|---|
| Software Architect | feature-design | observability-monitoring, postgresql-engineering |
| Database Architect | postgresql-engineering, jpa-hibernate | debugging-root-cause-analysis |
| Spring Boot Backend Developer | spring-boot-api-development, jpa-hibernate, debugging-root-cause-analysis | spring-security-jwt, postgresql-engineering, docker-containerization, ci-cd-pipeline, observability-monitoring |
| Frontend Developer | react-frontend-development and ui-design-and-visual-qa (conditional, when the project has an approved web frontend), debugging-root-cause-analysis | testing-strategy-and-automation (component tests) |
| QA Expert | testing-strategy-and-automation | debugging-root-cause-analysis, observability-monitoring |
| Test Automator | testing-strategy-and-automation, debugging-root-cause-analysis | docker-containerization, ci-cd-pipeline |
| Code Reviewer | debugging-root-cause-analysis | spring-boot-api-development, spring-security-jwt, jpa-hibernate, postgresql-engineering, testing-strategy-and-automation |

### Responsibility Split for Shared Testing Skills

QA Expert and Test Automator both use `testing-strategy-and-automation`, but for different, non-overlapping responsibilities:

| Responsibility | Owner |
|---|---|
| Test strategy, risk assessment, test scope, and test levels | QA Expert |
| Test scenario and test case design, acceptance and quality criteria | QA Expert |
| Defect assessment and release readiness | QA Expert |
| Implementation of automated tests | Test Automator |
| Execution of automated tests and verification of their results | Test Automator |
| Maintenance of automated tests and test data | Test Automator |

The Test Automator implements the scope approved by the QA Expert. The QA Expert evaluates whether the executed tests sufficiently cover the identified risks. Neither role takes over the other's responsibility because they share a Skill.

## 4. Conditional Skill Mapping

Conditional Skills are activated only when their corresponding technology or task is relevant.

| Conditional Skill | Primary Agent | Additional Agent |
|---|---|---|
| redis-integration | Spring Boot Backend Developer | Software Architect |
| kafka-event-driven | Spring Boot Backend Developer | Software Architect |
| external-api-integration | Spring Boot Backend Developer | Software Architect |
| ui-design-and-visual-qa | Frontend Developer | QA Expert (design review, visual quality assessment), Test Automator (screenshot evidence), Code Reviewer (design-system adherence) |
| react-frontend-development | Frontend Developer | Software Architect, Spring Boot Backend Developer (backend API changes only), QA Expert, Test Automator, Code Reviewer |
| file-storage-integration | Spring Boot Backend Developer | Database Architect, Software Architect |
| performance-testing | QA Expert | Test Automator, Software Architect |

The primary agent owns the main technical work within its role. Additional agents contribute only within their respective responsibilities.

### React Frontend Development

The Frontend Developer owns React frontend work: the UI section of feature designs, the implementation, and the component tests of new UI work. The Orchestrator does not implement frontend features. Small frontend changes follow the main-session criteria in `agent-coordination.md` Section 10, like any other change.

Additional agents contribute only within their existing roles:

- Software Architect: Frontend/backend boundaries, API contracts, and the non-UI parts of a feature design.
- Spring Boot Backend Developer: Backend API changes required by the frontend, not frontend implementation.
- QA Expert: Frontend test strategy, scenarios, and UI quality criteria.
- Test Automator: End-to-end tests, test-only changes, and frontend test infrastructure.
- Code Reviewer: Independent review of frontend code.

### UI/UX Design Competencies

Use `ui-design-and-visual-qa` in every project with a web user interface. The table below defines who applies which design competency and when. The procedure and the quality bar are defined only in the Skill and its references.

| Situation | Competency | Owner | Output |
|---|---|---|---|
| Requirements (Phase 0, G1) | UI quality target and references | Orchestrator with the owner | UI quality NFR in `docs/requirements.md` |
| Architecture (Phase 1, G2), or the first UI change in an existing project without a design system | Design brief, direction, design system, screen designs | Frontend Developer | `docs/ui-guidelines.md` |
| Before UI implementation (G2 or G4) | Design review against the brief and the rubric | QA Expert | Review findings and readiness |
| Feature with a user interface | UI section of the design, implementation, self-check | Frontend Developer | Design section, code, component tests, screenshots |
| Any UI change | Screenshot evidence | Test Automator | Capture setup and catalog coverage |
| Before G5 and G6 | Visual quality assessment and fix loop | QA Expert scores; Frontend Developer fixes | Passing rubric report |
| Code review of UI changes | Design-system adherence | Code Reviewer | Findings |

### Performance Testing

- QA Expert: Decides whether performance testing is in scope and defines objectives, workload assumptions, and acceptance thresholds as part of the overall test strategy.
- Test Automator: Implements and executes performance test scripts and reports measured results.
- Software Architect: Evaluates architectural implications of identified capacity limits.

`performance-testing` remains a separate Skill. It is not part of the general scope of `testing-strategy-and-automation`.

## 5. Agent Responsibilities When Using Shared Skills

A shared Skill does not transfer ownership of an agent's responsibilities.

### Software Architect

- Uses feature-design to structure features and define technical boundaries.
- Defines architectural contracts and integration requirements.
- Uses database and observability guidance when evaluating architectural decisions.
- Does not replace Database Architect in detailed schema design.
- Does not implement backend features.

### Database Architect

- Uses postgresql-engineering for relational database design and migration decisions.
- Uses jpa-hibernate to evaluate persistence mapping and ORM implications.
- Owns database design deliverables.
- Does not implement general application services or API controllers.

### Spring Boot Backend Developer

- Uses spring-boot-api-development for REST API implementation.
- Uses jpa-hibernate for entity mapping, repositories, and persistence behavior.
- Uses spring-security-jwt when implementing authentication and authorization.
- Uses postgresql-engineering for database integration and transaction-related implementation.
- Uses infrastructure Skills only when the assigned task includes those concerns.
- Does not independently redefine approved architecture or database contracts.

### Frontend Developer

- Uses react-frontend-development for UI structure, components, routing, forms, state, and API integration.
- Uses ui-design-and-visual-qa for the design brief, direction, design system, and screen designs, and for the self-check and the fixes in the visual quality loop.
- Uses testing-strategy-and-automation for the component tests of its own UI work.
- Uses debugging-root-cause-analysis when diagnosing frontend defects.
- Owns the UI section of feature designs and the frontend implementation.
- Does not change the API contract or backend code; reports the needed changes to the Orchestrator.

### QA Expert

- Uses testing-strategy-and-automation to define test strategy, coverage, risk, and acceptance criteria.
- Uses debugging-root-cause-analysis to investigate reported defects.
- Uses observability-monitoring when evaluating operational quality and diagnostic requirements.
- Uses ui-design-and-visual-qa for the design review and the scored visual quality assessment.
- Uses performance-testing to define performance-test scope, objectives, and acceptance thresholds when performance testing is required.
- Owns test strategy, test scenario design, and quality assessment, not test implementation.

### Test Automator

- Uses testing-strategy-and-automation to implement the approved test strategy.
- Uses debugging-root-cause-analysis when diagnosing failing tests.
- Uses Docker and CI/CD Skills when test execution requires containerized or pipeline integration.
- Uses performance-testing to implement and execute approved performance test scripts.
- Uses ui-design-and-visual-qa to set up and maintain the screenshot evidence.
- Owns automated test implementation, execution, and verification of test results.
- Does not redefine the overall QA strategy without coordination.

### Code Reviewer

- Uses debugging-root-cause-analysis when investigating potential defects.
- Uses relevant technical Skills to evaluate implementation against established conventions.
- Reviews security, persistence, API, and testing concerns within the assigned scope.
- Does not take over implementation or modify reviewed files without explicit authorization.

## 6. Skill Selection by Task Type

The Orchestrator may use the following task-oriented guidance.

| Task Type | Recommended Agents | Relevant Skills |
|---|---|---|
| New feature design | Software Architect | feature-design |
| REST endpoint implementation | Backend Developer | spring-boot-api-development |
| Authentication and authorization | Backend Developer, Security review through Code Reviewer | spring-security-jwt |
| Entity and repository implementation | Backend Developer, Database Architect when design is needed | jpa-hibernate, postgresql-engineering |
| Database schema or migration | Database Architect | postgresql-engineering |
| Test strategy | QA Expert | testing-strategy-and-automation |
| Automated test implementation | Test Automator | testing-strategy-and-automation |
| Production or development defect investigation | Relevant specialist, Code Reviewer when needed | debugging-root-cause-analysis |
| Containerization | Backend Developer | docker-containerization |
| CI/CD pipeline setup | Backend Developer, Test Automator | ci-cd-pipeline |
| Monitoring and diagnostics | Software Architect, Backend Developer | observability-monitoring |
| Redis integration | Backend Developer, Software Architect when architectural evaluation is needed | redis-integration |
| Kafka integration | Backend Developer, Software Architect when architectural evaluation is needed | kafka-event-driven |
| External service integration | Backend Developer | external-api-integration |
| Project design system (direction, tokens, components, screens) | Frontend Developer; QA Expert for the design review | ui-design-and-visual-qa |
| UI design of a feature | Frontend Developer (UI section), Software Architect (rest of the design) | ui-design-and-visual-qa, feature-design |
| React frontend implementation | Frontend Developer; Backend Developer only for required backend API changes | react-frontend-development |
| Frontend end-to-end tests and test infrastructure | Test Automator | testing-strategy-and-automation |
| Screenshot evidence for the visual quality assessment | Test Automator | ui-design-and-visual-qa |
| Visual quality assessment | QA Expert | ui-design-and-visual-qa |
| Fixes from the visual quality assessment | Frontend Developer | ui-design-and-visual-qa, react-frontend-development |
| File storage implementation | Backend Developer, Database Architect for metadata design | file-storage-integration |
| Load and performance testing | QA Expert for scope and thresholds, Test Automator for scripts and execution | performance-testing |
| Monitoring gap found during investigation | Relevant specialist | observability-monitoring, with debugging-root-cause-analysis for the specific failure |

This table is a routing guide. The Orchestrator must still evaluate actual dependencies, scope, and project architecture before delegation.

## 7. Skill Combination Rules

Multiple Skills may be selected for a task when each contributes a distinct responsibility.

Examples:

### Example A: New secured REST endpoint

- spring-boot-api-development
- spring-security-jwt
- jpa-hibernate

Use only the Skills relevant to the endpoint's actual security and persistence requirements.

### Example B: Database migration

- postgresql-engineering
- jpa-hibernate, if ORM mappings are affected

Database Architect owns the migration design. Backend Developer updates affected application code when assigned.

### Example C: Automated integration testing

- testing-strategy-and-automation
- docker-containerization, if containers are required
- debugging-root-cause-analysis, if failures need investigation

Do not load unrelated Skills simply because they appear in the same workflow.

## 8. Orchestrator Decision Process

Before delegating a task, the Orchestrator must:

1. Identify the task type and required outcome.
2. Determine which specialist agent owns the work.
3. Identify the Skills that directly support the task.
4. Check whether any conditional technology is actually required.
5. Identify dependencies and possible parallel work.
6. Assign file ownership and task boundaries.
7. Provide only the necessary context and contracts.
8. Define expected deliverables and acceptance criteria.

After execution, the Orchestrator collects outputs and coordinates integration review according to `agent-coordination.md`.

## 9. Maintenance

Update this mapping only when:

- A new agent is introduced or an existing agent's responsibility changes.
- A Skill is added, removed, or significantly redefined.
- Repeated task execution reveals a genuine routing gap.
- Responsibility overlaps or conflicts are identified.

Do not create permanent agent-to-skill assignments merely to make the mapping appear complete.