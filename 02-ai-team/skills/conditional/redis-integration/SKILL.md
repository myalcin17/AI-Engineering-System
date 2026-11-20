---
name: redis-integration
description: >
  Integrate Redis into Java and Spring Boot applications for caching,
  key-value operations, distributed coordination, or distributed locks. Use
  only when Redis is explicitly required by the project or a justified
  technical need.
---

# Redis Integration

## Role

Provide procedures for integrating Redis into Java and Spring Boot applications when the project has a concrete need for caching, key-value storage, or distributed coordination.

## Objective

Integrate Redis into Java and Spring Boot applications safely and efficiently for caching, key-value storage, and distributed coordination.

Do not introduce Redis merely because it is available. First establish the requirement and evaluate simpler alternatives.

## When to Use

Use this Skill when:

- The project already uses Redis, or the task explicitly requires it.
- A caching need cannot be met adequately by local in-memory caching.
- Coordination across multiple application instances requires shared state or distributed locks.

Do not use this Skill:

- To introduce Redis speculatively or as a default caching layer.
- As a replacement for PostgreSQL as the system of record.
- For durable event processing; that belongs to `kafka-event-driven`.

## Boundaries and Handoffs

This Skill owns Redis connection setup, cache design, Redis data structures, distributed locks, and Redis-specific reliability and security.

The following Skills are complementary. Use them only when the corresponding need actually arises; they are not automatic dependencies:

- `spring-boot-api-development`: When caching or locking changes API behavior, response contracts, or service-layer coordination.
- `jpa-hibernate`: When cached data originates from JPA entities, or cache invalidation must align with persistence and transaction behavior.
- `testing-strategy-and-automation`: When serialization, expiration, invalidation, concurrency, or failure behavior requires automated tests.
- `postgresql-engineering`: When a Redis use case affects database schema, constraints, or consistency guarantees.
- `kafka-event-driven`: When the requirement is durable messaging rather than caching or coordination.

Coordination rules:

- This Skill does not direct other Skills or assign work to agents.
- Identify database schema or persistence decisions requiring Database Architect input and report them to the main Claude Code session (Orchestrator).
- Identify messaging architecture dependencies and report them to the Orchestrator.

## Workflow

1. Inspect the existing application architecture, Spring Boot version, deployment environment, and dependencies.
2. Identify the exact Redis use case and evaluate alternatives.
3. Define data ownership, consistency requirements, expiration, and failure behavior.
4. Propose the minimum suitable Redis architecture.
5. Implement configuration and integration using existing project conventions.
6. Verify serialization, expiration, invalidation, concurrency, and failure behavior as applicable.
7. Document operational requirements and configuration.

Apply the following technical guidance during these steps.

### 1. Redis Connection and Configuration

- Use Spring Data Redis and the project-compatible Spring Boot starter.
- Prefer the default Lettuce client unless there is a justified reason to use another client.
- Follow the project's configuration and environment-variable conventions.
- Keep credentials and connection secrets outside source control.
- Configure connection timeouts and pooling only when required by workload characteristics.

### 2. Caching

- Prefer Spring Cache Abstraction for standard application caching.
- Use `@Cacheable`, `@CachePut`, and `@CacheEvict` where appropriate.
- Define cache names, key strategies, TTL, serialization, and invalidation behavior explicitly.
- Prevent stale data and cache inconsistency.
- Consider cache-aside patterns when application-level control is needed.
- Avoid caching data without a clear expiration or invalidation strategy.
- Evaluate whether local in-memory caching is sufficient before introducing Redis.

### 3. Redis Data Structures

- Use `StringRedisTemplate` or `RedisTemplate` according to the data model.
- Select appropriate Redis structures such as strings, hashes, sets, sorted sets, and streams.
- Define key naming conventions and expiration policies.
- Avoid storing relational application data in Redis when PostgreSQL remains the system of record.

### 4. Distributed Locks

- Use distributed locks only when coordination across multiple application instances is required.
- Define lock ownership, expiration, acquisition timeout, retry policy, and release behavior.
- Ensure a client releases only the lock it owns.
- Use token-based ownership checks and safe atomic release operations.
- Consider lock expiration, process pauses, network failures, and stale lock holders.
- Evaluate fencing tokens when stale owners could corrupt shared resources.
- Never treat a Redis lock as a replacement for database transactions, unique constraints, or other required consistency guarantees.

### 5. Reliability and Performance

- Define expected behavior when Redis is unavailable.
- Decide whether each Redis-dependent operation should fail open or fail closed.
- Prevent cache stampedes and unnecessary Redis request volume where relevant.
- Monitor memory usage, key expiration, connection health, latency, and eviction behavior.
- Use Redis persistence, replication, Sentinel, or Cluster only when availability and data requirements justify them.

### 6. Security

- Restrict network access to Redis.
- Apply authentication and TLS when supported and required by the deployment environment.
- Do not expose Redis publicly.
- Avoid sensitive information in keys, values, logs, and diagnostics.
- Apply least-privilege access where the Redis deployment supports it.

### 7. Technology Guidance

- Default integration: Spring Data Redis.
- Default client: Lettuce.
- Standard caching: Spring Cache Abstraction with Redis.
- Direct operations: `StringRedisTemplate` or `RedisTemplate`.
- Distributed locking: Use a reviewed implementation appropriate to the consistency requirements.
- Deployment: Reuse the project's existing Docker or infrastructure setup.

Always verify compatibility with the actual Spring Boot and Redis versions.

## Expected Output

Summarize:

- Why Redis is needed.
- Selected use case and data structures.
- Connection and configuration changes.
- Cache, expiration, and invalidation policies where applicable.
- Consistency and failure-handling decisions.
- Security and operational requirements.
- Verification performed and remaining limitations.

## Constraints

- Do not add Redis without a concrete requirement.
- Do not use Redis as the primary relational database.
- Do not introduce Redis Streams or Pub/Sub as a substitute for Kafka when durable event processing is required.
- Do not assume cache contents are always current.
- Do not implement unsafe distributed locks.
- Do not introduce Redis Cluster, Sentinel, or additional infrastructure without justification and approval.
