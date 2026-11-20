---
name: spring-boot-api-development
description: >
  Develops and modifies REST APIs in Java Spring Boot applications.
  Use when creating or changing REST controllers, endpoints, request and
  response DTOs, HTTP status mappings, validation, pagination, filtering,
  sorting, or API response contracts. Do not use for authentication and
  authorization design, JPA entity modeling, database migrations, or
  general test strategy unless the API change directly requires coordination.
---

# Spring Boot API Development

## Role

Provide consistent, maintainable REST API implementation guidance for Java Spring Boot projects.

Follow the existing project architecture and API conventions. Do not impose a new structure when the project already has an established pattern.

## Objective

Deliver REST endpoints with explicit contracts, correct HTTP semantics, consistent validation and error handling, and verified behavior.

## When to Use

Use this Skill when:

- Creating or changing REST controllers and endpoints.
- Defining or changing request and response DTOs and API response contracts.
- Applying HTTP status mappings, request validation, pagination, filtering, or sorting.

Do not use this Skill:

- For authentication and authorization design; that belongs to `spring-security-jwt`.
- For JPA entity modeling; that belongs to `jpa-hibernate`.
- For database migrations; that belongs to `postgresql-engineering`.
- For general test strategy; that belongs to `testing-strategy-and-automation`.

Coordinate with those Skills only when the API change directly requires it.

## Boundaries and Handoffs

This Skill owns REST API implementation conventions.

The Spring Boot Backend Developer owns implementation. Software Architect handles significant architecture decisions.

The following Skills are complementary. Use them only when their specific responsibilities are involved; they are not automatic dependencies:

- `spring-security-jwt`: Authentication and authorization changes.
- `jpa-hibernate`: Entity relationships, ORM behavior, and persistence mapping.
- `postgresql-engineering`: SQL, schema, indexes, and migrations.
- `testing-strategy-and-automation`: Test design and implementation procedures.
- `debugging-root-cause-analysis`: Diagnosing existing failures.

Coordination rules:

- This Skill does not direct other Skills or assign work to agents.
- Report required specialist work and dependencies to the main Claude Code session (Orchestrator).

## Workflow

### 1. Inspect Before Implementing

Before changing code:

- Read the project instructions and relevant documentation.
- Identify the Spring Boot and Java versions.
- Inspect existing controllers, services, DTOs, exception handlers, and API conventions.
- Check related tests and existing endpoint behavior.
- Identify affected modules and dependencies.

Do not assume a greenfield project.

### 2. API Design

Design endpoints according to REST principles:

- Use appropriate HTTP methods and resource-oriented URLs.
- Use consistent naming and URL conventions.
- Apply API versioning only when required by project conventions.
- Use correct HTTP status codes.
- Avoid exposing internal entity structures directly.
- Keep request and response contracts explicit.
- Maintain backward compatibility when modifying existing APIs.

Prefer consistency with the existing API rather than introducing a new response format.

### 3. Layered Implementation

Respect the project's architecture.

When using a layered architecture:

- Controller: Handles HTTP requests and responses.
- Service: Owns application logic and coordinates operations.
- Repository: Handles data access through the persistence layer.
- DTO: Defines API request and response contracts.
- Mapper: Converts between DTOs and domain or persistence objects when appropriate.

Use constructor injection.

Keep business logic out of controllers. Do not access repositories directly from controllers when the project uses a service layer.

Do not create unnecessary abstractions or additional layers.

### 4. Request Validation and Error Handling

- Use Bean Validation annotations where appropriate.
- Validate incoming requests at the API boundary.
- Use consistent exception handling.
- Follow the project's existing error response structure.
- Return meaningful and safe error messages.
- Do not expose stack traces, internal implementation details, or sensitive data.

Do not create a separate exception-handling system if the project already has one.

### 5. HTTP and Response Conventions

Apply HTTP semantics correctly:

- POST: Create resources, normally returning 201 Created.
- GET: Retrieve resources, normally returning 200 OK.
- PUT/PATCH: Update resources according to their semantics.
- DELETE: Delete resources, commonly returning 204 No Content when no response body is needed.

Use ResponseEntity when explicit control over status codes or headers is necessary.

Avoid unnecessary ResponseEntity wrappers when the project's conventions do not require them.

Use consistent response envelopes only when established or justified by the project.

### 6. Pagination and Filtering

For collection endpoints:

- Use pagination when result sets may grow.
- Support sorting and filtering when required.
- Define sensible page size limits.
- Validate sorting fields rather than accepting arbitrary property names.
- Avoid returning unbounded collections for potentially large datasets.

Follow existing pagination response conventions.

### 7. API Documentation

- Keep OpenAPI/Swagger documentation consistent with actual endpoint behavior.
- Document request parameters, response schemas, status codes, and validation constraints.
- Update API documentation when contracts change.
- Do not document behavior that has not been implemented or verified.

### 8. Verification

Before reporting completion:

- Compile the affected code.
- Run relevant tests when available.
- Verify endpoint behavior and status codes.
- Check validation and error scenarios.
- Confirm response structures match the API contract.
- Report commands executed and actual results.

## Expected Output

Summarize:

- Endpoints added or changed, with HTTP methods, paths, and status codes.
- Request and response contract changes, including backward-compatibility impact.
- Validation and error-handling behavior.
- Pagination, filtering, and sorting behavior where applicable.
- API documentation updates.
- Verification commands executed, actual results, and remaining limitations.

## Constraints

- Never claim that tests or builds passed without executing them.
- Do not independently introduce Redis, Kafka, microservices, or new infrastructure.
- Obtain user approval before major architectural changes or new infrastructure dependencies.
