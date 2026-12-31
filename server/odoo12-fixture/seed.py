"""Test data for the Ktor server, written by a real Odoo 12.

Run inside ``odoo shell`` (see make-fixture.sh). Besides members, products and
tickets, it records what Odoo itself says, for the tests to compare against:

- ``fixture_expected_price``: the public price of each product, taxes included,
  computed by Odoo (pricelist, then ``compute_all``);
- ``fixture_meta``: the moment the fixture was made, which the tests use as
  "now" so that the 24-month purchase window does not drift.
"""
# ruff: noqa: F821 - ``env`` is provided by odoo shell

import base64
import struct
import zlib
from datetime import timedelta

from odoo import fields

PASSWORD = "coop-password-1"


def png(width, height, rgb):
    """A plain PNG of one colour, base64-encoded."""

    def chunk(kind, data):
        body = kind + data
        return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body))

    rows = (b"\x00" + bytes(rgb) * width) * height
    data = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0))
    return base64.b64encode(data + chunk(b"IDAT", zlib.compress(rows)) + chunk(b"IEND", b""))


now = fields.Datetime.now().replace(microsecond=0)
company = env.ref("base.main_company")
eur = env.ref("base.EUR")
eur.active = True
company.write({"name": "Ma Coop (test)", "currency_id": eur.id})
# Product pictures go to the database, so that the fixture carries them.
env["ir.config_parameter"].set_param("ir_attachment.location", "db")

# --- Taxes -------------------------------------------------------------------
Tax = env["account.tax"]


def tax(name, amount, amount_type="percent", price_include=False, include_base_amount=False, sequence=1, **extra):
    return Tax.create(
        {
            "name": name,
            "amount": amount,
            "amount_type": amount_type,
            "price_include": price_include,
            "include_base_amount": include_base_amount,
            "sequence": sequence,
            "type_tax_use": "sale",
            "company_id": company.id,
            **extra,
        }
    )


vat_5_5_incl = tax("TVA 5,5 % TTC", 5.5, price_include=True)
vat_20 = tax("TVA 20 %", 20.0, sequence=2)
deposit = tax("Consigne", 0.10, amount_type="fixed", include_base_amount=True, sequence=1)
vat_10 = tax("TVA 10 %", 10.0, sequence=2)
eco = tax("Éco-contribution", 0.05, amount_type="fixed", sequence=3)
wine_group = tax("Vin", 0.0, amount_type="group", children_tax_ids=[(6, 0, [vat_10.id, eco.id])])
division = tax("Taxe division 10 %", 10.0, amount_type="division")
archived_tax = tax("Ancienne taxe", 50.0)
archived_tax.active = False

# --- Catalogue ---------------------------------------------------------------
kg = env.ref("uom.product_uom_kgm")
grocery = env["pos.category"].create({"name": "Grocery"})
grocery.with_context(lang="fr_FR").name = "Épicerie"
fresh = env["pos.category"].create({"name": "Fresh"})
fresh.with_context(lang="fr_FR").name = "Frais"
household = env["product.category"].create({"name": "Household"})

