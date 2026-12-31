# coop-assistant

[![CI](https://github.com/Litote/coop-assistant/actions/workflows/ci.yml/badge.svg)](https://github.com/Litote/coop-assistant/actions/workflows/ci.yml)
[![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=Litote_coop-assistant&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=Litote_coop-assistant)
[![Coverage](https://sonarcloud.io/api/project_badges/measure?project=Litote_coop-assistant&metric=coverage)](https://sonarcloud.io/summary/new_code?id=Litote_coop-assistant)
[![License: AGPL v3](https://img.shields.io/badge/License-AGPL_v3-blue.svg)](LICENSE)

A free shopping assistant for cooperative supermarkets running Odoo: shopping
list, price tracking and "time to buy again" suggestions computed from a
member's own purchases, and the member's next shifts, points and status when the
cooperative's server gives them: the app then opens on them.

| Path | Content |
|------|---------|
| `odoo/addons/coop_shopping_api/` | Odoo 18 module: a thin, read-mostly API for the app |
| `odoo/seed/` | Development data (members, products, six months of tickets) |
| `server/` | Kotlin/Ktor server serving the same API from a nightly copy of an Odoo 12 database |
| `app/` | Flutter app (mobile + web) |
| `docs/api.md` | API contract, the source of truth for both sides |

Design rule: the module (or the server) only authenticates, filters and returns raw data. Every
computation (suggestions, price history) lives in the app, so it can evolve
without redeploying the module on a cooperative's Odoo.

## Local Odoo 18

```sh
cd odoo
docker compose up -d db
# Create the dev database, then load the development data
docker compose run --rm odoo odoo -d dev -i coop_shopping_api --without-demo=all --stop-after-init
docker compose run --rm -T odoo odoo shell -d dev --no-http < seed/seed.py
docker compose up -d odoo        # http://localhost:8069
```

Seeded members: `alice@example.org`, `bob@example.org`, `chloe@example.org`,
password `coop-password-1` (Odoo administrator: `admin` / `admin`).

Products are shown as organic or local from their Odoo product tags: `Bio` or `Organic`, and
`Local`, whatever the case. The system parameters `coop_shopping_api.organic_tags` and
`coop_shopping_api.local_tags` (comma separated) name other tags, in any installed language.

The price per kilogram or litre comes from the products' weight and volume. Odoo rounds them to
two decimals by default, which is 10 litres for a volume in m³; the module leaves out the values
this may change by more than 2 %. Set the decimal accuracy (Settings > Technical) of `Volume` to 6
and of `Stock Weight` to 3, **then** enter the volumes and small weights: those entered before
stay rounded.

## Tests

From the repository root, `./gradlew check` runs the server and app checks (see
[`CONTRIBUTING.md`](CONTRIBUTING.md#building-and-testing)). The Odoo module's tests:

```sh
cd odoo
docker compose run --rm odoo odoo -d test_coop -i coop_shopping_api \
  --test-enable --test-tags /coop_shopping_api --stop-after-init
```

## App

```sh
cd app
flutter pub get
dart run build_runner build   # regenerates the drift code after a schema change
flutter test
flutter run -d chrome         # then enter http://localhost:8069 as the cooperative's address
```

On the web, each screen has its own address, such as `https://coop.example/#/products/42`: a
product's page copies it, to share it with another member. Whoever opens it signs in first.

`flutter test` skips the end-to-end check against a real Odoo; run it against
the seeded local instance with:

```sh
COOP_ODOO_URL=http://localhost:8069 flutter test test/integration
```

The Flutter version is pinned in `app/.flutter-version`. On an Android emulator
the local Odoo is at `http://10.0.2.2:8069`.

## Licence

GNU AGPL version 3, with an additional permission (section 7) allowing
distribution through app stores: see [`LICENSE`](LICENSE) and
[`LICENSE-EXCEPTION.md`](LICENSE-EXCEPTION.md). Contributions are accepted under
the same terms with a DCO sign-off — see [`CONTRIBUTING.md`](CONTRIBUTING.md).
