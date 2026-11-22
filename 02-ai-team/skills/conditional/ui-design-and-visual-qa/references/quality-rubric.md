# UI/UX Quality Rubric

The single, project-independent definition of professional UI quality in the AI Engineering System. It measures quality, not style: a project chooses its own visual language (`design-system-template.md`), and this rubric judges how well the result is executed.

Agents, workflows, and project documents reference this file. They do not copy its criteria.

## 1. How to Score

- The assessor is not the person who designed or implemented the screens (QA Expert by default).
- Score from rendered evidence only: the screenshots of the screen and state catalog, at every required viewport and theme. Every score and finding cites screenshot files.
- Score each dimension from 1 to 5 per **screen group** (for example authentication, list, detail, forms, profile, system states) and per viewport. Themes are scored separately when the project has more than one.
- Use the anchors below. A score of 4 means "professional, with minor imperfections". A score of 5 means "polished; nothing to improve at this level of scope". Do not give 5 by default.
- Compare against the quality level of the project's design brief and its references: the level of execution, not the look.
- A blocker (Section 3) is recorded as a finding of severity **blocker** regardless of the scores.

## 2. Dimensions and Anchors

| # | Dimension | 1: prototype level | 3: acceptable, visibly unrefined | 5: professional and polished |
|---|---|---|---|---|
| D1 | Visual hierarchy and layout | Elements stacked in document order; no clear focal point; everything looks equally important; layout looks like default HTML. | A clear page title and primary action, but weak grouping; long undifferentiated areas; inconsistent page widths. | Each screen has one obvious focal point and a clear reading order. Content is grouped into well-defined regions (app shell, page header, cards or sections). Layout and widths follow the design system on every screen. |
| D2 | Typography and readability | Browser default sizes; little difference between levels; long lines or cramped text. | A type scale exists but is applied unevenly; weights or sizes drift between screens. | A deliberate type scale with distinct roles (display, page title, section title, body, label, caption). Consistent weights, comfortable line height, and line length. Numbers and dates are aligned and legible. |
| D3 | Color system and contrast | Ad-hoc colors or near-monochrome default look; low contrast; color carries meaning alone. | A palette exists but semantic use is inconsistent; surfaces lack depth or have too much of it. | Named color roles (surfaces, text levels, borders, accent, success, warning, danger, info) used consistently, with subtle surface layering. All text at least 4.5:1 (large text 3:1), UI boundaries and focus at least 3:1, in every theme. |
| D4 | Component consistency | The same control looks different on different screens; native, unstyled controls next to styled ones. | Most components are shared, but variants, sizes, or states differ without reason. | Every control comes from one component set with defined variants (primary, secondary, ghost, danger), sizes, and states (hover, focus, active, disabled, loading). Badges, cards, tables, alerts, and inputs are identical wherever they appear. |
| D5 | Spacing and alignment | Arbitrary gaps; elements touch or float; edges do not line up. | A spacing scale exists, but rhythm breaks in places; some misaligned edges. | All spacing follows the scale. A consistent vertical rhythm and shared alignment lines across header, filters, content, and actions. Whitespace separates groups intentionally. |
| D6 | Forms and tables | Labels, fields, and errors look like raw HTML; tables are bare grids; dense or misaligned columns. | Usable and styled, but with weak field grouping, unclear required or optional markers, or tables that lack a clear row structure. | Forms have grouped fields, clear labels and help text, a visible primary action, and inline errors with a summary. Tables have a clear header, readable row height, aligned columns, status shown as badges, and row actions that are easy to find. On mobile, tables become readable cards or rows. |
| D7 | Responsive behavior | Desktop layout squeezed into mobile; horizontal scrolling; tiny touch targets; content cut off. | Works on mobile, but looks like an afterthought: excessive length, cramped controls, or navigation that does not adapt. | Each viewport has its own deliberate composition: navigation adapts, filters collapse sensibly, tables become cards or rows, touch targets are at least 44px for main actions, and there is no horizontal page scrolling. |
| D8 | Empty, loading, error, and success states | States missing or shown as bare text. | States present but plain or inconsistent between screens. | Every state is designed: an empty state with an explanation and a next action, loading that keeps the layout stable, errors with a way forward, success feedback in a consistent pattern. All of them use the same components and tone. |
| D9 | Overall product quality | Looks like a prototype or a developer tool. | Looks like an internal tool: functional but generic. | Looks like a credible commercial product in its category. Coherent visual language, details resolved (icons, alignment, empty corners), nothing looks unfinished. |

## 3. Blockers

Any of these is a **blocker** finding, whatever the scores:

- Text or a control is unreadable, hidden, cut off, or overlapping in any captured state.
- Horizontal page scrolling at a required viewport.
- Text contrast below 4.5:1 (3:1 for large text), or focus not visible, in any theme.
- A required state (from the catalog) is missing or shows raw technical output.
- A primary task cannot be completed on a required viewport.
- Native, unstyled controls or default browser styling on a primary screen when the design system defines that component.

## 4. Acceptance Thresholds

UI work is complete only when, for every screen group, viewport, and theme in scope:

1. No open blocker.
2. Every dimension scores at least **4**.
3. The mean over all dimensions is at least **4.2**.
4. No open finding of severity high.

A project may raise these thresholds in its design brief. Lowering them is an owner decision that the project records with its reason.

## 5. Finding Severity

| Severity | Meaning |
|---|---|
| blocker | Section 3. |
| high | Lowers a dimension to 3 or below, or breaks the design system on a primary screen. |
| medium | A visible inconsistency or refinement gap that keeps a dimension from reaching 5. |
| low | Cosmetic. |
| suggestion | Outside the approved scope or the design brief; the owner decides. |

## 6. Assessment Report Format

1. Evidence: the capture run (date, command, number of screenshots per viewport and theme).
2. Score table: screen group × dimension, per viewport and theme, with the mean.
3. Findings: `ID | severity | dimension | screen, state, viewport, theme | screenshot file | observation | expected (design system reference) | proposed fix`.
4. Verdict: pass or fail against Section 4, with the failing cells named.