# english name, french name, barcode, list price, taxes, extra values
CATALOGUE = [
    ("Ground coffee 250g", "Café moulu 250g", "3760000000017", 4.90, vat_5_5_incl, {"pos_categ_id": grocery.id}),
    ("Milk 1L", "Lait demi-écrémé 1L", "3760000000031", 1.25, vat_5_5_incl, {"pos_categ_id": fresh.id}),
    ("Washing liquid 2L", "Lessive liquide 2L", "3760000000086", 7.00, vat_20, {"categ_id": household.id}),
    ("Carrots", "Carottes", None, 2.40, vat_5_5_incl, {"uom_id": kg.id, "uom_po_id": kg.id, "pos_categ_id": fresh.id}),
    ("Sparkling water 1L", "Eau gazeuse 1L", "3760000000123", 0.50, deposit | vat_20, {}),
    ("Red wine 75cl", "Vin rouge 75cl", "3760000000130", 8.00, wine_group, {}),
    ("Soap", "Savon", "3760000000147", 2.70, division, {"categ_id": household.id}),
    ("Honey 500g", "Miel 500g", "3760000000154", 7.00, vat_5_5_incl, {"pos_categ_id": grocery.id}),
    ("Old recipe jam", "Confiture ancienne recette", "3760000000161", 3.00, vat_5_5_incl | archived_tax, {}),
    ("Withdrawn from the till", "Retiré de la caisse", "3760000000178", 1.00, vat_5_5_incl, {"available_in_pos": False}),
    ("Archived product", "Produit archivé", "3760000000185", 1.00, vat_5_5_incl, {"active": False}),
    ("Not for sale", "Pas en vente", "3760000000192", 1.00, vat_5_5_incl, {"sale_ok": False}),
]
labels = {
    name: env["product.label"].create({"name": name, "code": name, "active": active})
    for name, active in [("EuroLogo_small", True), ("EuroLogo", False), ("Local_small", True), ("chaudronLogo", True)]
}
gram, litre = env.ref("uom.product_uom_gram"), env.ref("uom.product_uom_litre")
# english name: labels, extra values. A label archived in Odoo stays on its products.
DETAILS = {
    "Ground coffee 250g": (["EuroLogo_small", "chaudronLogo"], {"weight": 0.25, "weight_uom_id": kg.id}),
    "Milk 1L": (["EuroLogo", "Local_small"], {"volume": 1.0, "volume_uom_id": litre.id}),
    "Honey 500g": (["Local_small"], {"weight": 500, "weight_uom_id": gram.id}),
    "Soap": (["chaudronLogo"], {}),
}
products = {}
for english, french, barcode, price, taxes, extra in CATALOGUE:
    values = {
        "name": english,
        "barcode": barcode,
        "list_price": price,
        "available_in_pos": True,
        "sale_ok": True,
        "taxes_id": [(6, 0, taxes.ids)],
        **extra,
    }
    product = env["product.product"].with_context(active_test=False).create(values)
    product.product_tmpl_id.with_context(lang="fr_FR").name = french
    products[english] = product
    label_names, details = DETAILS.get(english, ([], {}))
    product.product_tmpl_id.write({"label_ids": [(6, 0, [labels[name].id for name in label_names])], **details})
products["Ground coffee 250g"].image = png(600, 400, (111, 78, 55))
products["Milk 1L"].image = png(40, 40, (240, 240, 240))

# Stock: the milk in two internal locations, more jam sold than counted, no honey left.
# The other products are not tracked.
stock = env.ref("stock.stock_location_stock")
backroom = env["stock.location"].create({"name": "Backroom", "location_id": stock.id, "usage": "internal"})
for name in ("Milk 1L", "Old recipe jam", "Honey 500g"):
    products[name].type = "product"
for name, location, quantity in [
    ("Milk 1L", stock, 10),
    ("Milk 1L", backroom, 2.5),
    ("Milk 1L", env.ref("stock.stock_location_customers"), 40),
    ("Old recipe jam", stock, -3),
]:
    env["stock.quant"]._update_available_quantity(products[name], location, quantity)

# The point of sale's pricelist sells the honey at a fixed price.
config = env.ref("point_of_sale.pos_config_main")
pricelist = config.pricelist_id
env["product.pricelist.item"].create(
    {
        "pricelist_id": pricelist.id,
        "applied_on": "1_product",
        "product_tmpl_id": products["Honey 500g"].product_tmpl_id.id,
        "compute_price": "fixed",
        "fixed_price": 6.50,
    }
)

# --- Members -----------------------------------------------------------------
portal = env.ref("base.group_portal")


def user(name, login, active=True, **partner_values):
    created = (
        env["res.users"]
        .with_context(no_reset_password=True)
        .create({"name": name, "login": login, "password": PASSWORD, "groups_id": [(6, 0, [portal.id])]})
    )
    created.partner_id.write({"lang": "fr_FR", **partner_values})
    if not active:
        created.active = False
    return created


alice = user("Alice", "alice@example.org", is_member=True, barcode_base=1001)
arthur = user(
    "Arthur", "arthur@example.org", is_associated_people=True, barcode_base=1002, parent_id=alice.partner_id.id
)
bob = user("Bob", "bob@example.org", is_member=True, barcode_base=1003)
dan = user("Dan", "dan@example.org", barcode_base=1004)
eve = user("Eve", "eve@example.org", active=False, is_member=True, barcode_base=1005)
# Associated with Bob, without an account of her own.
zoe = env["res.partner"].create(
    {"name": "Zoé", "parent_id": bob.partner_id.id, "is_associated_people": True, "barcode_base": 1006}
)

# --- Tickets -----------------------------------------------------------------
session = env["pos.session"].create({"config_id": config.id, "user_id": env.uid})


