# Requirements – <Project Name>

<!-- Template: copied to docs/requirements.md during bootstrap. IDs are never reused.
Rules: ~/.claude/AI-Engineering-System/workflows/project-lifecycle.md (Sections 3, 4, 6, 7
Requirements Baseline, and 9 Requirements Discovery). -->

**Status:** Draft | Approved (<date>), requirements baseline

## 1. Goal

<The problem the project solves and the expected outcome.>

## 2. Scope

**In scope:**

- <item>

**Out of scope:**

- <item>

## 3. Users and Roles

| Role | Description | Permissions |
|---|---|---|
| <role> | <description> | <what the role may see and do> |

## 4. Functional Requirements

| ID | Requirement | Priority | Acceptance criteria | Status |
|---|---|---|---|---|
| FR-01 | <requirement> | <Must/Should/Could> | <testable criteria> | <Proposed/Approved/Done/Dropped> |

## 5. Business Rules

| ID | Rule | Applies to |
|---|---|---|
| BR-01 | <calculation, validation, limit, or state transition> | <FR IDs> |

## 6. Non-Functional Requirements

| ID | Category | Requirement | Measure |
|---|---|---|---|
| NFR-01 | <security, performance, availability, accessibility, localization, ...> | <requirement> | <confirmed target or TBD> |
| NFR-xx | UI quality (web UI only) | <quality target, tone, themes, viewports, references> | <visual quality assessment per `ui-design-and-visual-qa` rubric thresholds, or a recorded owner decision> |

## 7. Constraints

- <stack, hosting, integration, budget, or deadline constraint>

## 8. Decision Log

Assumptions, minor decisions, and changes to approved requirements. Significant decisions are
ADRs and are referenced here by number.

| ID | Date | Type | Related IDs | Decision and reason | Source | Status |
|---|---|---|---|---|---|---|
| D-01 | <date> | <Assumption/Decision/Change> | <FR/NFR/BR IDs or ADR> | <what was decided and why> | <user, or the agent that reported it> | <Active/Confirmed/Superseded by D-xx> |

## 9. Open Questions

Only questions that block G1 or the next gate. Non-critical gaps become assumptions in Section 8.

- <question>

## 10. Glossary

| Term | Definition |
|---|---|
| <term> | <definition> |
