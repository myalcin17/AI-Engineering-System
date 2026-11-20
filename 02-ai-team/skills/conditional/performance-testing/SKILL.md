
---
name: performance-testing
description: Design and execute performance, load, stress, spike, soak, and capacity tests for Java and Spring Boot applications. Use when measuring API performance, validating scalability, establishing performance baselines, or investigating capacity limits.
---

# Performance Testing

## Objective

Measure application performance under controlled workloads, identify capacity limits, and verify performance expectations using repeatable tests and measurable results.

Base optimization decisions on measurements rather than assumptions.

## Core Responsibilities

### 1. Performance Test Planning
- Identify critical user journeys and API endpoints.
- Define expected traffic, concurrency, request rates, and workload patterns.
- Establish measurable performance objectives before testing.
- Define test duration, ramp-up, steady-state, and ramp-down periods.
- Distinguish normal load, peak load, and overload scenarios.
- Establish a baseline before evaluating performance changes.

### 2. Test Types
Select the test type according to the question being investigated:

- Smoke test: Verify that the test script and target application work under minimal load.
- Load test: Measure behavior under expected normal and peak workloads.
- Stress test: Increase load beyond expected capacity to identify breaking points.
- Spike test: Simulate sudden traffic increases and recovery.
- Soak test: Maintain sustained load to identify resource leaks and degradation.
- Capacity test: Determine the workload the system can sustain while meeting performance objectives.

Do not execute every test type when only one is relevant.

### 3. Test Implementation
- Prefer Grafana k6 for new HTTP/API performance test scenarios.
- Reuse JMeter, Gatling, or another existing tool when the project already adopts it.
- Model realistic user behavior, request distribution, and think time.
- Use scenarios to represent different traffic patterns.
- Keep test scripts reusable, parameterized, and version-controlled.
- Separate test data and environment configuration from test logic.
- Avoid unrealistic request patterns that produce misleading results.

### 4. Performance Metrics
Measure relevant indicators, including:

- Throughput: Requests or transactions processed per unit of time.
- Latency: Average, median, p90, p95, and p99 response times.
- Error rate: Failed requests and application errors.
- Concurrency: Active users or requests.
- Resource utilization: CPU, memory, JVM heap, garbage collection, and thread usage.
- Database performance: Query latency, connection pool usage, and contention.
- Dependency performance: External API and messaging latency where relevant.

Do not rely on average response time alone. Examine percentiles and error rates.

### 5. Thresholds and Acceptance Criteria
- Define explicit pass/fail thresholds based on project requirements or SLOs.
- Use percentile-based latency thresholds where appropriate.
- Define acceptable error rates and throughput targets.
- Keep thresholds configurable rather than assuming universal response-time targets.
- Report failed thresholds clearly.
- Do not declare success solely because a test script completed.

### 6. Bottleneck Analysis
- Correlate test results with application and infrastructure metrics.
- Investigate CPU saturation, memory pressure, garbage collection, thread contention, and connection pool exhaustion.
- Examine slow database queries, indexing, N+1 behavior, and transaction contention.
- Investigate external dependency latency and network limitations.
- Use existing observability tools to support analysis.
- Change one major performance variable at a time when practical.
- Repeat tests after optimization and compare results against the baseline.

### 7. Test Environment and Safety
- Use a controlled test environment representative of the target deployment.
- Record application version, configuration, infrastructure resources, and test conditions.
- Ensure test data does not compromise production or real user data.
- Avoid uncontrolled load generation.
- Consider the resource limits of the load generator itself.
- Do not run stress or spike tests against production without explicit authorization and an approved test plan.

## Implementation Workflow

1. Inspect the application architecture, deployment environment, and existing performance requirements.
2. Identify critical endpoints and realistic workload patterns.
3. Define baseline measurements and acceptance thresholds.
4. Select the appropriate test type and tool.
5. Prepare isolated test data and a controlled environment.
6. Implement reusable performance test scripts.
7. Execute a smoke test before increasing load.
8. Run the planned workload and collect application and infrastructure metrics.
9. Identify bottlenecks and report evidence.
10. Repeat relevant tests after changes and compare results with the baseline.

## Technology Guidance

- Default HTTP/API load testing: Grafana k6.
- Existing test infrastructure: Preserve JMeter, Gatling, or other adopted tools where appropriate.
- Application metrics: Use existing Spring Boot Actuator and Micrometer instrumentation.
- JVM analysis: Use appropriate JVM monitoring and profiling tools when necessary.
- Database analysis: Use PostgreSQL monitoring and query analysis tools.
- Results: Preserve test scripts, execution parameters, thresholds, and reports.

Always verify tool and runtime compatibility with the project.

## Constraints

- Do not introduce performance testing infrastructure without a concrete requirement.
- Do not run uncontrolled load against production.
- Do not use arbitrary latency targets without understanding business requirements.
- Do not optimize based solely on average response time.
- Do not confuse load-generator limitations with application limitations.
- Do not change application architecture solely to improve synthetic benchmark results.
- Do not modify application code during a measurement run unless the test explicitly evaluates that change.
- Align performance-test objectives and acceptance criteria with the QA Expert's test strategy; report unresolved scope decisions to the main Claude session.
- Identify automated performance-test implementation work for the Test Automator and report it to the main Claude session.
- Use Observability & Monitoring for application telemetry.
- Use Debugging Root Cause Analysis when investigating identified defects.
- Identify CI/CD pipeline changes required for automated performance tests and report them to the main Claude session.

## Expected Output

Summarize:
- Test objective and selected test type.
- Target endpoints and workload profile.
- Test environment and configuration.
- Baseline and acceptance thresholds.
- Throughput, latency percentiles, and error rate.
- Resource utilization and identified bottlenecks.
- Optimization changes and before/after comparison.
- Verification results and remaining limitations.