def ticket(partner, days_ago, lines, state="paid"):
    """``lines``: ``(english product name, qty)``, at the product's current price."""
    order_lines = []
    total = tax_total = 0.0
    for name, qty in lines:
        product = products[name]
        price = pricelist.get_product_price(product, abs(qty), partner)
        amounts = product.taxes_id.filtered("active").compute_all(price, eur, qty, product, partner)
        order_lines.append(
            (
                0,
                0,
                {
                    "product_id": product.id,
                    "qty": qty,
                    "price_unit": price,
                    "price_subtotal": amounts["total_excluded"],
                    "price_subtotal_incl": amounts["total_included"],
                    "tax_ids": [(6, 0, product.taxes_id.filtered("active").ids)],
                },
            )
        )
        total += amounts["total_included"]
        tax_total += amounts["total_included"] - amounts["total_excluded"]
    return env["pos.order"].create(
        {
            "session_id": session.id,
            "partner_id": partner.id,
            "pricelist_id": pricelist.id,
            "date_order": now - timedelta(days=days_ago),
            "state": state,
            "amount_tax": tax_total,
            "amount_total": total,
            "amount_paid": total,
            "amount_return": 0.0,
            "lines": order_lines,
        }
    )


ticket(alice.partner_id, 30, [("Ground coffee 250g", 1), ("Milk 1L", 2), ("Carrots", 0.75)])
ticket(alice.partner_id, 20, [("Milk 1L", 2), ("Honey 500g", 1)])
ticket(alice.partner_id, 10, [("Ground coffee 250g", 1), ("Milk 1L", 2), ("Sparkling water 1L", 6)])
ticket(alice.partner_id, 5, [("Milk 1L", -1)])  # a return
ticket(alice.partner_id, 3, [("Red wine 75cl", 1)], state="draft")
ticket(alice.partner_id, 2, [("Soap", 1)], state="cancel")
ticket(alice.partner_id, 2000, [("Ground coffee 250g", 1)])  # beyond the 60-month window
ticket(arthur.partner_id, 15, [("Soap", 2), ("Washing liquid 2L", 1)])
ticket(arthur.partner_id, 4, [("Red wine 75cl", 1)], state="done")
ticket(bob.partner_id, 12, [("Carrots", 1.2)])
ticket(zoe, 8, [("Honey 500g", 2)])
ticket(dan.partner_id, 6, [("Milk 1L", 1)])
for day in range(1, 8):  # enough for a few pages with a small page size
    ticket(bob.partner_id, 40 + day, [("Washing liquid 2L", 1)])


# --- Shifts ------------------------------------------------------------------
def shift(name, days, state="draft"):
    start = now + timedelta(days=days)
    return env["shift.shift"].create(
        {"name": name, "date_begin": start, "date_end": start + timedelta(hours=3), "state": state}
    )


def register(member, on, state="open", exchange_state="draft", is_technical=False):
    env["shift.registration"].create(
        {
            "partner_id": member.partner_id.id,
            "shift_id": on.id,
            "state": state,
            "exchange_state": exchange_state,
            "is_technical": is_technical,
        }
    )


# Alice, in a regular team: one shift to catch up, before the alert ends.
alice.partner_id.write(
    {
        "cooperative_state": "alert",
        "shift_type": "standard",
        "final_standard_point": -1,
        "final_ftop_point": 2,
        "date_alert_stop": now.date() + timedelta(days=20),
    }
)
register(alice, shift("ALun-past", -28, state="done"), state="done")
register(alice, shift("BLun-now", -0.05, state="confirm"))  # began an hour before the fixture
register(alice, shift("DLun-next", 56))
register(alice, shift("CLun-offered", 28), state="waiting", exchange_state="in_progress")
register(alice, shift("AMar-leave", 35), state="waiting")
register(alice, shift("AMer-cancelled", 36), state="cancel")
register(alice, shift("AJeu-replaced", 37), state="replaced", exchange_state="replaced")
register(alice, shift("AVen-closed", 38, state="cancel"))
# Bob, in the flying team, on leave: only the shift he registered for himself.
bob.partner_id.write({"cooperative_state": "vacation", "shift_type": "ftop", "final_ftop_point": 3})
register(bob, shift("Flying team", 14), is_technical=True)
register(bob, shift("BSam-extra", 7), state="draft")

# --- What Odoo says ----------------------------------------------------------
env.cr.execute("CREATE TABLE fixture_meta (generated_at timestamp NOT NULL)")
env.cr.execute("INSERT INTO fixture_meta VALUES (%s)", [now])
env.cr.execute("CREATE TABLE fixture_expected_price (product_id integer PRIMARY KEY, price_incl numeric NOT NULL)")
for product in products.values():
    price = pricelist.get_product_price(product, 1, alice.partner_id)
    taxes = product.taxes_id.filtered(lambda t: t.company_id == company and t.active)
    included = taxes.compute_all(price, product=product)["total_included"]
    env.cr.execute("INSERT INTO fixture_expected_price VALUES (%s, %s)", [product.id, included])
env.cr.commit()
print("Fixture seeded.")
