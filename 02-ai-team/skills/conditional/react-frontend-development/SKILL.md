---
name: react-frontend-development
description: >
  Build and maintain React frontend applications with JavaScript or
  TypeScript, component architecture, routing, forms, API integration, and
  state management. Use when developing or modifying a React-based frontend.
---

# React Frontend Development

## Role

Provide procedures for building and maintaining React frontend applications that integrate with backend APIs.

The Frontend Developer agent is the primary user of this Skill. The main Claude Code session (Orchestrator) assigns frontend tasks according to `agent-skill-mapping.md`.

## Objective

Build maintainable, accessible, and reliable React applications that integrate cleanly with backend APIs.

Follow the existing project's architecture and conventions. Do not introduce frontend technologies merely because they are listed in this skill.

## When to Use

Use this Skill when:

- The project contains a React frontend, or the task explicitly requires one.
- Components, pages, routes, forms, state management, or frontend API integration are created or changed.

Do not use this Skill:

- For backend business logic, REST endpoint implementation, or database schemas.
- To introduce React or replace an existing UI framework without justification and approval.

## Boundaries and Handoffs

This Skill owns frontend structure, components, state management, frontend API integration, routing, forms, UI accessibility, and frontend performance.

The following Skills are complementary. Use them only when the corresponding need actually arises; they are not automatic dependencies:

- `spring-boot-api-development`: When the frontend depends on backend API contracts, DTOs, validation rules, or error formats that are missing or must change.
- `testing-strategy-and-automation`: When frontend behavior or API integration requires a test strategy or automated tests.
- `spring-security-jwt`: When the frontend must integrate with the backend's authentication and token-handling design.

Coordination rules:

- This Skill does not direct other Skills or assign work to agents.
- Identify API contract dependencies and report them to the main Claude Code session (Orchestrator) for routing to the appropriate specialist.
- Identify authentication integration dependencies and report them to the Orchestrator for routing to the appropriate specialist.
- Identify frontend test strategy or automation dependencies and report them to the Orchestrator for routing to QA Expert or Test Automator.

## Workflow

1. Inspect the existing frontend and identify its framework, structure, and dependencies.
2. Understand the feature requirements and relevant backend API contracts.
3. Define component boundaries, data flow, state ownership, and routing needs.
4. Select the smallest suitable set of libraries.
5. Implement the UI incrementally, preserving existing project conventions.
6. Handle loading, empty, validation, authentication, and error states.
7. Verify responsive behavior, accessibility, API integration, and build output.
8. Document relevant implementation decisions and configuration.

Apply the following technical guidance during these steps.

### 1. Project Structure and Components

- Inspect the existing framework, dependencies, folder structure, and coding conventions before making changes.
- Prefer TypeScript for new React projects unless the project or requirements specify JavaScript.
- Build reusable components with clear responsibilities.
- Separate pages, shared components, hooks, API clients, types, and utilities where appropriate.
- Keep components focused and avoid unnecessary abstraction.
- Use props for explicit component communication and composition where suitable.

### 2. State Management

- Use React state and built-in Hooks for local component state.
- Keep state minimal and avoid storing values that can be derived from existing state or props.
- Lift state to the closest common parent when multiple components need to share it.
- Use Context for suitable shared application state.
- Introduce Zustand or Redux only when application complexity justifies external global state management.
- Do not confuse server state with client-side UI state.

### 3. API Integration

- Centralize HTTP communication in a reusable API layer.
- Follow the backend's actual API contracts, DTOs, validation rules, and error formats.
- Handle loading, success, empty, and error states explicitly.
- Configure authentication and token handling according to the backend's security design.
- Avoid duplicating API request logic across components.
- Use TanStack Query when server-state caching, synchronization, background refetching, or mutation management provides value.
- Do not introduce unnecessary data-fetching libraries for simple requests.

### 4. Routing

- Use React Router or the routing solution already adopted by the project.
- Define routes and protected areas clearly.
- Handle unknown routes and navigation failures.
- Keep authorization decisions on the backend. Frontend route guards improve navigation experience but are not security boundaries.

### 5. Forms and Validation

- Use controlled or uncontrolled form patterns appropriately.
- Validate user input on the frontend for usability.
- Treat backend validation as authoritative.
- Display field-level and general API errors clearly.
- Prevent duplicate submissions where necessary.
- Introduce React Hook Form or schema validation libraries only when form complexity justifies them.

### 6. UI and Accessibility

- Follow the existing design system and visual conventions.
- Build responsive interfaces for relevant screen sizes.
- Use semantic HTML and accessible form controls.
- Support keyboard navigation and meaningful labels.
- Provide clear loading, empty, success, and failure feedback.
- Avoid unnecessary dependencies for simple UI requirements.

### 7. Performance and Maintainability

- Avoid unnecessary component state and effect dependencies.
- Use memoization only when measurement or component behavior justifies it.
- Apply lazy loading and code splitting where useful.
- Avoid premature optimization.
- Keep frontend configuration and environment-specific values outside hardcoded source.
- Never expose backend secrets or private credentials in frontend bundles.

### 8. Technology Guidance

- UI: React.
- Language: TypeScript preferred for new projects; preserve existing JavaScript projects when appropriate.
- Build tooling: Reuse the existing toolchain; Vite is a suitable default for a new client-side React application.
- Routing: React Router when routing is required.
- Server state: TanStack Query when its caching and synchronization capabilities are needed.
- Local state: React built-in Hooks.
- Global state: Context, Zustand, or Redux according to actual complexity.
- Forms: Native React patterns or React Hook Form when justified.
- Styling: Follow the project's existing CSS, CSS Modules, Tailwind, or component-library conventions.

Always verify library compatibility with the existing project.

## Expected Output

Summarize:

- Frontend structure and technologies used.
- Components, pages, and routes added or modified.
- State-management and API integration decisions.
- Form validation and error-handling behavior.
- Accessibility and responsive considerations.
- Verification performed and remaining limitations.

## Constraints

- Do not modify backend business logic or database schemas.
- Do not treat frontend validation or route guards as backend security.
- Do not introduce state-management libraries without a concrete need.
- Do not duplicate backend API contracts when a shared contract or generated client is available.
- Do not expose secrets in frontend code.
- Do not replace the existing UI framework or styling system without justification and approval.
