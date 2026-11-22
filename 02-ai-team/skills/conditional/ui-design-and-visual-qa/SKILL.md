---
name: ui-design-and-visual-qa
description: >
  UI design standards for simple web applications and a visual quality
  check: capture desktop and mobile screenshots with Playwright, review them
  against a checklist, fix the findings, and capture again. Use when a web
  user interface is designed or changed, when project UI guidelines are
  created, or when the visual quality of screens must be checked.
---

# UI Design and Visual Quality Check

## Role

Provide the UI design standards and the visual quality procedure for projects with a web user interface.

The Frontend Developer applies this Skill to design screens, write the project UI guidelines, and run the visual check. The Test Automator applies it to set up screenshot capture. The QA Expert applies it to define visual acceptance criteria and to assess the results.

## Objective

Deliver interfaces that are simple, consistent, readable, and usable on desktop and mobile. Verify their appearance from rendered evidence (screenshots), not from code alone.

## When to Use

Use this Skill when:

- A screen, route, component, or style of a web frontend is created or changed.
- A project with a web frontend needs its UI guidelines (`docs/ui-guidelines.md`).
- A visual quality check is required before an integration review or a release.

Do not use this Skill:

- To introduce a design system, UI library, or visual regression service without an approved requirement.
- For projects without a user interface.
- As a replacement for functional tests or accessibility requirements defined by the project.

## Boundaries and Handoffs

This Skill owns UI design standards, the screen and state catalog, the screenshot procedure, the visual review checklist, and the visual finding format.

Complementary Skills, used only when needed:

- `react-frontend-development`: implementing the fixes in a React frontend.
- `testing-strategy-and-automation`: functional and end-to-end tests; screenshots in this Skill are review evidence, not assertions.

| Responsibility | Owner |
|---|---|
| Project UI guidelines, screen and state catalog, design of new screens | Frontend Developer |
| Screenshot capture setup and its maintenance | Test Automator |
| Running the capture, reviewing screenshots, fixing findings, capturing again | Frontend Developer |
| Visual acceptance criteria, release assessment, record of open findings | QA Expert |
| Independent review of the code changes | Code Reviewer |

## Workflow

### 1. UI Design Standards

Apply these standards unless the project's approved decisions say otherwise. Keep the design proportional: a simple product needs a clear and consistent interface, not a design system.

- **Layout:** one consistent page frame (header, navigation, main area). One main heading per page. Content width limited for readability. Related items grouped; actions next to what they act on.
- **Visual hierarchy:** one primary action per form or view. Secondary and destructive actions visually distinct from it. Destructive actions ask for confirmation.
- **Spacing and type:** a small spacing scale and a small type scale, defined once (for example as CSS custom properties) and reused. No ad-hoc values.
- **Color:** a small set of named colors, defined once. Status and errors are never shown by color alone. Text contrast at least 4.5:1 (3:1 for large text and for UI component boundaries).
- **States:** every screen defines loading, empty, error (field, form, or page), success feedback, and, where relevant, not found and session end. A page-level error offers a way forward (retry or back).
- **Forms:** visible labels, required fields marked, errors next to the field and summarized at the form, input kept after an error, a clear primary button that shows progress while sending.
- **Responsive:** usable at the project's mobile width without horizontal scrolling of the page. Tables either scroll inside their container or turn into readable stacked rows. Touch targets at least 24×24 CSS pixels; about 44 pixels for main actions.
- **Accessibility basics:** semantic structure, keyboard operation, visible focus, and focus moved sensibly after actions that remove or replace the focused element.
- **Text:** one UI language, consistent terms for the same action across screens, short and specific messages, no raw technical errors.

### 2. Project UI Guidelines

For a project with a web frontend, the Frontend Developer writes `docs/ui-guidelines.md`. It records only project-specific choices and references these standards instead of copying them:

- Page frame, the spacing, type, and color tokens, and where they are defined.
- Component and interaction patterns: buttons and links, forms, tables and lists, notices, confirmations, and the wording of common actions.
- Screen sizes for the visual check (default: desktop 1280×800 and mobile 390×844).
- The screen and state catalog (Section 3).
- Known deviations, each with its reason.

### 3. Screen and State Catalog

List every screen with the states that must be captured. A state is included when it changes what the user sees: loading only if it is visible long enough to matter, empty, field and form errors, page error, success notice, not found, confirmation dialogs, and long or unusual content (long titles, many rows). The catalog drives the capture and is kept up to date with each UI change.

### 4. Screenshot Capture

The Test Automator sets up the capture once per project. Requirements:

- Use the project's approved browser test tool (Playwright by default). Do not add dependencies for this.
- Keep it separate from the functional test suites. A separate configuration and command (for example `npm run visual:capture`) must not change functional test results, requirement traceability, or CI.
- Capture each catalog entry at each screen size, as full-page screenshots, with deterministic data. Prefer the real backend for normal states. Simulate only states that cannot be produced otherwise (for example a server error), and limit the simulation to the affected request.
- Use readable, stable file names: `<screen>--<state>--<viewport>.png`.
- Write the screenshots to a git-ignored directory. They are review evidence for one run, not committed baselines.
- Fail the capture when a screen cannot be reached or a state cannot be produced. Never save a screenshot of the wrong state.

### 5. Visual Review

The Frontend Developer opens every screenshot and checks it against Section 1 and the project UI guidelines:

1. Layout and alignment, overflow, cut-off or overlapping content, and horizontal scrolling on mobile.
2. Hierarchy: the primary action is clear, and destructive actions are distinct.
3. Spacing and type consistency between screens.
4. Readability and contrast. When in doubt, compute the ratio from the CSS color values.
5. States: present, understandable, and offering a way forward.
6. Consistency of patterns and wording across screens.
7. Visible focus, checked on at least one screenshot taken with keyboard focus on an interactive element.

Record each finding as:

`UI-<n> | severity (high/medium/low) | screen, state, viewport | screenshot file | what is wrong | requirement, decision, or guideline it violates | proposed fix`

- **High:** a task cannot be completed, content is unreadable or hidden, or an approved requirement is violated.
- **Medium:** a clear usability or consistency problem, or a violated project UI guideline.
- **Low:** cosmetic.

A suggestion that no requirement, decision, or guideline covers is labeled `suggestion` and is not fixed without the owner's decision.

### 6. Fix and Verify Loop

1. Fix the high and medium findings that are within the approved scope, and the low ones that are cheap and safe.
2. Add or update component tests for behavior changes, such as focus handling or states.
3. Run the frontend checks, then capture again.
4. Review the new screenshots for the fixed findings and for regressions on the other screens.
5. Repeat at most twice. Report findings that remain after the second round with their reason.

## Expected Output

- `docs/ui-guidelines.md` with the screen and state catalog (once per project, then updated).
- The visual check report: screens and states captured with their counts per viewport, findings with IDs and statuses (fixed, open, suggestion), the fixes with changed files, the frontend check results, and what could not be verified visually.
- Open findings handed to the QA Expert for the project's defect record.

## Constraints

- Judge appearance only from screenshots or a running application, never from code alone.
- Do not claim that a screen was checked if it was not captured.
- Do not commit screenshots or add pixel-comparison assertions unless the project approves them.
- Do not change approved requirements, the API contract, or backend behavior to solve a visual problem; report it to the Orchestrator.
- Do not add UI libraries, fonts, icon sets, or tools without the approval the project requires.
- Model-based visual review does not replace the owner's manual acceptance (for example a usability acceptance check) or a formal accessibility audit.
