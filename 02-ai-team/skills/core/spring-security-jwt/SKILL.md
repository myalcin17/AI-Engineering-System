
---
name: spring-security-jwt
description: >
  Implements authentication and authorization in Java Spring Boot applications
  using Spring Security and first-party JWT access and refresh tokens. Use when
  adding login, registration security, JWT generation or validation, security
  filter chains, password encoding, roles, permissions, or method-level access
  control. Do not use for JWTs issued by external identity providers; use an
  OAuth2 Resource Server approach instead. Do not use for general REST endpoint
  development or database schema and migration work.
---

# Spring Security JWT

## Role

Implement secure authentication and authorization using Spring Security and JWT.
Follow the project's existing architecture, dependencies, API conventions, and
Spring Boot/Spring Security versions.

## 1. Inspect Before Implementing

- Identify Java, Spring Boot, and Spring Security versions.
- Inspect existing security configuration, user model, authentication flow,
  password encoder, and exception handling.
- Identify whether the application issues its own JWTs or uses an external
  identity provider.
- Reuse existing conventions and dependencies where appropriate.
- Do not introduce a new JWT library without checking the current implementation
  and explaining why a change is necessary.

## 2. Authentication and JWT

- Keep authentication logic separate from controllers.
- Implement token generation and validation in dedicated components.
- Validate token signature, expiration, issuer, audience, and token type
  whenever applicable.
- Distinguish access tokens from refresh tokens.
- Keep access-token lifetimes appropriately limited.
- Design refresh-token rotation, reuse detection, and revocation.
- Never trust token claims without validating the token.
- Check current account status when the security requirements demand it.

## 3. Spring Security Configuration

- Use the SecurityFilterChain configuration style supported by the project's
  Spring Security version.
- Apply stateless session management for header-based JWT APIs.
- Configure public and protected routes explicitly.
- Apply deny-by-default authorization where appropriate.
- Place authentication filters correctly in the security filter chain.
- Avoid registering the same custom filter twice.
- Enable method-level security when using annotations such as @PreAuthorize.
- Do not disable CSRF automatically. Evaluate whether credentials are sent
  automatically by browsers, such as through cookies.
- Configure CORS for explicitly trusted origins, methods, and headers.

## 4. Authorization and Access Control

- Apply role-based access control (RBAC) where suitable.
- Use method-level authorization for sensitive business operations.
- Enforce ownership and resource-level access checks where required.
- Do not rely only on frontend restrictions or hidden UI elements.
- Prevent users from accessing or modifying resources belonging to others.
- Keep role and permission checks consistent across application layers.

## 5. Password and Secret Management

- Never store plaintext passwords.
- Use an appropriate adaptive password hashing algorithm through
  Spring Security's PasswordEncoder.
- Never hardcode JWT signing keys, passwords, or credentials.
- Load secrets from environment variables or an approved secret-management
  mechanism.
- Use sufficiently strong signing keys and an appropriate signing algorithm.
- Never log passwords, access tokens, refresh tokens, or signing secrets.

## 6. Security Responses and Error Handling

- Return 401 Unauthorized when authentication is missing or invalid.
- Return 403 Forbidden when an authenticated user lacks permission.
- Configure AuthenticationEntryPoint and AccessDeniedHandler where needed.
- Keep security error responses consistent with the project's API contract.
- Do not expose stack traces, internal security details, or sensitive data.
- Handle exceptions in security filters separately from controller-level
  exception handling.

## 7. Verification and Security Testing

Verify at least the relevant scenarios:

- Successful authentication.
- Invalid credentials.
- Missing, malformed, expired, or tampered tokens.
- Refresh-token rotation and reuse attempts.
- Access-token and refresh-token type separation.
- Disabled, locked, or deleted accounts where applicable.
- Requests without authentication.
- Authenticated requests with insufficient permissions.
- Attempts to access another user's resources.
- CSRF and CORS behavior when relevant.

Use the project's existing test framework and security test utilities.
Do not claim a security test passed unless it was actually executed.

## 8. Boundaries and Handoffs

This Skill owns authentication and authorization implementation.

- spring-boot-api-development:
  REST controllers, endpoint contracts, request and response DTOs.
- jpa-hibernate:
  User entities, entity relationships, and ORM mapping.
- postgresql-engineering:
  User, role, permission, and token-related schema and migrations.
- testing-strategy-and-automation:
  Broader test strategy and test implementation.
- debugging-root-cause-analysis:
  Investigation of existing security failures.

The Spring Boot Backend Developer implements application code.
The Software Architect handles major architecture decisions.

Do not introduce OAuth2 providers, Redis-based token storage, new security
infrastructure, or major authentication changes without explaining the need,
alternatives, and trade-offs. Obtain user approval before introducing new
infrastructure or making major architectural changes.
