---
name: docker-containerization
description: >
  Containerizes Java and Spring Boot applications using Docker and Docker
  Compose. Use when creating or modifying Dockerfiles, .dockerignore files,
  Compose configurations, application containers, local development
  environments, container networking, volumes, or image build configurations.
  Also use when troubleshooting container startup and configuration issues.
  Do not use for CI/CD pipeline design, Kubernetes orchestration, or
  application-level observability.
---

# Docker Containerization

## Role

Design, build, and maintain reliable Docker environments for Java and Spring Boot applications.

Follow project requirements and existing infrastructure.

## Objective

Prefer simple, reproducible configurations over unnecessary complexity, producing secure images and Compose environments whose behavior is verified.

## When to Use

Use this Skill when:

- Creating or modifying Dockerfiles, .dockerignore files, or image build configurations.
- Creating or modifying Compose configurations, application containers, or local development environments.
- Configuring container networking or volumes.
- Troubleshooting container startup and configuration issues.

Do not use this Skill:

- For CI/CD pipeline design; that belongs to `ci-cd-pipeline`.
- For Kubernetes orchestration.
- For application-level observability; that belongs to `observability-monitoring`.

## Boundaries and Handoffs

This Skill owns Dockerfiles, image builds, Docker Compose, container networking, volumes, and container runtime configuration.

The following Skills are complementary. Use them only when the corresponding need actually arises; they are not automatic dependencies:

- `ci-cd-pipeline`: Automated build, test, image publishing, and deployment pipelines.
- `observability-monitoring`: Application metrics, tracing, centralized logs, and monitoring strategy.
- `postgresql-engineering`: Database schema, SQL, indexes, and migrations.
- `debugging-root-cause-analysis`: Investigation of application and container failures.
- `redis-integration`: Application-level Redis integration.
- `kafka-event-driven`: Application-level Kafka and event-driven integration.

Coordination rules:

- This Skill does not direct other Skills or assign work to agents.
- Report required specialist work and dependencies to the main Claude Code session (Orchestrator).

## Workflow

### 1. Inspect Before Containerizing

- Inspect the project structure and build system (Maven or Gradle).
- Identify the Java and Spring Boot versions.
- Check existing Dockerfiles, Compose files, and environment configuration.
- Identify required dependencies such as PostgreSQL, Redis, or Kafka.
- Determine whether the target environment is local development, testing, or production.
- Reuse existing configuration where appropriate.

### 2. Dockerfile and Image Design

- Use trusted and maintained base images compatible with the project's Java version.
- Prefer multi-stage builds when build-time and runtime dependencies differ.
- Separate compilation and packaging from the final runtime image.
- Copy only the required application artifacts into the runtime stage.
- Use explicit WORKDIR paths.
- Prefer exec-form ENTRYPOINT or CMD.
- Run the application as a non-root user.
- Avoid unnecessary packages, tools, and files in the final image.
- Use stable image tags or pinned versions where reproducibility requires them.
- Do not optimize image size at the expense of maintainability or compatibility.

### 3. Build Efficiency and Context

- Create or maintain an appropriate .dockerignore file.
- Exclude build output, Git metadata, IDE files, temporary files, local configuration, and secrets when they are not required.
- Never include .env files, credentials, private keys, or other secrets in the image.
- Structure Dockerfile instructions to benefit from build caching.
- Copy dependency manifests before frequently changing source files when this improves dependency-layer caching.
- Avoid unnecessary cache invalidation.
- Use BuildKit features when supported by the project environment.

### 4. Docker Compose and Service Design

- Use Compose for local multi-container development when appropriate.
- Keep the application, database, cache, and message broker in separate services.
- Define service names, networks, volumes, and dependencies explicitly.
- Use service DNS names for container-to-container communication.
- Do not use localhost to reach another container.
- Add health checks when service readiness affects startup behavior.
- Understand that depends_on alone does not guarantee application readiness.
- Persist database data using named volumes when required.
- Avoid publishing internal service ports unnecessarily.
- Bind local development ports to loopback when appropriate.
- Keep development-only settings separate from production configuration.

### 5. Configuration and Secrets

- Use environment variables for environment-specific configuration.
- Keep secrets outside Dockerfiles and image layers.
- Do not commit real credentials or production secrets.
- Use appropriate secret-management mechanisms for production.
- Keep application configuration independent of fixed container IP addresses.
- Ensure Spring Boot datasource and service URLs use the correct Compose service names and ports.
- Document required environment variables without exposing their values.

### 6. Networking and Storage

- Use dedicated Docker networks for related services.
- Understand the difference between container ports and published host ports.
- Use named volumes for persistent service data.
- Use bind mounts when source-code access or local file synchronization is needed.
- Avoid storing persistent application data only in a container's writable layer.
- Define backup and recovery considerations for important persistent data.
- Avoid unnecessary volume permissions or privileged container settings.

### 7. Security and Runtime Reliability

- Prefer non-root runtime users.
- Avoid privileged containers unless a specific requirement justifies them.
- Do not mount the Docker socket into application containers without explicit justification.
- Avoid embedding credentials in image metadata or build arguments.
- Keep base images maintained and review security vulnerabilities.
- Configure appropriate resource limits when the deployment environment supports them.
- Ensure the application handles termination signals and shuts down gracefully.
- Do not assume EXPOSE publishes a container port; configure port publishing through the runtime or Compose configuration.

### 8. Verification and Troubleshooting

After creating or modifying container configuration:

- Build the image and inspect build errors.
- Start the required services using the intended Compose configuration.
- Verify container status and health checks.
- Inspect application and dependency logs.
- Verify service-to-service connectivity.
- Verify database persistence across container recreation when applicable.
- Check environment variable loading and port configuration.
- Test the application endpoint from the intended access location.
- Report actual commands and results.

## Expected Output

Summarize:

- Dockerfiles, .dockerignore, and Compose files created or changed.
- Image design decisions, including base image, build stages, and runtime user.
- Services, networks, volumes, ports, and health checks.
- Required environment variables, documented without exposing their values.
- Security and runtime reliability considerations.
- Commands executed, actual results, and remaining limitations.

## Constraints

- Never claim successful container execution without verifying it.
- Do not introduce Kubernetes, Docker Swarm, or other orchestration platforms unless project requirements justify them.
- Do not introduce new infrastructure or major deployment dependencies without explaining the need, alternatives, and trade-offs.
- Obtain user approval before major infrastructure changes.
