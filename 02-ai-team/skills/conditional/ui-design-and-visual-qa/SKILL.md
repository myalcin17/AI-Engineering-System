---
name: ui-design-and-visual-qa
description: >
  Professional UI/UX design and measurable visual quality for web
  applications: design brief, design direction, design system, and screen
  designs before implementation; Playwright screenshots as evidence; an
  independent assessment against a scored quality rubric; and a fix loop
  until the thresholds are met. Use when a web user interface is designed,
  built, changed, or accepted.
---

# UI Design and Visual Quality

## Role

Provide the procedure that turns a product's UI quality target into a designed, implemented, and independently verified user interface.

The procedure has two reference files:

- `references/quality-rubric.md`: the measurable definition of professional UI quality, shared by every project. It contains the dimensions, scoring anchors, blockers, and acceptance thresholds.
- `references/design-system-template.md`: the structure of the project's design system document (`docs/ui-guidelines.md`).

Each project chooses its own visual language. The quality bar is common to all projects.

## Objective

Every web UI built with this system reaches the quality level of a credible commercial product in its category, on every required viewport and theme. The result is proven by screenshots and a rubric score, not asserted.

## When to Use

Use this Skill when:

- A project with a web user interface defines its requirements (UI quality target), its architecture (design direction and design system), or its frontend skeleton.
- A screen, component, or style is created or changed.
- UI work is assessed for integration or release.

Do not use this Skill:

- To add dependencies (UI libraries, fonts, icon packages) without the approval the project requires. Design within the approved stack.
- To copy a reference product's layout, features, or brand. References calibrate the quality level only.
- For projects without a user interface.

## Boundaries and Handoffs

| Step | Owner | Output |
|---|---|---|
| UI quality target and references | Orchestrator with the owner (requirements, G1) | UI quality NFR; brief inputs |
| Design brief, direction, design system, screen designs | Frontend Developer | `docs/ui-guidelines.md` Sections 1–7 |
| Design review before implementation | QA Expert | Review findings; the design is ready or not ready |
| Implementation according to the design system | Frontend Developer (`react-frontend-development` or the approved stack) | Code, component tests |
| Screenshot capture | Test Automator | The capture setup and the evidence set |
| Visual quality assessment | QA Expert | Rubric report (`quality-rubric.md` Section 6) |
| Fixes | Frontend Developer | Code changes and a new capture |
| Independent code review | Code Reviewer | Findings, including design-system adherence |

The implementer never approves their own visual quality.

## Workflow

### 1. Design Brief

From the requirements' UI quality target and the owner's references, the Frontend Developer writes `docs/ui-guidelines.md` Section 1. If the requirements contain no UI quality target, the Orchestrator raises it with the owner before design starts. If the owner gives none, the default is the rubric thresholds.

### 2. Design Direction and Design System

The Frontend Developer completes `docs/ui-guidelines.md` Sections 2–5 (template) before implementation:

- **References:** examine each reference image or product. Record what makes it professional (hierarchy, density, surfaces, component treatment) and what is not taken over.
- **Direction:** decide the visual language and the layout model, including the mobile model, with reasons.
- **Tokens and components:** give each a concrete value and a defined state set. Every component the screens need is specified once.
- **Professional baseline:** the design must be able to reach a score of 5 on every rubric dimension. A design that can at best reach 3 (for example, unstyled native controls, no layout regions, no type scale) is rejected at review.

### 3. Screen Designs and Catalog

The Frontend Developer writes Section 6 (information architecture, key user flows, and screen designs for desktop and mobile) and Section 7 (the screen and state catalog, per viewport and theme).

### 4. Design Review

Before implementation, the QA Expert reviews Sections 1–7 against the brief and the rubric:

- Can every dimension reach 4 or more?
- Are all states and viewports designed?
- Are the contrast pairs of the tokens compliant?

Findings return to the Frontend Developer. Implementation starts when no blocker or high finding remains. In a feature cycle, this review is part of G4.

### 5. Implementation

- Implement tokens first, then shared components, then screens.
- Screens use only tokens and shared components. A new pattern is added to the design system first.
- Before handing off, the Frontend Developer captures screenshots and self-checks them against the rubric. The self-check is not the assessment.

### 6. Screenshot Evidence

The Test Automator sets up and maintains the capture:

- Use the project's approved browser test tool (Playwright by default), separate from the functional suites: its own configuration and command (for example `npm run visual:capture`), no reports read by traceability, not in CI unless approved.
- Capture every catalog entry at every viewport in scope (default desktop 1280×800 and mobile 390×844) and every theme in scope, as full-page screenshots, with deterministic data that looks realistic (varied titles, lengths, statuses).
- Set the locale and time zone of the product.
- Wait for the exact target state before capturing. Fail rather than save a wrong state.
- Simulate only the one request that a state needs (for example a server error).
- Use file names `<screen>--<state>--<viewport>[--<theme>].png`, written to a git-ignored directory. Screenshots are evidence for one run, not committed baselines.

### 7. Visual Quality Assessment

The QA Expert scores the evidence with `references/quality-rubric.md` and writes the report in its Section 6 format.

- **Verdict:** pass or fail against the thresholds in rubric Section 4.
- **Findings:** IDs continue the project's UI finding numbering.

### 8. Fix Loop

1. The Frontend Developer fixes all blockers and high findings, and the medium findings that keep a dimension below 4. Then they run the frontend checks and capture again.
2. The QA Expert re-scores the affected screen groups and checks for regressions on the others.
3. Repeat until the verdict is pass. If the thresholds are not met after three rounds, the Orchestrator reports the failing cells and the cause to the owner. UI work that has not passed is not complete.

## Expected Output

- `docs/ui-guidelines.md`, complete per the template, written before implementation and kept current.
- An implementation that uses only the design system's tokens and components.
- The capture command, with the evidence set of the last run.
- A passing rubric report, with the open findings (medium, low, suggestion) recorded in the project's defect record.

## Constraints

- Judge appearance only from screenshots or a running application.
- Do not claim a score, a pass, or a checked screen without the screenshot that shows it.
- Do not lower the rubric thresholds without a recorded owner decision.
- Do not change approved requirements, the API contract, or backend behavior to solve a design problem. Do not show features the product does not have.
- A model-based assessment does not replace the owner's manual acceptance or a formal accessibility audit when the project requires them.
