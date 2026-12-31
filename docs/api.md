# API contract — `coop_shopping_api` (version 1)

All bodies are JSON. Errors are `{"error": {"code", "message"}}`.
Every route answers CORS requests from any origin; the API never uses cookies.

Two implementations serve this contract:

- the Odoo 18 module `coop_shopping_api` (`odoo/addons/`), inside Odoo;
- the server in `server/`, which reads a nightly copy of an Odoo 12 database. Its
  specific rules (who may log in, households, prices) are in `server/README.md`.

Either may answer `503 SERVICE_UNAVAILABLE` while its data cannot be read (the
server's copy being restored); the app should retry later.

The server answers `413 PAYLOAD_TOO_LARGE` to a body over 16 KiB; the Odoo module leaves
the limit to Odoo.

## Discovery

`GET /.well-known/coop-app.json` (public)

```json
{"name": "Ma Coop", "api_version": 1, "api_base": "/coop_app/v1",
 "module_version": "18.0.1.1.0", "features": ["purchases", "products"]}
```

The app must tolerate a module older than itself: it only uses what `features` lists.

`server_commit` (server only): the short SHA of the commit the server was built from,
`null` for a local build. `module_version` is then the server's release version.

## Authentication

`POST /coop_app/v1/login` — `{"login", "password", "device_name"?}` → `{"token"}`

- The token is an Odoo API key of scope `coop_app`, valid 365 days, one per device.
  It cannot be used on any other Odoo interface.
- Changing the account's password revokes all its tokens (`401 UNAUTHORIZED`): at once with the
  Odoo module, once the next copy is loaded with the server.
- `401 INVALID_CREDENTIALS` (Odoo's login cooldown applies), `400 INVALID_PAYLOAD`,
  `403 MFA_NOT_SUPPORTED` for accounts with two-factor authentication.
- `403 NOT_A_MEMBER` (server only): the account is not a cooperator's, nor
  associated with one. A token whose account stops qualifying gets `401 UNAUTHORIZED`.

### Code sent by email (server only, feature `email_code`)

When the server is configured to send emails, a correct password does not give a
token: a 6-digit code is sent to the member's email address in Odoo, and the
answer is

```json
{"code_required": true, "challenge": "…", "email": "a•••@example.org"}
```

`POST /coop_app/v1/login/verify` — `{"challenge", "code"}` → `{"token"}`

- The code is valid 10 minutes and for one token only.
- `401 INVALID_CODE`: wrong code. After 5 wrong codes, or once expired, `401 CODE_EXPIRED`:
  log in again to receive a new code.
- A code cancelled by wrong attempts still counts among those sent.
- On `/login`: `403 NO_EMAIL` when the account has no email address,
  `429 TOO_MANY_CODES` after 3 codes in 15 minutes for one account,
  `503 MAIL_UNAVAILABLE` when the email could not be sent.

The app must accept either answer from `/login`: the Odoo module always returns `{"token"}`.

Every other route requires `Authorization: Bearer <token>`; otherwise
`401 UNAUTHORIZED`. A session cookie alone is never accepted.

`POST /coop_app/v1/logout` revokes the token used for the call.

## Member

`GET /coop_app/v1/me` → `{"name", "member_number", "purchase_history_consent"}`

`POST /coop_app/v1/me/consent` — `{"purchase_history": true|false}` → same body as `/me`.

## Catalogue

`GET /coop_app/v1/products?cursor=` — the products sold at the till (no consent needed).

```json
{"products": [{"id": 2, "name": "Café moulu 250g", "barcode": "3760000000017",
               "category": "Épicerie", "uom": "Units", "price_incl": 4.9,
               "has_image": true, "active": true,
               "labels": ["organic"], "weight": 0.25, "volume": null,
               "created": "2024-02-28", "last_sale": "2026-11-28", "stock": 12.0}],
 "next_cursor": "…", "has_more": false}
```

- `price_incl` is the public price of one `uom`, taxes included. `category` is
  the point-of-sale category, else the internal one.
- `labels`: `organic`, `local`, or both; empty for neither. A client ignores the
  values it does not know. The Odoo module takes them from the product tags, the
  server from the cooperative's product labels (see the READMEs).
- `weight` (kilograms) and `volume` (litres) are those of one `uom`, `null` when the
  cooperative did not fill them in or when they are not precise enough. The app computes the price per kilogram or litre.
- `created`: the day (UTC) the product was created in Odoo.
- `last_sale`: the day (UTC) the shop last sold the product, to anyone; `null` when it
  never did. Only paid tickets count, and returns do not. It says nothing of the buyer.
- `stock`: the quantity on hand in the shop's internal locations, in `uom`, as Odoo
  counts it: it may be wrong, even negative. `null` when Odoo does not track the
  product's stock, or when the server may not read it.
- `labels`, `weight` and `volume` were added after `has_image`, then `created`,
  `last_sale` and `stock`: a client must accept products without them.
- A first sync (no cursor) lists the catalogue. Later syncs serve what changed, a sale
  or a stock move included;
  a product that left the catalogue (archived, withdrawn from the till) comes
  with `"active": false`: drop it.
- Same paging and cursor rules as purchases; products may be served again.
- When the labels served change (one is created, renamed or configured otherwise), a
  cursor computed before starts over and every product is served again, the inactive
  ones included. The same goes for purchases.
- Known limit: renaming a category, changing a tax rate or changing a label's products
  from the label itself (not from the product) does not re-serve the products concerned.
  Labelling a product does not re-serve its purchase lines: prefer the labels of the
  catalogue, and those of the line for a product no longer in it.

`GET /coop_app/v1/products/{id}/image` — the picture (256 px) of a catalogue
product with `has_image`; `404 NOT_FOUND` otherwise. Send the token as for any
other call.

## Purchases

`GET /coop_app/v1/purchases?cursor=` — the member's own point-of-sale lines.

```json
{"lines": [{"id": 1, "order_id": 1, "date": "2026-05-14 17:30:00",
            "order_ref": "Commande 00012-003-0004", "buyer": "Alice Martin",
            "product_id": 2, "product_name": "Café moulu 250g",
            "barcode": "3760000000017", "uom": "Units", "qty": 1.0, "total_incl": 4.5,
            "category": "Épicerie", "labels": ["organic"]}],
 "next_cursor": "…", "has_more": false}
```

- `403 CONSENT_REQUIRED` until the member enabled the purchase history.
- With the server, the lines are the household's (a cooperator and their associated
  people), each member's only once that member enabled their own history.
- Paid tickets of the last 60 months (five years). `date` is UTC. A cursor
  computed for another window (the window was 24 months before) starts the
  history over, so clients get the older tickets without doing anything.
- `order_ref` is the ticket's reference as printed by the till, `buyer` the name of
  the ticket's customer (another member of the household with the server). Both
  were added after the first release: a client must accept lines without them.
- `category` is the product's, as `/products` gives it (the till's category, else
  the product category), served even for a product no longer sold. Added after
  `order_ref`: a client must accept lines without it. Returns are lines with a
  negative `qty`. Unit price paid = `total_incl / qty`.
