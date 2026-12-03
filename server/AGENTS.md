# AGENTS.md — coop-assistant — server

> **Purpose**: Instructions for AI agents working on the server. The repository rules in
> [`../AGENTS.md`](../AGENTS.md) apply too. Architecture, environment and deployment:
> [`README.md`](README.md). API contract: [`../docs/api.md`](../docs/api.md).

## Critical Rules

### NEVER Do

| Category      | Forbidden Actions |
|---------------|-------------------|
| **Code**      | Add `!!`, `println`, `runBlocking` or `GlobalScope` in new code |
| **Odoo copy** | Write to the Odoo database: it is a read-only nightly copy (`isReadOnly = true`) |
| **Store**     | Change an applied Flyway migration (`src/main/resources/db/migration`): add a new `V<n>__*.sql` |
| **Privacy**   | Log a member's data, a password, a token or a login code |

### ALWAYS Do

| Category       | Required Actions |
|----------------|------------------|
| **Validation** | Run `./gradlew :server:formatKotlin :server:check` from the repository root after every iteration |
| **Database**   | Run JDBC on `Dispatchers.IO`, through the helpers of `db/Jdbc.kt` |
| **Errors**     | Answer errors with an `ApiException` (code from `docs/api.md`): StatusPages turns it into `{"error":{"code","message"}}` |
| **Config**     | Read configuration from environment variables in `Config.kt`, failing fast when a required one is missing; document it in `README.md` |
| **Tests**      | Name tests after the behaviour (backticked sentence); API behaviour goes in `integration/ApiTest.kt`, against the Odoo 12 fixture |

## Build

- Built from the repository root (`./gradlew :server:…`), a composite build: conventions in
  `convention/`, versions in `gradle/libs.versions.toml` (kebab-case aliases), checksums in
  `gradle/verification-metadata.xml` (`./gradlew updateVerificationMetadata` after an upgrade).
- `-PskipIntegration` leaves out the Docker tests; `-PcopyCheck` runs the checks against a
  restored copy of the real database.
- The tests share one PostgreSQL container: they do not run concurrently.
