# AGENTS.md — coop-assistant — Odoo module

> **Purpose**: Instructions for AI agents working on the Odoo 18 module. The repository rules in
> [`../AGENTS.md`](../AGENTS.md) apply too. API contract: [`../docs/api.md`](../docs/api.md).

## Critical Rules

### NEVER Do

| Category     | Forbidden Actions |
|--------------|-------------------|
| **Data**     | Use `sudo()` without filtering on the calling member, or return a field that is not whitelisted |
| **Scope**    | Compute in the module what the app can compute: the module authenticates, filters and returns raw data |
| **Dependencies** | Depend on another module than `point_of_sale` and `portal` |

### ALWAYS Do

| Category       | Required Actions |
|----------------|------------------|
| **Validation** | `ruff check odoo && ruff format --check odoo`, then the module tests (`README.md` → Tests) |
| **Version**    | Bump `version` in `__manifest__.py` (`18.0.x.y.z`) when the module changes: it is not managed by release-please |
| **Server**     | Mirror every API change in the server (`server/`), which serves the same contract from Odoo 12 |
