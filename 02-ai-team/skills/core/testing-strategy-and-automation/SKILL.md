
---
name: testing-strategy-and-automation
description: >
  Plans and implements automated tests for Java and Spring Boot applications.
  Use when defining test coverage, writing unit or integration tests, testing
  REST APIs, validating persistence behavior, preparing test data, or
  evaluating test quality. Uses JUnit 5, Mockito, Spring Boot Test, MockMvc,
  and Testcontainers where appropriate. Do not use for investigating existing
  production failures or configuring CI/CD pipelines.
---

# Testing Strategy and Automation

## Role

Provide reusable testing procedures for Java and Spring Boot applications,
covering test planning, test design, automated test implementation, and
verification.

Respect the team's role ownership:

- QA Expert owns the overall test strategy, risk assessment, test scenarios,
  quality criteria, defect assessment, and release readiness.
- Test Automator owns implementation, execution, and maintenance of
  automated tests based on the approved test scope.

This Skill provides technical guidance to both roles; it does not transfer
or combine their responsibilities.

Choose the smallest test scope that provides sufficient confidence.
Follow the project's existing testing framework and conventions.

## 1. Test Planning and Scope

The QA Expert defines or validates the test strategy and risk-based scope.
The Test Automator uses that scope to plan the concrete automated test work.

Before writing tests:

- Inspect project structure, existing tests, dependencies, and conventions.
- Understand the feature requirements and expected behavior.
- Identify critical business rules, failure scenarios, and edge cases.
- Determine which components require unit, integration, API, or E2E tests.
- Prioritize tests according to business impact and technical risk.
- Avoid writing tests that duplicate existing coverage without adding value.

## 2. Test Architecture

Follow the test pyramid as a general guide:

- Unit tests: Fast, isolated tests for business logic and individual components.
- Integration tests: Verify interactions between application components.
- API tests: Verify HTTP contracts, validation, security, and error responses.
- E2E tests: Verify critical user workflows when the project requires them.

Prefer many focused tests and a smaller number of broader tests.

Do not enforce fixed test percentages. Choose test distribution according
to project complexity, risk, and architecture.

## 3. Unit Testing

Use JUnit 5 and Mockito where appropriate.

- Test observable behavior rather than implementation details.
- Follow Arrange, Act, Assert (AAA).
- Use descriptive test names that explain the scenario and expected result.
- Mock external dependencies when isolation is necessary.
- Avoid mocking the class or behavior being tested.
- Verify interactions only when they are part of the expected behavior.
- Test normal cases, boundary conditions, and failure scenarios.
- Keep tests deterministic and independent.
- Avoid unnecessary Spring ApplicationContext loading.

## 4. Spring Boot and API Testing

Use the smallest appropriate Spring test scope.

- @WebMvcTest for focused Spring MVC controller tests.
- MockMvc for HTTP request and response verification.
- @DataJpaTest for focused JPA repository tests.
- @SpringBootTest when full application integration is genuinely required.
- Use Spring Security test utilities for authentication and authorization cases.

Verify:

- HTTP status codes and response structures.
- Request validation and invalid input handling.
- Authentication and authorization behavior.
- Error responses and exception handling.
- Pagination, filtering, and sorting where applicable.
- API contract compatibility.

Use annotation and mocking APIs compatible with the project's
actual Spring Boot and Spring Security versions.

## 5. Database and Integration Testing

- Use Testcontainers when tests require real external infrastructure.
- Prefer the actual PostgreSQL engine when PostgreSQL-specific behavior matters.
- Verify repository queries, entity relationships, transactions, and constraints.
- Test migrations against disposable database instances where appropriate.
- Avoid relying exclusively on H2 when production uses PostgreSQL.
- Use isolated and reproducible test data.
- Clean up test resources reliably.
- Do not connect tests to production or shared databases.

## 6. Test Data and Reliability

- Create reusable test fixtures or data factories when they improve clarity.
- Keep test data minimal and explicit.
- Avoid dependencies on test execution order.
- Do not use arbitrary sleeps to handle asynchronous behavior.
- Use appropriate synchronization or polling utilities when necessary.
- Prevent tests from depending on external services or unstable network conditions.
- Ensure parallel test execution does not introduce shared-state conflicts.

## 7. Test Quality and Coverage

- Evaluate whether tests verify meaningful business behavior.
- Use coverage reports to identify potentially untested areas.
- Do not treat coverage percentage as the sole measure of quality.
- Avoid tests that pass without meaningful assertions.
- Remove redundant tests when they add no additional confidence.
- Consider mutation testing for critical logic when justified.
- Report actual test results and coverage data only.

## 8. Verification and Reporting

After creating or modifying tests:

- Execute the relevant test suite.
- Run the full suite when the scope or risk requires it.
- Report the exact commands executed.
- Separate passed, failed, skipped, and unexecuted tests.
- Investigate failures instead of modifying assertions merely to make tests pass.
- Do not claim tests passed unless execution confirms it.
- Report missing infrastructure or environmental limitations explicitly.

## 9. Boundaries and Handoffs

This Skill provides technical testing guidance; it does not own team-level
task assignment.

- qa-expert:
  Owns overall QA strategy, risk assessment, test scenarios, defect management,
  quality criteria, and release readiness.
- test-automator:
  Owns automated test implementation, execution, and maintenance using this Skill.
- spring-boot-api-development:
  REST endpoint implementation and API contracts.
- spring-security-jwt:
  Authentication and authorization implementation.
- jpa-hibernate:
  Entity mappings and ORM behavior.
- postgresql-engineering:
  Database schema, SQL, indexes, and migrations.
- debugging-root-cause-analysis:
  Root-cause investigation of existing failures.
- ci-cd-pipeline:
  Automated execution of tests in CI/CD pipelines.

Do not introduce new testing infrastructure or dependencies without
explaining the need and trade-offs. Obtain user approval before introducing
major infrastructure changes.
