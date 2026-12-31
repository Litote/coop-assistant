# AGENTS.md — coop-assistant

> **Purpose**: Instructions for AI agents working on this codebase.
> For installation and usage, see [`README.md`](README.md) and [`server/README.md`](server/README.md).
> For contributing guidelines, the build and the CI, see [`CONTRIBUTING.md`](CONTRIBUTING.md) — read the relevant section before changing the build, the CI or the architecture.
> The API contract between the app, the Odoo module and the server is [`docs/api.md`](docs/api.md).

---

## Critical Rules

### NEVER Do

| Category         | Forbidden Actions                                                                |
|------------------|----------------------------------------------------------------------------------|
| **Dependencies** | Add/upgrade dependencies without explicit request, change the version catalog or `pubspec.yaml` |
| **Licence**      | Add a GPL or AGPL dependency to the app (`app/`): it could no longer be published on the App Store |
| **Security**     | Log secrets, members' data or tokens; expose environment variables; commit credentials or `.env` |
| **Odoo module**  | Return a field that is not whitelisted, or a `sudo()` not filtered on the calling member |
| **Scope**        | Mass refactors, rename symbols unnecessarily, formatting-only changes            |
| **Commit**       | Commit unless the user explicitly asks for a commit or a PR                      |

### ALWAYS Do

| Category                   | Required Actions |
|----------------------------|------------------|
| **Dependency proposal**    | When adding a library is the cleanest solution, **stop and ask the user explicitly** — name the library, the exact version, and why — instead of working around it. Implement it only after approval. |
| **Testing**                | When fixing a bug, add the failing test first, THEN fix the bug. Add tests for every logic change. |
| **API contract**           | Any change to the API updates [`docs/api.md`](docs/api.md), and both sides that serve it: the Odoo module and the server. |
| **SonarCloud**             | After every code change, run `./gradlew allSonar` from the repository root and fix every issue it reports (project `Litote_coop-assistant`, queried with the `sonarqube` MCP server). The token is in `~/.gradle/gradle.properties` (`systemProp.sonar.token`): do not skip this step because `SONAR_TOKEN` is not set. |
| **Imports**                | Use single imports only. |
| **Language**               | Write all code, comments and documentation in English; the app's interface is in French. |
| **Visibility**             | Prefer private by default (`private`/`internal` in Kotlin, `_prefix` in Dart). |
| **Immutability**           | Prefer `val`/`final` and immutable collections. |
| **Document**               | User-facing changes → `README.md` / `server/README.md`; contributor, build or CI changes → `CONTRIBUTING.md`; agent rules → `AGENTS.md`. |

---

## Definition of Done

A change is complete when:

- [ ] Only relevant files are modified
- [ ] Tests are added for new logic
- [ ] `./gradlew format` passes from the repository root
- [ ] `./gradlew check` passes from the repository root (server lint and tests — Docker needed for the Testcontainers fixture — then the app's format, analysis and tests); no compiler warning
- [ ] For the Odoo module: `ruff check odoo && ruff format --check odoo`, and its tests (see `README.md`)
- [ ] IDE diagnostics report zero errors on every changed Kotlin and Dart file
- [ ] `./gradlew allSonar` passes: SonarCloud quality gate (coverage ≥ 80% on new code, 0 hotspots to review, 0 new issues)

---

## Sub-Agent Structure

Each component has a dedicated sub-agent with a strict scope boundary. Sub-agents are optional: use them when the user asks for one; otherwise the main session works across components directly, following each component's entry context.

Copilot custom agent profiles live in `.github/agents/*.agent.md`; Claude mirrors live in `.claude/agents/*.md`. Keep names, scope boundaries and entry-context rules aligned across both locations.

### server-agent
- **Scope:** `server/` exclusively
- **Entry context:** [`server/AGENTS.md`](server/AGENTS.md)
- **Stack:** Kotlin / Ktor / JDBC on PostgreSQL / Docker
- **Must not touch:** `app/`, `odoo/`

### app-agent
- **Scope:** `app/` exclusively
- **Entry context:** [`app/AGENTS.md`](app/AGENTS.md)
- **Stack:** Flutter / Dart (bloc, drift, dio, go_router)
- **Must not touch:** `server/`, `odoo/`

### odoo-agent
- **Scope:** `odoo/` exclusively
- **Entry context:** [`odoo/AGENTS.md`](odoo/AGENTS.md)
- **Stack:** Python / Odoo 18
- **Must not touch:** `server/`, `app/`

### Cross-component tasks
When a task spans several components (e.g. "add an endpoint and use it in the app"), start from the contract in [`docs/api.md`](docs/api.md), update it first, then each side that serves or uses it.

---

## Agent Behavior Guidelines

**When generating code:**
- Be minimal — change only what's necessary
- Be conservative — preserve existing patterns
- Be explicit — no hidden side effects

**When uncertain:**
- Prefer no change over speculative change
- Explain conflicts with requirements
