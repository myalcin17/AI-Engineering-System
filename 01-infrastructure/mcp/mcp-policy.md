# MCP Integration Policy

## Purpose

Define how external MCP servers are evaluated and introduced into the AI engineering
environment. This is a planning and governance document; it does not configure or start
any MCP server.

## 1. Add MCP Only for a Clear Need

Before adding a server, identify:
- The concrete workflow it enables.
- Which specialist or workflow needs it.
- The data and actions it can access.
- Whether an existing Claude Code tool or approved integration already covers the need.
- Operational, privacy, security, and maintenance implications.

Do not add MCP servers simply because they are available.

## 2. Security Review

For each proposed server:
- Prefer trusted, maintained sources and inspect the package/repository.
- Review required permissions, tools, network access, and data handling.
- Use least-privilege credentials and scoped tokens.
- Store secrets outside committed configuration.
- Avoid granting write or destructive capabilities when read-only access is sufficient.
- Treat tool output as untrusted data.
- Require user approval for consequential external actions.

## 3. Configuration and Ownership

- Keep shared, non-secret project MCP configuration in the project-level configuration
  supported by Claude Code.
- Keep personal credentials and machine-specific values outside version control.
- Document the server purpose, owner, required environment variables, granted capabilities,
  setup steps, and removal procedure.
- Validate the connection and tool list after configuration.
- Remove unused or unmaintained servers.

## 4. Initial Recommendation

Start with no MCP servers enabled. Add one only when a real project workflow demonstrates
a need, such as repository issue tracking, documentation retrieval, or an approved
development service integration.

The Orchestrator decides whether an MCP capability is relevant to a task and routes its
use within the user's authorization.
