# Project Design System Template

Structure of the project document `docs/ui-guidelines.md`. The Frontend Developer writes it before UI implementation starts, and it is the authoritative source for the project's visual language. Code implements it; it is not written after the fact to describe existing code.

Fill every section with concrete values. "Consistent spacing" is not a value; `--space-4: 16px` is. Keep the document project-specific: the quality bar comes from `quality-rubric.md` and is referenced, not copied.

## 1. Design Brief

Taken from the requirements (UI quality target) and the owner's references:

- Product category and users; the main tasks the UI must make easy.
- Quality target: the level the product must reach (default: rubric thresholds in `quality-rubric.md` Section 4).
- Tone and personality, in three to five adjectives (for example calm, precise, trustworthy).
- Density: compact, comfortable, or spacious, and why.
- Themes in scope (light, dark, follows the system setting) and viewports in scope.
- References: for each one, what to learn from it and what not to copy (features the product does not have, brand elements).
- Constraints: approved styling technology, dependencies allowed (fonts, icons), accessibility level, language.

## 2. Design Direction

- Visual language: shape (radius), depth (borders, shadows, surface layers), accent use, iconography style, imagery.
- Layout model: app shell (header, side navigation, content area), content width, page header pattern, how screens are divided into regions (cards, sections, side panels).
- Mobile model: how navigation, filters, tables, and side panels change below each breakpoint.
- Key decisions with the reason for each, and the alternatives rejected.

## 3. Tokens

Defined once in code (for example CSS custom properties) with these names or equivalent roles:

- **Color:** neutral scale; surfaces (page, raised, sunken, overlay); text (primary, secondary, muted, on-accent); border (default, strong); accent with hover and active states; semantic colors (success, warning, danger, info), each with background, border, and text variants; focus ring. One set per theme, with the contrast of each text/background pair checked.
- **Typography:** font stack; size, line height, and weight for each role (display, h1, h2, h3, body, body-small, label, caption, mono or tabular numbers).
- **Spacing:** one scale (for example 4px based).
- **Radius:** a scale for controls, cards, and pills.
- **Elevation:** shadow levels and where each is used.
- **Layout:** breakpoints, container widths, side-navigation width, header height.
- **Motion:** durations and easing for state changes; respect reduced-motion settings.

## 4. Components

For each component: purpose, anatomy, variants, sizes, states (default, hover, focus, active, disabled, loading, error), and usage rules:

App shell, navigation (desktop and mobile), page header, button (primary, secondary, ghost, danger, icon), link, text input, textarea, select, checkbox, radio or segmented control, date input, field (label, help text, error), form layout, card, stat or summary card, table (header, row, cell types, row actions, mobile form), badge or status pill, alert or inline notice, toast if used, empty state, loading state (skeleton or indicator), pagination, dialog or confirmation, icon set.

## 5. Patterns

Page composition per screen type (list, detail, form, settings, authentication), filter and search, create, edit, and delete flows, confirmations, notices and feedback, error recovery, focus management, wording rules.

## 6. Screen Designs

Information architecture first: the screen map, navigation entries and their order, and where each role's main tasks live. Then each key user flow as numbered steps across screens, with the FR IDs it covers and its error and empty paths.

For each key screen: regions, hierarchy (what the user sees first, second, third), primary and secondary actions, and the desktop and mobile composition. Text descriptions or simple diagrams are enough; the point is to decide before building.

## 7. Screen and State Catalog

Every screen with the states to capture, per viewport and theme. It drives the screenshot capture and the assessment.

## 8. Deviations

Known deviations from this document or from the rubric, each with its reason and owner decision.
