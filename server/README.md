# coop-assistant server (Odoo 12 copy)

A small Kotlin/Ktor server that serves the app's API ([`docs/api.md`](../docs/api.md))
from a **copy of an Odoo 12 database restored every night**, for cooperatives that
cannot install the `coop_shopping_api` module. The app works the same with either:
the member picks the cooperative in the app's list, or types this server's address instead of Odoo's.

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
| Who may log in | Odoo users whose partner is a cooperator (`is_member`, set by `coop_membership`) or associated with one (`is_associated_people`); others get `403 NOT_A_MEMBER`. Checked again on every call. A token works only as long as the password it was issued for: once a copy carries another hash, every device must log in again. |
| Password | `res_users.password`, passlib `pbkdf2-sha512` (Odoo 12's default). Any other format is refused. |
| Login throttling | 5 failures per minute per address, 10 per 10 minutes per login (in memory); wrong codes count too. At most 3 codes are sent per account in 15 minutes, those cancelled by 5 wrong attempts included. |
| Code by email | With `SMTP_HOST` set, the password is followed by a 6-digit code sent to the partner's `email`, else to the login when it is an address (feature `email_code`, see `docs/api.md`). The address is the copy's: a change shows the next day. |
| Request size | A body over 16 KiB is refused with `413 PAYLOAD_TOO_LARGE`. |
| `member_number` | `res_partner.barcode_base`. |
| Purchases | The household's: the cooperator and their associated people. Each member's tickets are shared only once that member enabled their own history. A change in who is shared restarts the sync (lines are upserted by id). |
| Shifts | Feature `shifts`, listed when the copy has `coop_shift`'s tables and the role may read them. The member's own only: registrations `open`, `draft` or `replacing`, and `waiting` ones offered for exchange; other `waiting` ones are covered by a leave and left out. Points are `final_standard_point` and `final_ftop_point`. The leave tables are not granted, and `vacation` and `exempted` are served alike. |
| Names | `ir_translation` in the member's language, else the stored name. |
| `price_incl` | The point of sale's pricelist fixed price for the product, else `list_price`, then Odoo 12's `compute_all` (percent, fixed, division, group taxes; included taxes; `include_base_amount`; per-tax or global rounding). Other pricelist rules are not applied: the server logs a warning at start-up if there are any. |
| `labels` | `product_label` (module `coop_default_pricetag`), by name: `ORGANIC_LABELS` and `LOCAL_LABELS`. A label archived in Odoo still counts on the products that carry it. If the role may not read the label tables, a warning is logged and no label is served. |
| `weight`, `volume` | The template's, converted to kilograms and litres from `weight_uom_id` and `volume_uom_id` (module `product_logistics_uom`; kilograms and litres when unset). Neither is served without that module. |
| `last_sale`, `stock` | The latest paid ticket with a positive quantity, whoever bought; the sum of `stock_quant` over the internal locations, for products of type `product`. If the role may not read `stock_quant` and `stock_location`, `stock` is `null`; once granted, the catalogue is served again with it. Both are as of the last copy. |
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
| `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASSWORD`, `MAIL_FROM` | Mailbox sending the login codes (port 465: SSL, other ports: STARTTLS; `MAIL_FROM` defaults to `SMTP_USER`). Unset: no code, the password alone gives a token. |
| `ORGANIC_LABELS`, `LOCAL_LABELS` | Names of the Odoo product labels that mean organic, and local: comma separated, whatever the case. By default `Eurofeuille,EurofeuilleLogo,EuroLogo,EuroLogo_small` and `Local,Local_small`. |
| `TRUSTED_PROXIES` | Peers whose `X-Forwarded-For` is believed, `127.0.0.1,0:0:0:0:0:0:0:1` by default. In Docker, set it to the address Caddy connects from (the bridge gateway), or every member would share the proxy's address in the login throttling. |

## Deployment

When an upgrade reads new tables, run `deploy/grant-readonly.sql` again on the current copy
(`restore-odoo-copy.sh` does it at each restore).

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
3. **Server**: `./gradlew :server:buildFatJar` (from the repository root) builds
   `server/build/libs/coop-assistant-server.jar`; install it with
   [`deploy/coop-assistant-server.service`](deploy/coop-assistant-server.service) (Java 25).
   Or run the Docker image: `./gradlew :server:installDist`, then `docker build server`
   (a jlink runtime on Alpine, which only packages `build/install/coop-assistant-server`).
4. **Caddy**: add [`deploy/Caddyfile.example`](deploy/Caddyfile.example)'s block for a
   dedicated name (a DNS record pointing to the server), then `caddy reload`. Check with
   `curl https://appli.macoop.example/.well-known/coop-app.json`.

### With Docker, next to the web app

CI publishes `ghcr.io/litote/coop-assistant-server` and `ghcr.io/litote/coop-assistant-web`
(the Flutter web app, served by Caddy on port 8080) on every push to `main`, tagged `latest`
and `sha-<commit>`, and on every release, tagged `X.Y.Z` and `X.Y`. Both images are built for
linux/amd64 and linux/arm64. [`deploy/docker-compose.example.yml`](deploy/docker-compose.example.yml)
and its [`.env.example`](deploy/.env.example) run them with health checks. One name can serve both: the front Caddy sends `/coop_app/*` and
`/.well-known/coop-app.json` to the server and everything else to the web app, which then
offers its own address as the cooperative's.

```
assistant.macoop.example {
	@api path /coop_app/* /.well-known/coop-app.json
	handle @api {
		reverse_proxy coop-assistant-server:8080
	}
	handle {
		reverse_proxy coop-assistant-web:8080
	}
}
```

`TRUSTED_PROXIES` compares exact addresses: give the front Caddy a fixed address on the
Docker network it shares with the server (`ipv4_address`), and put that address there.
The image's picture cache is `/var/cache/coop-assistant` (mount a volume); mount the
filestore read-only and set `ODOO_FILESTORE_DIR`.

## Development

```sh
./gradlew test                   # unit tests, and the API against an Odoo 12 fixture (needs Docker)
./gradlew test -PskipIntegration # without Docker
```

The fixture [`src/test/resources/odoo12-fixture.sql`](src/test/resources/odoo12-fixture.sql)
is written by a real Odoo 12: [`odoo12-fixture/make-fixture.sh`](odoo12-fixture/make-fixture.sh)
seeds one (members, households, taxes of every kind, a fixed-price pricelist rule,
labels, tickets, pictures), records the prices Odoo itself computes, and dumps the tables the
server reads.

To check the server against a restored copy of the real database (prints totals and
product prices only, never members' data):

```sh
COPY_DB_URL=jdbc:postgresql://localhost:55432/odoo_copy COPY_DB_USER=odoo COPY_DB_PASSWORD=odoo \
  ./gradlew test -PcopyCheck
```