- `labels` are the product's current ones, as `/products` gives them, whatever they
  were on the day of the purchase. Added after `category`: a client must accept lines
  without it.
- Paging: call again with `next_cursor` while `has_more`. Keep the last
  `next_cursor` and send it on the next sync to get only what changed.
- Cursors are opaque. **A line may be served again** (its ticket changed, or
  it is recent: final cursors stay five minutes behind the server clock so that
  a write committed late is never missed): upsert by `id`.
- `400 INVALID_CURSOR`.

## Ranking

`GET /coop_app/v1/purchases/ranking` — feature `ranking`, served by the server only
(not the Odoo module): where the member's household stood each month among every
household that shopped that month.

```json
{"months": [{"month": "2026-11", "households": 284, "amount_rank": 42, "orders_rank": 17}],
 "last_year": {"households": 812, "amount_rank": 120, "orders_rank": 95}}
```

- `amount_rank` ranks by amount paid, `orders_rank` by number of tickets; 1 is the
  most, households level with each other share a rank.
- A household is a cooperator and their associated people, all their tickets
  counted. Every household that shopped is ranked, consenting or not; only the
  caller's ranks and the number of households leave.
- Months of the last 60, in the cooperative's time zone, in which the household
  shopped; a month with fewer than 20 households is left out.
- `last_year`: the same over the last twelve months, rolling; `null` when the
  household did not shop then or fewer than 20 households did. Added after
  `months`: a client must accept a body without it.
- `403 CONSENT_REQUIRED` until the member enabled the purchase history.

## Shifts

`GET /coop_app/v1/me/shifts` — feature `shifts`, served by the server only (not the
Odoo module): the member's upcoming shifts, their points and their status. Read only:
exchanges are made on the cooperative's site. No consent needed: nothing here comes
from the purchases.

```json
{"updated_at": "2026-12-01 20:54:39", "status": "alert", "status_until": "2027-01-12",
 "points": {"team": -1, "advance": 2},
 "shifts": [{"id": 12, "name": "CLun-14h15", "start": "2026-12-28 13:15:00",
             "end": "2026-12-28 16:15:00", "exchange_pending": false}]}
```

- `updated_at` (UTC): the last change known to the nightly copy, up to ten minutes late
  after a new copy. Anything done since,
  such as an exchange, is not in the answer: show it to the member.
- `shifts`: the shifts not over yet that the member is expected at, soonest first;
  `start` and `end` are UTC. `exchange_pending`: the member offered the shift for
  exchange and nobody took it yet, so they are still expected.
- `points.team`: the counter of a member with a regular team, 0 when up to date and
  negative with shifts to catch up; `null` for a member of the flying team.
  `points.advance`: the points of the extra (or flying team) shifts. `points` is `null`
  for who has no team, such as an associated person.
- `status`: `up_to_date`, `alert` (shifts to catch up), `delay` (extra time to catch
  up), `suspended`, `unsubscribed`, `contact_office` (blocked or unpaid),
  `no_shift_due`, or `null` when unknown. A client must accept values it does not know.
- `status_until`: the day an `alert` or a `delay` ends in a suspension; else `null`.
- Leaves are never served, nor their reasons: a member on leave and an exempted one
  both get `no_shift_due`, and the shifts a leave covers are left out without a word.
- `404 NOT_FOUND` when the feature is not listed: the cooperative does not manage
  shifts in Odoo, or the server was not granted access to them.
