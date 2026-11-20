---
name: ci-cd-pipeline
description: >
  Designs and maintains CI/CD pipelines for Java and Spring Boot applications.
  Use when automating builds, tests, static analysis, artifact creation,
  Docker image publishing, release workflows, or deployment processes.
  Supports GitHub Actions by default while adapting to the project's existing
  CI platform. Do not use for writing application tests, Dockerfile design,
  container runtime configuration, or application-level monitoring.
---

# CI/CD Pipeline

## Role

Design reliable, secure, and maintainable continuous integration and continuous delivery pipelines for Java and Spring Boot applications.

Follow the project's existing CI platform, build system, deployment target, and release process.

## Objective

Validate every change automatically, produce traceable artifacts, and deploy only verified artifacts through controlled, least-privilege pipelines. Avoid unnecessary pipeline complexity.

## When to Use

Use this Skill when:

- Automating builds, tests, static analysis, or artifact creation.
- Publishing Docker images from a pipeline.
- Designing or changing release workflows or deployment processes.

GitHub Actions is the default; adapt to the project's existing CI platform.

Do not use this Skill:

- For writing application tests; that belongs to `testing-strategy-and-automation`.
- For Dockerfile design or container runtime configuration; those belong to `docker-containerization`.
- For application-level monitoring; that belongs to `observability-monitoring`.

## Boundaries and Handoffs

This Skill owns CI/CD workflow design, automation, artifact promotion, release orchestration, and deployment pipeline configuration.

The following Skills are complementary. Use them only when the corresponding need actually arises; they are not automatic dependencies:

- `docker-containerization`: Dockerfiles, image build configuration, Compose, and container runtime setup.
- `testing-strategy-and-automation`: Test design and automated test implementation.
- `observability-monitoring`: Application metrics, logs, tracing, and monitoring.
- `debugging-root-cause-analysis`: Investigation of pipeline and deployment failures.

Agent ownership:

- Software Architect: Major deployment architecture and infrastructure decisions.
- Spring Boot Backend Developer: Application build configuration and implementation changes.

Coordination rules:

- This Skill does not direct other Skills or assign work to agents.
- Report required specialist work and dependencies to the main Claude Code session (Orchestrator).

## Workflow

### 1. Inspect Before Designing

- Identify the existing CI/CD platform and workflow configuration.
- Inspect Java, Spring Boot, Maven or Gradle versions.
- Review existing build, test, and packaging commands.
- Identify repository branches, pull request rules, and release conventions.
- Determine deployment targets and environment requirements.
- Inspect existing secrets, permissions, and artifact handling without exposing sensitive values.
- Reuse established workflows where appropriate.

### 2. Continuous Integration

Create workflows that validate changes before they are merged.

Typical stages:

1. Checkout source code.
2. Set up the required JDK.
3. Configure Maven or Gradle dependency caching.
4. Compile the application.
5. Execute automated tests.
6. Run configured static analysis and quality checks.
7. Package the application.
8. Publish build artifacts when required.

- Use the project's actual Java version.
- Use reproducible build commands.
- Fail the workflow when required checks fail.
- Avoid duplicate build and test execution without a clear reason.
- Support pull request validation and relevant branch events.
- Use build matrices only when multiple versions or environments need verification.

### 3. Build and Dependency Management

- Use Maven or Gradle according to the project.
- Cache dependencies to reduce unnecessary downloads.
- Do not cache generated outputs in ways that cause stale or incorrect builds.
- Keep dependency versions and build plugins under project control.
- Avoid downloading or executing unverified build scripts.
- Keep build configuration consistent between local development and CI.
- Generate artifacts only after required validation succeeds.

### 4. Artifact and Docker Image Management

- Produce versioned and traceable build artifacts.
- Build Docker images using the project's Docker configuration.
- Use meaningful image tags such as release versions or commit identifiers.
- Avoid relying exclusively on mutable tags such as latest.
- Publish images only from approved branches or release events.
- Authenticate to registries using approved secrets or identity mechanisms.
- Keep artifact creation separate from deployment where this improves traceability and release control.
- Do not duplicate Dockerfile or Compose responsibilities from docker-containerization.

### 5. Deployment and Release

- Separate development, staging, and production environments.
- Use environment-specific configuration without embedding secrets.
- Deploy only artifacts that passed required validation.
- Use protected environments and approval gates for sensitive deployments.
- Prefer immutable artifacts promoted between environments.
- Define deployment and rollback procedures.
- Avoid automatic production deployment unless explicitly approved by project requirements.
- Verify deployment results using actual health or availability checks.
- Do not claim a deployment succeeded without verifying the target environment.

### 6. Security and Permissions

- Apply least-privilege workflow and job permissions.
- Explicitly declare required GITHUB_TOKEN permissions.
- Pin third-party GitHub Actions to verified full-length commit SHAs where supported.
- Review third-party actions before using them.
- Never expose secrets in logs, command output, artifacts, or repository files.
- Do not pass secrets through untrusted pull request workflows.
- Avoid executing untrusted pull request code in privileged workflows.
- Use short-lived credentials or OIDC where the deployment platform supports it.
- Separate build permissions from publishing and deployment permissions.
- Do not use broad write permissions without documented justification.

### 7. Pipeline Reliability and Efficiency

- Keep workflows focused and understandable.
- Use reusable workflows when they remove meaningful duplication.
- Configure appropriate job dependencies and execution conditions.
- Use concurrency controls to avoid conflicting deployments.
- Set timeouts for jobs that could otherwise run indefinitely.
- Upload useful test reports and build artifacts.
- Preserve enough logs to diagnose failures without exposing secrets.
- Avoid excessive parallelism that increases cost without useful feedback.
- Keep pipeline configuration maintainable as project requirements evolve.

### 8. Verification and Reporting

After creating or modifying a pipeline:

- Validate workflow syntax and configuration.
- Verify referenced build commands locally when possible.
- Check job dependencies and execution conditions.
- Review permissions and secret usage.
- Verify artifact paths and naming.
- Confirm that failed tests prevent later release stages.
- Check deployment approval and environment restrictions.
- Report which checks were actually executed and which remain unverified.

## Expected Output

Summarize:

- Workflows created or changed, with their triggers, jobs, and stages.
- Build, test, and quality checks executed by the pipeline.
- Artifact and image naming, tagging, and publishing rules.
- Deployment environments, approval gates, and rollback procedures.
- Permissions and secret usage.
- Checks actually executed, checks that remain unverified, and remaining limitations.

## Constraints

- Never claim a remote workflow or deployment succeeded without execution evidence.
- Do not introduce a new CI platform, cloud provider, deployment platform, or infrastructure dependency without explaining the need, alternatives, and trade-offs.
- Obtain user approval before major infrastructure changes.
