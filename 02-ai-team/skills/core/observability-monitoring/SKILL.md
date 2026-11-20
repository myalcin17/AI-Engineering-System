
---
name: observability-monitoring
description: Design and implement application observability for Java and Spring Boot systems using structured logging, metrics, health checks, and distributed tracing. Use when adding or improving runtime monitoring, telemetry, health endpoints, or operational visibility.
---

# Observability and Monitoring

## Objective

Design and implement practical observability for Java and Spring Boot applications so that runtime behavior, application health, performance, and failures can be understood through logs, metrics, and traces.

## Core Responsibilities

### 1. Logging
- Use the logging framework already established by the project.
- Apply appropriate log levels: ERROR, WARN, INFO, and DEBUG.
- Prefer structured and searchable logs when the environment supports them.
- Include useful context such as operation names and correlation identifiers.
- Avoid logging passwords, tokens, secrets, sensitive personal data, or unnecessary request payloads.
- Do not log the same exception repeatedly across multiple layers without a clear reason.

### 2. Metrics
- Prefer Spring Boot Actuator and Micrometer for Spring Boot applications.
- Monitor relevant application, HTTP, JVM, and dependency metrics.
- Add custom metrics only when they answer a concrete operational question.
- Use bounded metric tags. Never use unbounded values such as user IDs, request IDs, or raw URLs as metric labels.
- Avoid duplicate instrumentation when equivalent metrics already exist.

### 3. Health Checks
- Use Actuator health indicators where appropriate.
- Distinguish application liveness from readiness when deployment requirements need both.
- Include dependency health checks only when they provide meaningful operational information.
- Restrict access to management endpoints. Expose only the endpoints required by the deployment environment.
- Never expose sensitive environment, configuration, or diagnostic information publicly.

### 4. Distributed Tracing
- Use Micrometer Tracing when supported by the project's Spring Boot version.
- Preserve trace context across relevant HTTP and messaging boundaries.
- Correlate logs with trace and span identifiers where possible.
- Consider OpenTelemetry or a tracing backend only when the project requires distributed trace collection.
- Choose sampling rates based on traffic, diagnostic needs, and infrastructure cost.

### 5. Alerting and Dashboards
- Define actionable indicators based on application risks and operational requirements.
- Prefer meaningful signals such as error rate, latency, throughput, and resource saturation.
- Create dashboards and alerts only when the project has an appropriate monitoring platform.
- Avoid noisy alerts that do not lead to an actionable response.

## Implementation Workflow

1. Inspect the existing Spring Boot version, dependencies, logging configuration, deployment environment, and monitoring tools.
2. Identify observability gaps and the operational questions that need to be answered.
3. Reuse existing instrumentation and infrastructure before introducing new dependencies.
4. Propose the smallest suitable implementation.
5. Implement logging, metrics, health checks, or tracing within the requested scope.
6. Verify endpoint access, emitted metrics, log output, and trace propagation where applicable.
7. Document required configuration, exposed endpoints, and operational limitations.

## Technology Guidance

- Default: Spring Boot Actuator and Micrometer.
- Logging: Follow the project's existing SLF4J and logging implementation.
- Metrics backend: Use the platform already adopted by the project.
- Tracing: Prefer Micrometer Tracing; use OpenTelemetry when justified.
- Dashboards and alerting: Integrate with existing infrastructure rather than introducing a new platform by default.

Always verify compatibility with the actual Spring Boot and library versions in the project.

## Constraints

- Do not introduce monitoring vendors, infrastructure, or additional services without technical justification.
- Do not expose management endpoints or sensitive diagnostic data publicly.
- Do not create high-cardinality metrics.
- Do not duplicate existing instrumentation.
- Do not modify deployment pipelines or Docker infrastructure unless explicitly required. Identify related CI/CD or Docker work and report the dependency to the main Claude session.
- Do not turn observability work into a general debugging investigation. Use the debugging skill for root-cause analysis.
- Do not add tests unrelated to the observability changes.

## Expected Output

Summarize:
- Observability gaps identified.
- Components and configuration added or modified.
- Metrics, logs, health checks, and traces made available.
- Security and exposure considerations.
- Verification performed and any remaining limitations.
