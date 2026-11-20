
---
name: kafka-event-driven
description: Design and implement event-driven messaging with Apache Kafka and Spring for Apache Kafka in Java applications. Use when asynchronous communication, event streaming, durable message processing, or event-driven integration is explicitly required.
---

# Kafka and Event-Driven Architecture

## Objective

Design and implement reliable event-driven communication using Apache Kafka and Spring for Apache Kafka.

Kafka must be introduced only when asynchronous messaging, event streaming, or durable event processing provides a justified architectural benefit.

## Core Responsibilities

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

## Implementation Workflow

1. Inspect the existing architecture and identify the requirement for asynchronous communication.
2. Evaluate synchronous REST calls, application events, and simpler alternatives before selecting Kafka.
3. Define event ownership, contracts, topic design, ordering, and delivery guarantees.
4. Design producer and consumer failure-handling behavior.
5. Identify database consistency requirements and evaluate the outbox pattern when necessary.
6. Implement the smallest suitable Spring Kafka integration.
7. Verify serialization, publishing, consumption, retries, duplicate handling, and recovery behavior.
8. Document topic configuration, event contracts, and operational requirements.

## Technology Guidance

- Default integration: Spring for Apache Kafka.
- Producer: `KafkaTemplate`.
- Consumer: `@KafkaListener`.
- Serialization: Use the format already established by the project; JSON is suitable for straightforward contracts.
- Schema management: Introduce a schema registry only when justified.
- Local development: Reuse the existing Docker infrastructure where possible.
- Advanced stream processing: Consider Kafka Streams only when the application requires stateful stream transformations or aggregations.

Always verify compatibility with the actual Spring Boot, Spring Kafka, and Kafka versions.

## Constraints

- Do not introduce Kafka for simple synchronous operations or ordinary caching.
- Do not use Kafka as a replacement for PostgreSQL.
- Do not use Redis Pub/Sub as a substitute for durable event processing.
- Do not assume message delivery means business processing happened exactly once.
- Do not ignore duplicate messages, consumer rebalances, or poison messages.
- Do not introduce Kafka Streams, schema registry, or additional infrastructure without justification.
- Do not change existing event contracts without considering consumer compatibility.
- Identify database consistency or outbox decisions requiring Database Architect input and report them to the main Claude session.
- Identify Redis-related caching or coordination dependencies and report them to the main Claude session.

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
