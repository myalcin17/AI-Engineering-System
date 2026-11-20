---
name: external-api-integration
description: >
  Integrate Java and Spring Boot applications with external REST APIs, payment
  providers, third-party services, and webhooks. Use when consuming external
  HTTP services or implementing secure webhook communication.
---

# External API Integration

## Role

Provide procedures for integrating Java and Spring Boot applications with external HTTP services, payment providers, and webhook senders.

## Objective

Implement reliable, secure, and maintainable integrations between Java/Spring Boot applications and external systems.

Treat external systems as unreliable dependencies. Design integrations around explicit contracts, bounded timeouts, controlled retries, and predictable failure handling.

## When to Use

Use this Skill when:

- The application consumes an external REST API or third-party HTTP service.
- The application integrates with a payment provider or another service with sensitive, non-idempotent operations.
- The application receives webhooks from an external system.

Do not use this Skill:

- For designing the application's own REST endpoints; that belongs to `spring-boot-api-development`.
- For first-party login and JWT issuance; that belongs to `spring-security-jwt`.
- To introduce an integration without a defined business requirement.

## Boundaries and Handoffs

This Skill owns HTTP client selection, provider adapters, external authentication and credentials, timeouts and resilience, external error handling, idempotency for external operations, and webhook verification.

The following Skills are complementary. Use them only when the corresponding need actually arises; they are not automatic dependencies:

- `spring-boot-api-development`: When the integration requires new or changed endpoints, such as a webhook receiver, or affects the application's own API contracts.
- `spring-security-jwt`: When webhook endpoints or integration flows must fit into the application's security filter chain or access-control rules.
- `testing-strategy-and-automation`: When success, error, timeout, rate-limit, duplicate, and malformed-response scenarios require automated tests.
- `kafka-event-driven`: When received events or provider callbacks require durable asynchronous processing.

Coordination rules:

- This Skill does not direct other Skills or assign work to agents.
- Identify when durable asynchronous processing requires Kafka/Event-Driven expertise and report that dependency to the main Claude Code session (Orchestrator).
- Identify API contract changes that affect Spring Boot API Development and report that dependency to the Orchestrator.

## Workflow

1. Inspect the provider's official API documentation and the project's existing integration patterns.
2. Identify authentication, request/response contracts, rate limits, and error semantics.
3. Select the simplest suitable HTTP client.
4. Define DTOs, provider adapter boundaries, and configuration.
5. Establish timeouts, retry conditions, idempotency, and failure behavior.
6. Implement the integration without coupling business logic to provider-specific details.
7. Verify success, error, timeout, rate-limit, duplicate, and malformed-response scenarios.
8. Document credentials, configuration, provider limitations, and operational behavior.

Apply the following technical guidance during these steps.

### 1. HTTP Client Selection

- Prefer Spring `RestClient` for standard synchronous HTTP communication.
- Use `WebClient` for non-blocking, reactive, or streaming requirements.
- Consider Spring HTTP Service Clients for interface-based declarative integrations.
- Use Spring Cloud OpenFeign when the project already uses or has a justified need for its ecosystem.
- Follow the project's Spring Boot and Spring Framework version compatibility.
- Do not introduce multiple HTTP client libraries without a concrete reason.

### 2. Integration Design

- Encapsulate each external provider behind a dedicated client or adapter.
- Keep provider-specific request and response models separate from internal domain entities.
- Define explicit request and response DTOs.
- Handle API versioning, content types, headers, and serialization deliberately.
- Document external endpoint contracts and required configuration.
- Avoid leaking provider-specific implementation details into business logic.

### 3. Authentication and Credentials

- Support the authentication mechanism required by the provider, such as API keys, OAuth 2.0, or signed requests.
- Store credentials in environment variables or an approved secret-management system.
- Never hardcode secrets or commit them to source control.
- Handle access-token expiration and refresh safely when applicable.
- Do not log authorization headers, tokens, API keys, or sensitive payloads.

### 4. Timeouts and Resilience

- Configure connection and response/read timeouts explicitly.
- Keep timeout values within the calling operation's overall time budget.
- Retry only transient and recoverable failures.
- Use bounded retries with backoff and jitter where appropriate.
- Respect provider rate limits and `Retry-After` responses.
- Do not automatically retry non-idempotent operations without an idempotency strategy.
- Consider circuit breakers when repeated dependency failures can affect application stability.
- Define fallback behavior according to business requirements; never silently report a failed operation as successful.

### 5. Error Handling

- Distinguish connection failures, timeouts, authentication failures, rate limits, provider errors, and invalid responses.
- Map external errors into meaningful internal exceptions or result types.
- Preserve useful diagnostic context without exposing provider internals to API consumers.
- Handle malformed, incomplete, and unexpected responses.
- Do not assume every provider returns a consistent error format.

### 6. Idempotency and Payment Operations

- Use provider-supported idempotency keys for payment creation and other sensitive operations when available.
- Persist operation identifiers and processing states when required by business consistency.
- Handle uncertain outcomes, such as a timeout after the provider may have completed the operation.
- Reconcile provider status before retrying an operation with an unknown outcome.
- Never equate an HTTP timeout with proof that the external operation failed.
- Follow the provider's documented payment and refund lifecycle.

### 7. Webhooks

- Verify webhook signatures using the provider's documented algorithm.
- Validate timestamps and replay protection where supported.
- Validate payload structure and required fields.
- Handle duplicate webhook deliveries idempotently.
- Return appropriate HTTP responses and avoid unnecessary long-running synchronous processing.
- Persist or queue events when reliable asynchronous processing is required.
- Do not trust webhook payloads merely because they originate from an external endpoint.

### 8. Security

- Use HTTPS and validate TLS certificates.
- Validate and allowlist destination hosts when URLs can be influenced by user input.
- Prevent SSRF through untrusted URLs, redirects, and internal network destinations.
- Apply least-privilege access to external credentials.
- Avoid exposing sensitive provider responses or stack traces to clients.
- Validate external response data before using it in business logic.

### 9. Technology Guidance

- Synchronous HTTP: Spring `RestClient`.
- Reactive/non-blocking HTTP: Spring `WebClient`.
- Declarative HTTP interfaces: Spring HTTP Service Clients.
- Declarative Spring Cloud integration: OpenFeign when justified.
- Resilience: Use existing project-compatible resilience libraries when required.
- Authentication: Follow the external provider's official specification.
- API documentation: Prefer the provider's official documentation over assumptions.

Always verify compatibility with the actual Spring Boot, Spring Framework, and Spring Cloud versions.

## Expected Output

Summarize:

- External provider and integration purpose.
- Selected HTTP client and architectural boundaries.
- Authentication and configuration requirements.
- Request/response contracts.
- Timeout, retry, and circuit-breaker policies.
- Idempotency and webhook handling where applicable.
- Security considerations.
- Verification performed and remaining limitations.

## Constraints

- Do not introduce external integrations without a defined business requirement.
- Do not hardcode URLs, credentials, or provider-specific configuration in business logic.
- Do not retry every failed request indiscriminately.
- Do not automatically retry non-idempotent payment or transaction operations without safeguards.
- Do not treat timeouts as proof that an external operation failed.
- Do not trust external API responses or webhook payloads without validation.
- Do not expose secrets or sensitive provider data in logs.
- Do not create an event-driven architecture solely for a simple HTTP integration.
