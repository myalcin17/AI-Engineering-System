---
name: kafka-event-driven
description: >
  Design and implement event-driven messaging with Apache Kafka and Spring for
  Apache Kafka in Java applications. Use when asynchronous communication,
  event streaming, durable message processing, or event-driven integration is
  explicitly required.
---

# Kafka and Event-Driven Architecture

## Role

Provide procedures for designing and implementing Kafka-based event-driven communication in Java and Spring Boot applications when asynchronous messaging is a justified requirement.

## Objective

Design and implement reliable event-driven communication using Apache Kafka and Spring for Apache Kafka.

Kafka must be introduced only when asynchronous messaging, event streaming, or durable event processing provides a justified architectural benefit.

## When to Use

Use this Skill when:

- The project already uses Kafka, or the task explicitly requires it.
- Asynchronous communication, event streaming, or durable message processing is required.
- Events must be published or consumed reliably across application or service boundaries.

Do not use this Skill:

- For simple synchronous operations that a REST call or in-process application event can handle.
- For caching or distributed locks; those belong to `redis-integration`.
- As a replacement for PostgreSQL.

## Boundaries and Handoffs

This Skill owns event architecture, topic and partition design, producer and consumer implementation, delivery guarantees, event contracts, and Kafka-specific security and operations.

The following Skills are complementary. Use them only when the corresponding need actually arises; they are not automatic dependencies:

- `spring-boot-api-development`: When events are triggered by or affect REST endpoints, or when synchronous APIs must coexist with asynchronous processing.
- `observability-monitoring`: When consumer lag, throughput, retries, failures, or trace propagation across messaging boundaries must be monitored.
- `testing-strategy-and-automation`: When serialization, publishing, consumption, retries, duplicate handling, or recovery behavior requires automated tests.
- `postgresql-engineering`: When database updates are combined with event publishing and an outbox table or consistency design is needed.
- `redis-integration`: When the requirement turns out to be caching or coordination rather than durable messaging.

Coordination rules:

- This Skill does not direct other Skills or assign work to agents.
- Identify database consistency or outbox decisions requiring Database Architect input and report them to the main Claude Code session (Orchestrator).
- Identify Redis-related caching or coordination dependencies and report them to the Orchestrator.

## Workflow

1. Inspect the existing architecture and identify the requirement for asynchronous communication.
2. Evaluate synchronous REST calls, application events, and simpler alternatives before selecting Kafka.
3. Define event ownership, contracts, topic design, ordering, and delivery guarantees.
4. Design producer and consumer failure-handling behavior.
5. Identify database consistency requirements and evaluate the outbox pattern when necessary.
6. Implement the smallest suitable Spring Kafka integration.
7. Verify serialization, publishing, consumption, retries, duplicate handling, and recovery behavior.
8. Document topic configuration, event contracts, and operational requirements.

Apply the following technical guidance during these steps.

### 1. Event Architecture

- Identify event producers, consumers, topics, and ownership boundaries.
- Define event names, payload schemas, keys, and versioning strategy.
- Distinguish domain events from integration events and commands.
- Keep events focused on facts that have already occurred.
- Avoid exposing internal domain entities directly as event payloads.
- Define event ownership and compatibility expectations.

### 2. Producer Implementation

- Use Spring Kafka and `KafkaTemplate` where appropriate.
- Define message keys to support partitioning and ordering requirements.
- Handle asynchronous send results and publishing failures.
- Evaluate producer acknowledgements, retries, and idempotence.
- Avoid application-level retries that can create uncontrolled duplicates.
- Use schema validation and serialization compatible with the project's event contracts.

### 3. Consumer Implementation

- Use `@KafkaListener` or an appropriate listener container.
- Define consumer groups according to processing responsibilities.
- Configure offset management and acknowledgement behavior deliberately.
- Handle duplicate delivery through idempotent processing.
- Define retry, backoff, and dead-letter topic policies.
- Ensure poison messages do not block processing indefinitely.
- Keep consumer processing bounded and avoid unnecessary long-running operations.

### 4. Delivery Guarantees and Reliability

- Select at-most-once, at-least-once, or transactional processing according to business requirements.
- Assume duplicate delivery is possible unless the complete processing design prevents it.
- Do not claim end-to-end exactly-once processing merely because Kafka transactions are enabled.
- Use idempotency keys or business-level deduplication where required.
- Evaluate transactional publishing and offset handling when processing Kafka records into other Kafka topics.
- For database updates combined with event publishing, evaluate the transactional outbox pattern.
- Define behavior for broker outages, consumer restarts, rebalances, and processing failures.

### 5. Topics and Partitions

- Define topic names, partition counts, replication, and retention according to workload requirements.
- Select message keys based on ordering and distribution needs.
- Understand that ordering is guaranteed within a partition, not across an entire topic.
- Avoid excessive partition counts without a scaling requirement.
- Define retention and cleanup policies according to data requirements.
- Treat partition-count changes as an architectural decision when key distribution or ordering matters.

### 6. Event Contracts

- Keep event schemas explicit and documented.
- Prefer backward-compatible schema evolution.
- Define how consumers handle unknown or optional fields.
- Avoid silently changing the meaning of existing event fields.
- Consider a schema registry only when multiple producers and consumers require managed schema compatibility.

### 7. Security and Operations

- Apply authentication, authorization, and encryption according to the deployment environment.
- Restrict topic and consumer-group permissions.
- Keep credentials outside source control.
- Monitor consumer lag, throughput, failures, retries, and broker health.
- Use existing observability infrastructure where possible.

### 8. Technology Guidance

- Default integration: Spring for Apache Kafka.
- Producer: `KafkaTemplate`.
- Consumer: `@KafkaListener`.
- Serialization: Use the format already established by the project; JSON is suitable for straightforward contracts.
- Schema management: Introduce a schema registry only when justified.
- Local development: Reuse the existing Docker infrastructure where possible.
- Advanced stream processing: Consider Kafka Streams only when the application requires stateful stream transformations or aggregations.

Always verify compatibility with the actual Spring Boot, Spring Kafka, and Kafka versions.

## Expected Output

Summarize:

- Why Kafka is needed.
- Event producers, consumers, and topic design.
- Event contracts and serialization.
- Delivery guarantees and duplicate-handling strategy.
- Retry and dead-letter handling.
- Database consistency and outbox decisions.
- Security and operational requirements.
- Verification performed and remaining limitations.

## Constraints

- Do not introduce Kafka for simple synchronous operations or ordinary caching.
- Do not use Kafka as a replacement for PostgreSQL.
- Do not use Redis Pub/Sub as a substitute for durable event processing.
- Do not assume message delivery means business processing happened exactly once.
- Do not ignore duplicate messages, consumer rebalances, or poison messages.
- Do not introduce Kafka Streams, schema registry, or additional infrastructure without justification.
- Do not change existing event contracts without considering consumer compatibility.
