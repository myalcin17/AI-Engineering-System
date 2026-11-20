---
name: postgresql-engineering
description: >
  Designs and maintains PostgreSQL database schemas, SQL queries, indexes,
  constraints, and database migrations in backend applications. Use when
  creating or changing tables, columns, relationships at the database level,
  constraints, indexes, SQL queries, query plans, or Flyway/Liquibase
  migrations. Do not use for JPA entity mapping, Hibernate fetch strategies,
  REST API implementation, or general application-layer logic.
---

# PostgreSQL Engineering

## Role

Design reliable, consistent, and maintainable PostgreSQL databases.

Use the PostgreSQL version and migration tooling already established by the project.

## Objective

Prioritize data integrity, query performance, and safe schema evolution.

## When to Use

Use this Skill when:

- Creating or changing tables, columns, or relationships at the database level.
- Defining constraints or indexes.
- Writing or optimizing SQL queries and analyzing query plans.
- Creating or reviewing Flyway or Liquibase migrations.

Do not use this Skill:

- For JPA entity mapping or Hibernate fetch strategies; those belong to `jpa-hibernate`.
- For REST API implementation; that belongs to `spring-boot-api-development`.
- For general application-layer logic.

## Boundaries and Handoffs

This Skill provides PostgreSQL engineering procedures. The Database Architect owns detailed database design decisions; the Spring Boot Backend Developer implements application-layer persistence integration.

The following Skills are complementary. Use them only when the corresponding need actually arises; they are not automatic dependencies:

- `jpa-hibernate`: Java entities, ORM mappings, relationships, and persistence-context behavior.
- `spring-boot-api-development`: REST endpoints and API contracts.
- `spring-security-jwt`: Authentication and authorization implementation.
- `testing-strategy-and-automation`: Overall test strategy and test implementation.
- `debugging-root-cause-analysis`: Investigation of application and database failures.

The Database Architect owns database architecture and major data-model decisions. The Spring Boot Backend Developer implements application-layer integration.

Coordination rules:

- This Skill does not direct other Skills or assign work to agents.
- Report required specialist work and dependencies to the main Claude Code session (Orchestrator).

## Workflow

1. Inspect the current schema, migration history, and migration tooling.
2. Model the required tables, columns, data types, and relationships.
3. Define constraints and indexes based on data rules and actual query patterns.
4. Write or optimize SQL and evaluate query plans where relevant.
5. Plan migrations for safe, backward-compatible schema evolution.
6. Verify migrations and queries against a disposable PostgreSQL database.

Apply the following technical guidance during these steps.

### 1. Schema and Data Modeling

- Inspect the existing schema before proposing changes.
- Use clear, consistent table and column naming.
- Select data types according to actual data requirements.
- Use PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL, and CHECK constraints to enforce data integrity.
- Define explicit deletion and update behavior for foreign keys.
- Normalize data appropriately; denormalize only when justified.
- Use TIMESTAMPTZ for timestamps representing real-world points in time.
- Choose NUMERIC or an appropriate integer-based representation for monetary values; never use floating-point types for exact money.
- Avoid storing values in JSONB when relational columns provide a clearer and more enforceable model.
- Consider UUID or identity-based keys according to project requirements.

### 2. SQL and Query Engineering

- Write readable and maintainable SQL.
- Prefer parameterized queries; never concatenate untrusted input into SQL.
- Avoid SELECT * when only specific columns are needed.
- Use appropriate JOINs and avoid unnecessary subqueries.
- Apply pagination to potentially large result sets.
- Use bulk operations where they are more efficient than repeated statements.
- Evaluate query behavior using EXPLAIN and, when appropriate, EXPLAIN ANALYZE.
- Do not assume a query is slow or fast without evidence.
- Consider execution plans, row estimates, filtering, sorting, and join costs.

### 3. Index Design and Optimization

- Evaluate indexes for columns frequently used in WHERE, JOIN, ORDER BY, and uniqueness checks.
- Consider composite, partial, expression, and covering indexes when justified by actual query patterns.
- Respect column order in composite indexes.
- Avoid creating redundant or unnecessary indexes.
- Consider write overhead and storage costs when adding indexes.
- Inspect query plans before and after important index changes.
- Remember that indexes on foreign-key referencing columns are not created automatically by PostgreSQL; evaluate whether they are needed.

### 4. Constraints and Data Integrity

- Prefer enforcing critical data rules at the database level.
- Use CHECK constraints for valid ranges and domain restrictions.
- Use UNIQUE constraints for values that must be unique.
- Handle nullable values deliberately, especially in uniqueness rules.
- Prevent invalid states from being stored.
- Consider transaction boundaries and concurrent writes when enforcing business-critical invariants.
- Do not rely exclusively on application validation for database integrity.

### 5. Database Migrations

Use the project's existing Flyway or Liquibase setup.

For Flyway:

- Follow the project's established versioned migration naming convention.
- Use repeatable migrations only for appropriate objects.
- Never modify a versioned migration that has already been applied in a shared environment.
- Check migration history and existing files before creating a new version.
- Keep migrations focused and reviewable.
- Validate migrations before deployment.

For schema changes:

- Prefer backward-compatible, staged changes.
- Use expand-and-contract for risky column or table changes.
- Add nullable columns or safe defaults where appropriate.
- Backfill existing data before enforcing new constraints when necessary.
- Avoid directly renaming or dropping columns when deployed application versions may still depend on them.
- Consider lock duration and table size before running expensive operations.
- Use CREATE INDEX CONCURRENTLY when appropriate for production workloads.
- Remember that PostgreSQL CREATE INDEX CONCURRENTLY cannot run inside a transaction block. Configure the migration tool accordingly.
- Include rollback or recovery considerations for risky changes.

### 6. Transactions and Concurrency

- Understand PostgreSQL transaction isolation levels.
- Use transactions to preserve multi-statement consistency.
- Consider unique constraints and locking for race-prone operations.
- Evaluate optimistic and pessimistic concurrency strategies according to the use case.
- Avoid unnecessarily long-running transactions.
- Understand deadlocks and design transaction operations consistently.
- Never assume application-level checks alone prevent concurrent data races.

### 7. PostgreSQL-Specific Features

Use PostgreSQL features when they provide a concrete benefit:

- JSONB for appropriate semi-structured data.
- CTEs for readable and maintainable complex queries.
- Window functions for analytical and ranking queries.
- Partial and expression indexes for suitable query patterns.
- Full-text search when its capabilities meet the requirement.
- Row-Level Security when database-level tenant isolation is required.

Do not introduce PostgreSQL-specific complexity without a clear requirement.

### 8. Verification and Safety

Before applying database changes:

- Inspect the current schema and migration history.
- Review SQL for correctness and data-loss risks.
- Verify constraints and indexes.
- Test migrations against a disposable PostgreSQL database.
- Check important query plans and expected behavior.
- Consider existing data and application compatibility.

## Expected Output

Summarize:

- Schema changes, data types, and constraints added or changed.
- Indexes and the query patterns that justify them.
- Migrations created, including staging, backfill, locking, and rollback or recovery considerations.
- Query plan findings where relevant.
- Data-loss, compatibility, and concurrency risks.
- Verification performed against a disposable database, actual results, and remaining limitations.

## Constraints

- Do not introduce unnecessary database features or dependencies.
- Never run destructive operations against production or shared databases. Obtain explicit user authorization for any such operation.
- Never claim a migration or query was tested unless it was actually executed.
- Do not introduce another database, Redis, or major infrastructure dependency without explaining the need, alternatives, and trade-offs.
- Obtain user approval before major architectural changes.
