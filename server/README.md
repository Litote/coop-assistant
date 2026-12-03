# coop-assistant server (Odoo 12 copy)

A small Kotlin/Ktor server that serves the app's API ([`docs/api.md`](../docs/api.md))
from a **copy of an Odoo 12 database restored every night**, for cooperatives that
cannot install the `coop_shopping_api` module. The app works the same with either:
the member types this server's address instead of Odoo's.

```
App ──HTTPS──▶ Caddy ──▶ server 127.0.0.1:8080 ──SELECT──▶ PostgreSQL "odoo_copy" (restored nightly)
                                   │──read──▶ filestore (copied with the dump)
                                   └──R/W───▶ PostgreSQL "coop_app" (device tokens, consents)
```

- The Odoo copy is only read, with a role limited to the tables listed in
  [`deploy/grant-readonly.sql`](deploy/grant-readonly.sql). Device tokens and
  consents live in the server's own database.
- Data is as fresh as the last copy: a password change, a new member or a ticket
  shows the next day.
- While the copy is missing or is not Odoo 12, every route answers `503 SERVICE_UNAVAILABLE`.

## Behaviour specific to this server

| Subject | Rule |
|---|---|
| Who may log in | Odoo users whose partner is a cooperator (`is_member`, set by `coop_membership`) or associated with one (`is_associated_people`); others get `403 NOT_A_MEMBER`. Checked again on every call. |
| Password | `res_users.password`, passlib `pbkdf2-sha512` (Odoo 12's default). Any other format is refused. |
| Login throttling | 5 failures per minute per address, 10 per 10 minutes per login (in memory). |
| `member_number` | `res_partner.barcode_base`. |
| Purchases | The household's: the cooperator and their associated people. Each member's tickets are shared only once that member enabled their own history. A change in who is shared restarts the sync (lines are upserted by id). |
| Names | `ir_translation` in the member's language, else the stored name. |
| `price_incl` | The point of sale's pricelist fixed price for the product, else `list_price`, then Odoo 12's `compute_all` (percent, fixed, division, group taxes; included taxes; `include_base_amount`; per-tax or global rounding). Other pricelist rules are not applied: the server logs a warning at start-up if there are any. |
| Pictures | `image_variant`, else the template's `image`, from the filestore or the database, scaled to 256 px and cached on disk. |
| Product variants | Names do not include the attribute values (the cooperative has no variants). |

## Configuration

| Variable | Meaning |
|---|---|
| `ODOO_DB_URL`, `ODOO_DB_USER`, `ODOO_DB_PASSWORD` | JDBC URL and read-only role of the Odoo copy, e.g. `jdbc:postgresql://localhost/odoo_copy`. |
| `STORE_DB_URL`, `STORE_DB_USER`, `STORE_DB_PASSWORD` | The server's own database (created empty; the server migrates it). |
| `ODOO_FILESTORE_DIR` | Folder holding the copy's filestore (`ab/abcdef…` files). |
| `IMAGE_CACHE_DIR` | Where resized pictures are kept (optional). |
| `SERVER_HOST`, `SERVER_PORT` | Listening address, `127.0.0.1:8080` by default. |
| `TRUSTED_PROXIES` | Peers whose `X-Forwarded-For` is believed, `127.0.0.1,0:0:0:0:0:0:0:1` by default. In Docker, set it to the address Caddy connects from (the bridge gateway), or every member would share the proxy's address in the login throttling. |

## Deployment

On the server that already runs Metabase behind Caddy:

1. **Databases** (as a PostgreSQL superuser):
   ```sql
   CREATE ROLE coop_app_reader LOGIN PASSWORD '…';
   CREATE ROLE coop_app LOGIN PASSWORD '…';
   CREATE DATABASE coop_app OWNER coop_app;
   ```
2. **Nightly copy**: after each backup, run
   `deploy/restore-odoo-copy.sh <backup folder>` (with `ODOO_FILESTORE_DIR` set). It
   loads the dump next to the current copy, grants the read-only role, then swaps the
   two databases and the filestore, so the server never sees a half-loaded copy.
3. **Server**: `./gradlew buildFatJar` builds `build/libs/coop-assistant-server.jar`;
   install it with [`deploy/coop-assistant-server.service`](deploy/coop-assistant-server.service)
   (Java 25), or build the [`Dockerfile`](Dockerfile).
4. **Caddy**: add [`deploy/Caddyfile.example`](deploy/Caddyfile.example)'s block for a
   dedicated name (a DNS record pointing to the server), then `caddy reload`. Check with
   `curl https://appli.macoop.example/.well-known/coop-app.json`.

## Development

```sh
./gradlew test                   # unit tests, and the API against an Odoo 12 fixture (needs Docker)
./gradlew test -PskipIntegration # without Docker
```

The fixture [`src/test/resources/odoo12-fixture.sql`](src/test/resources/odoo12-fixture.sql)
is written by a real Odoo 12: [`odoo12-fixture/make-fixture.sh`](odoo12-fixture/make-fixture.sh)
seeds one (members, households, taxes of every kind, a fixed-price pricelist rule,
tickets, pictures), records the prices Odoo itself computes, and dumps the tables the
server reads.

To check the server against a restored copy of the real database (prints totals and
product prices only, never members' data):

```sh
COPY_DB_URL=jdbc:postgresql://localhost:55432/odoo_copy COPY_DB_USER=odoo COPY_DB_PASSWORD=odoo \
  ./gradlew test -PcopyCheck
```
