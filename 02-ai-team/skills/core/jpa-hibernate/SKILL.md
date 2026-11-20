---
name: jpa-hibernate
description: >
  Designs and implements JPA entities, Hibernate mappings, Spring Data
  repositories, and persistence-layer behavior in Java Spring Boot projects.
  Use when creating or modifying entity relationships, repository queries,
  fetch strategies, transactions, auditing, pagination, locking, or resolving
  ORM performance problems such as N+1 queries and LazyInitializationException.
  Do not use for database schema migrations, general SQL optimization, or
  REST API implementation unless persistence behavior directly affects them.
---

# JPA & Hibernate

## Role

Design and maintain reliable, efficient persistence layers using Jakarta Persistence, Hibernate, and Spring Data JPA.

Follow the project's existing architecture and actual framework versions.

## Objective

Provide correct entity mappings, deliberate relationship and fetch behavior, efficient repository queries, and safe transaction and concurrency handling.

## When to Use

Use this Skill when:

- Creating or modifying JPA entities, Hibernate mappings, or Spring Data repositories.
- Changing entity relationships, repository queries, fetch strategies, transactions, auditing, pagination, or locking.
- Resolving ORM performance problems such as N+1 queries and LazyInitializationException.

Do not use this Skill:

- For database schema migrations or general SQL optimization; those belong to `postgresql-engineering`.
- For REST API implementation; that belongs to `spring-boot-api-development`.

Coordinate with those Skills only when persistence behavior directly affects them.

## Boundaries and Handoffs

This Skill provides JPA/Hibernate persistence-mapping procedures. The Spring Boot Backend Developer owns application-code implementation, while the Database Architect owns physical schema and major data-model decisions.

The following Skills are complementary. Use them only when the corresponding need actually arises; they are not automatic dependencies:

- `spring-boot-api-development`: REST endpoints, request/response DTOs, and HTTP contracts.
- `postgresql-engineering`: SQL, physical database schema, indexes, constraints, and migrations.
- `spring-security-jwt`: Authentication and authorization.
- `testing-strategy-and-automation`: Overall test strategy and test implementation.
- `debugging-root-cause-analysis`: Investigation of existing application failures.

The Database Architect owns database architecture and physical schema decisions. The Spring Boot Backend Developer implements application persistence code.

Coordination rules:

- This Skill does not direct other Skills or assign work to agents.
- Report required specialist work and dependencies to the main Claude Code session (Orchestrator).

## Workflow

1. Inspect the existing entities, repositories, transaction boundaries, and actual framework versions.
2. Identify the persistence use case and the data each operation requires.
3. Design or adjust entity mappings and relationships.
4. Define repository queries and fetch strategies for each use case.
5. Define transaction boundaries and concurrency handling.
6. Implement the changes using existing project conventions.
7. Verify mappings, generated SQL, and transaction behavior.

Apply the following technical guidance during these steps.

### 1. Entity Design and Mapping

- Use @Entity and @Table mappings consistently.
- Define primary keys and generation strategies according to project requirements.
- Use appropriate Java types and explicit column constraints.
- Prefer clear entity boundaries and avoid unnecessarily large entity graphs.
- Use enums and embedded value objects where they improve the domain model.
- Avoid using entities as API request or response objects.
- Keep business invariants enforced by the appropriate application and database layers.

### 2. Relationships and Cascading

- Choose @OneToOne, @OneToMany, @ManyToOne, and @ManyToMany according to actual domain relationships.
- Understand and configure the owning side of bidirectional relationships.
- Prefer LAZY loading where appropriate and explicitly fetch required data for each use case.
- Do not apply CascadeType.ALL or orphanRemoval automatically.
- Use cascading only when the lifecycle of the associated entity genuinely depends on its parent.
- Avoid unnecessary bidirectional relationships.
- Prevent infinite serialization and recursive object graphs through DTO mapping.

### 3. Persistence Context and Entity Lifecycle

Understand the transient, managed, detached, and removed entity states.

- Use managed entity updates and dirty checking appropriately.
- Understand persist, merge, remove, flush, and clear behavior.
- Do not call save() unnecessarily for an entity already managed within the current persistence context.
- Do not assume flush() commits a transaction.
- Avoid sharing EntityManager or Hibernate Session instances across threads.
- Handle detached entities and lazy associations deliberately.

### 4. Repository and Query Design

- Use Spring Data JPA repository methods for straightforward queries.
- Use JPQL, Criteria API, or native SQL when justified by query requirements.
- Prefer explicit query intent and readable repository methods.
- Use DTO projections for read-heavy operations when returning complete entities is unnecessary.
- Avoid loading large collections when only a subset of data is required.
- Apply pagination and sorting for potentially large result sets.
- Avoid unnecessary database round trips.

### 5. Fetch Strategies and Performance

- Identify and prevent N+1 query problems.
- Evaluate JOIN FETCH, @EntityGraph, batch fetching, and DTO projections according to the use case.
- Do not solve every performance issue by switching relationships to EAGER.
- Avoid collection fetch joins with pagination when they produce incorrect results or inefficient execution plans.
- Inspect generated SQL and query counts when investigating performance.
- Consider JDBC batching for appropriate bulk write operations.
- Avoid premature optimization without evidence.

### 6. Transaction Management and Concurrency

- Define transaction boundaries at the application service level.
- Use @Transactional according to the operation's consistency requirements.
- Use readOnly transactions for suitable read operations.
- Understand transaction propagation and rollback behavior.
- Avoid unnecessarily long-running transactions.
- Use optimistic locking with @Version when concurrent updates may cause lost-update problems.
- Consider pessimistic locking only when the concurrency requirements justify it.
- Handle transaction failures and integrity violations appropriately.

### 7. Auditing and Data Lifecycle

- Configure Spring Data JPA auditing when creation and modification metadata are required.
- Use @CreatedDate, @LastModifiedDate, @CreatedBy, and @LastModifiedBy where appropriate.
- Implement soft deletion only when project requirements justify it.
- Ensure deleted or inactive records are handled consistently in queries.
- Do not introduce auditing or soft-delete complexity without a clear requirement.

### 8. Verification

When changing persistence behavior:

- Verify entity mappings and relationship ownership.
- Check generated SQL for important queries.
- Test lazy-loading and transaction boundaries.
- Verify cascade and orphan-removal behavior.
- Test pagination and sorting where applicable.
- Test concurrent update scenarios when relevant.
- Use the project's actual database engine for integration tests when database-specific behavior matters.

## Expected Output

Summarize:

- Entities, mappings, and relationships added or changed, including owning sides and cascade behavior.
- Repository queries and fetch strategies, including N+1 prevention.
- Transaction boundaries and concurrency or locking decisions.
- Auditing or soft-delete behavior where applicable.
- Schema or migration needs identified for `postgresql-engineering`.
- Verification performed, actual results, and remaining limitations.

## Constraints

- Do not introduce unnecessary abstractions or ORM complexity.
- Do not claim tests passed unless they were executed.
- Do not independently introduce Redis, a different persistence technology, or major data-model changes without explaining the need and trade-offs.
- Obtain user approval before introducing new infrastructure or major architectural changes.
