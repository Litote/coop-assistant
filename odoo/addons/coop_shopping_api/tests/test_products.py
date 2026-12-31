from unittest.mock import patch

from odoo.tests import tagged

from ..controllers import main
from .common import API, CoopApiCase, create_pos_order, open_pos_session, touch

# A 1x1 PNG.
PIXEL = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg=="


@tagged("post_install", "-at_install")
class TestProducts(CoopApiCase):
    @classmethod
    def setUpClass(cls):
        super().setUpClass()
        cls.category = cls.env["product.category"].create({"name": "Épicerie"})
        cls.coffee = cls.env["product.product"].create(
            {
                "name": "Coffee 250g",
                "default_code": "B63",
                "barcode": "3760000000017",
                "available_in_pos": True,
                "list_price": 4.5,
                "standard_price": 3.0,
                "taxes_id": False,
                "categ_id": cls.category.id,
                "image_1920": PIXEL,
                "weight": 0.25,
            }
        )
        cls.carrots = cls.env["product.product"].create(
            {
                "name": "Carrots",
                "available_in_pos": True,
                "list_price": 2.4,
                "taxes_id": False,
                "categ_id": cls.category.id,
                "uom_id": cls.env.ref("uom.product_uom_kgm").id,
                "uom_po_id": cls.env.ref("uom.product_uom_kgm").id,
            }
        )
        cls.backoffice = cls.env["product.product"].create(
            {"name": "Not sold at the till", "available_in_pos": False, "image_1920": PIXEL}
        )
        cls._age_products()

    @classmethod
    def _age_products(cls):
        """Make everything written so far older than what a test changes next."""
        cls.env.flush_all()
        for table in ("product_product", "product_template"):
            cls.env.cr.execute(f"UPDATE {table} SET write_date = write_date - interval '1 hour'")  # pylint: disable=sql-injection
        cls.env.invalidate_all()

    def setUp(self):
        super().setUp()
        self.token = self.login("alice@example.org", "alice-password-1")

    def products(self, cursor=None):
        response = self.get(f"{API}/products" + (f"?cursor={cursor}" if cursor else ""), self.token)
        self.assertEqual(response.status_code, 200, response.text)
        return response.json()

    def all_products(self):
        """Every product served from a first sync on, and the final cursor.

        The database may hold other products (demo data): tests look at their own.
        """
        products, cursor = [], None
        while True:
            body = self.products(cursor)
            products += body["products"]
            cursor = body["next_cursor"]
            if not body["has_more"]:
                return products, cursor

    def test_catalogue_requires_a_token_but_no_consent(self):
        self.assertEqual(self.get(f"{API}/products").status_code, 401)
        self.assertFalse(self.alice.partner_id.coop_app_purchase_consent)
        self.products()

    def test_catalogue_lists_the_products_sold_at_the_till(self):
        products, _cursor = self.all_products()
        served = {product["id"] for product in products}
        self.assertLessEqual({self.coffee.id, self.carrots.id}, served)
        self.assertNotIn(self.backoffice.id, served)
        coffee = next(product for product in products if product["id"] == self.coffee.id)
        self.assertEqual(
            coffee,
            {
                "id": self.coffee.id,
                "name": "Coffee 250g",
                "barcode": "3760000000017",
                "category": "Épicerie",
                "uom": self.coffee.uom_id.name,
                "price_incl": 4.5,
                "has_image": True,
                "active": True,
                "labels": [],
                "weight": 0.25,
                "volume": None,
                "created": self.coffee.create_date.date().isoformat(),
                "last_sale": None,
                "stock": None,
            },
        )
        carrots = next(product for product in products if product["id"] == self.carrots.id)
        self.assertEqual((carrots["uom"], carrots["barcode"], carrots["has_image"]), ("kg", None, False))

    def test_point_of_sale_category_takes_precedence(self):
        self.coffee.pos_categ_ids = self.env["pos.category"].create({"name": "Petit-déjeuner"})
        coffee = next(product for product in self.all_products()[0] if product["id"] == self.coffee.id)
        self.assertEqual(coffee["category"], "Petit-déjeuner")

    def served(self, product, cursor=None):
        products = self.products(cursor)["products"] if cursor else self.all_products()[0]
        return next(served for served in products if served["id"] == product.id)

    def test_labels_come_from_the_product_tags(self):
        tags = self.env["product.tag"].create([{"name": "Local"}, {"name": "bio"}, {"name": "Promo"}])
        self.coffee.product_tag_ids = tags
        self.assertEqual(self.served(self.coffee)["labels"], ["organic", "local"])
        self.assertEqual(self.served(self.carrots)["labels"], [])
        self.env["ir.config_parameter"].set_param("coop_shopping_api.local_tags", "Promo")
        self.coffee.product_tag_ids = tags[2]
        self.assertEqual(self.served(self.coffee)["labels"], ["local"])

    def test_a_cursor_computed_for_other_labels_starts_over(self):
        _products, cursor = self.all_products()
        self.assertEqual(self.products(cursor)["products"], [])
        self.env["ir.config_parameter"].set_param("coop_shopping_api.local_tags", "Coffee shop")
        self.coffee.product_tag_ids = self.env["product.tag"].create({"name": "Coffee shop"})
        self.assertEqual(self.served(self.coffee, cursor)["labels"], ["local"])

    def test_labels_do_not_depend_on_the_member_language(self):
        self.env["res.lang"]._activate_lang("fr_FR")
        tag = self.env["product.tag"].create({"name": "Local"})
        tag.with_context(lang="fr_FR").name = "Producteur du coin"
        self.coffee.product_tag_ids = tag
        served = {}
        for lang in ("en_US", "fr_FR"):
            self.alice.lang = lang
            _products, cursor = self.all_products()
            served[lang] = (self.served(self.coffee)["labels"], cursor)
        self.assertEqual(served["en_US"][0], ["local"])
        self.assertEqual(served["fr_FR"][0], ["local"])
        # Nor does a change of language start the sync over.
        self.assertEqual(self.products(served["en_US"][1])["products"], [])
        # The name in the member's language counts as well.
        self.env["ir.config_parameter"].set_param("coop_shopping_api.local_tags", "Producteur du coin")
        self.alice.lang = "en_US"
        self.assertEqual(self.served(self.coffee)["labels"], ["local"])

    def set_digits(self, usage, digits):
        self.env["decimal.precision"].search([("name", "=", usage)]).digits = digits

    def test_volume_is_served_in_litres(self):
        self.set_digits("Volume", 6)
        self.coffee.volume = 0.00075  # m³
        self.assertEqual(self.served(self.coffee)["volume"], 0.75)

    def test_a_size_odoo_rounded_too_much_is_not_served(self):
        self.set_digits("Volume", 2)
        self.set_digits("Stock Weight", 2)
        self.coffee.write({"volume": 0.005, "weight": 0.125})  # stored as 0.01 m³ and 0.13 kg
        served = self.served(self.coffee)
        self.assertEqual((served["volume"], served["weight"]), (None, None))

    def test_a_finer_precision_serves_the_catalogue_again(self):
        self.set_digits("Stock Weight", 2)
        self.coffee.weight = 0.2
        self._age_products()
        _products, cursor = self.all_products()
        self.set_digits("Stock Weight", 3)
        self.assertEqual(self.served(self.coffee, cursor)["weight"], 0.2)

    def test_last_sale_is_the_day_of_the_latest_paid_ticket_of_anyone(self):
        session = open_pos_session(self.env)
        for partner, qty, day, state in [
            (self.alice.partner_id, 1, "2026-03-01", "paid"),
            (self.bob.partner_id, 1, "2026-03-05", "done"),
            (self.bob.partner_id, -1, "2026-03-07", "paid"),
            (self.bob.partner_id, 1, "2026-03-09", "draft"),
        ]:
            create_pos_order(self.env, session, partner, [(self.coffee, qty, 4.5)], f"{day} 10:00:00", state)
        self.assertEqual(self.served(self.coffee)["last_sale"], "2026-03-05")
        self.assertIsNone(self.served(self.carrots)["last_sale"])

    def test_stock_counts_the_internal_locations(self):
        stock = self.env.ref("stock.stock_location_stock")
        shelf = self.env["stock.location"].create({"name": "Shelf", "location_id": stock.id, "usage": "internal"})
        (self.coffee | self.carrots).write({"is_storable": True})
        quants = self.env["stock.quant"]
        quants._update_available_quantity(self.coffee, stock, 10)
        quants._update_available_quantity(self.coffee, shelf, -2.5)
        quants._update_available_quantity(self.coffee, self.env.ref("stock.stock_location_customers"), 40)
        self.assertEqual(self.served(self.coffee)["stock"], 7.5)
        self.assertEqual(self.served(self.carrots)["stock"], 0)

    def test_a_sale_and_a_stock_move_serve_the_product_again(self):
        self.carrots.write({"is_storable": True})
        self._age_products()
        _products, cursor = self.all_products()
        self.assertEqual(self.products(cursor)["products"], [])
        session = open_pos_session(self.env)
        touch(create_pos_order(self.env, session, self.bob.partner_id, [(self.coffee, 1, 4.5)], "2026-03-05 10:00:00"))
        self.env["stock.quant"]._update_available_quantity(
            self.carrots, self.env.ref("stock.stock_location_customers"), 1
        )
        touch(self.env["stock.quant"].search([("product_id", "=", self.carrots.id)]))
        changed = self.products(cursor)
        self.assertEqual({p["id"] for p in changed["products"]}, {self.coffee.id, self.carrots.id})
        self.assertEqual(self.products(changed["next_cursor"])["products"], [])

    def test_price_includes_taxes(self):
        tax = self.env["account.tax"].create(
            {
                "name": "TVA 10% test",
                "amount": 10,
                "amount_type": "percent",
                "type_tax_use": "sale",
                "price_include": False,
            }
        )
        self.coffee.taxes_id = tax
        coffee = next(product for product in self.all_products()[0] if product["id"] == self.coffee.id)
        self.assertEqual(coffee["price_incl"], 4.95)

    def test_a_price_change_is_served_after_the_cursor(self):
        _products, cursor = self.all_products()
        self.assertEqual(self.products(cursor)["products"], [])
        # The price lives on the template, not on the variant the catalogue lists.
        self.coffee.product_tmpl_id.list_price = 4.9
        touch(self.coffee.product_tmpl_id)
        changed = self.products(cursor)
        self.assertEqual([(p["id"], p["price_incl"]) for p in changed["products"]], [(self.coffee.id, 4.9)])
        self.assertEqual(self.products(changed["next_cursor"])["products"], [])

    def test_archived_or_withdrawn_products_are_served_inactive_after_the_cursor(self):
        _products, cursor = self.all_products()
        self.coffee.active = False
        self.carrots.available_in_pos = False
        touch(self.coffee)
        touch(self.carrots.product_tmpl_id)
        changed = self.products(cursor)["products"]
        self.assertEqual({p["id"]: p["active"] for p in changed}, {self.coffee.id: False, self.carrots.id: False})
        # A first sync has nothing to remove: they are simply not listed.
        served = {product["id"] for product in self.all_products()[0]}
        self.assertFalse(served & {self.coffee.id, self.carrots.id})

    def test_cursor_pages_through_the_catalogue(self):
        with patch.object(main, "PRODUCT_PAGE_SIZE", 1):
            first = self.products()
            self.assertTrue(first["has_more"])
            self.assertEqual(len(first["products"]), 1)
            products, cursor = self.all_products()
            # Every page of a first sync lists the catalogue only, and what was
            # outside it is not served afterwards either.
            self.assertTrue(all(product["active"] for product in products))
            self.assertEqual(self.products(cursor)["products"], [])
        served = [product["id"] for product in products]
        self.assertLessEqual({self.coffee.id, self.carrots.id}, set(served))
        self.assertEqual(len(served), len(set(served)), "no product is served twice")

    def test_malformed_cursor_is_rejected(self):
        response = self.get(f"{API}/products?cursor=nope", self.token)
        self.assertEqual(response.status_code, 400)
        self.assertEqual(response.json()["error"]["code"], "INVALID_CURSOR")

    def test_image_is_served_to_members_only(self):
        url = f"{API}/products/{self.coffee.id}/image"
        self.assertEqual(self.get(url).status_code, 401)
        response = self.get(url, self.token)
        self.assertEqual(response.status_code, 200)
        self.assertTrue(response.headers["Content-Type"].startswith("image/"))
        self.assertEqual(response.headers["Access-Control-Allow-Origin"], "*")
        self.assertTrue(response.content)

    def test_image_is_not_found_without_picture_or_outside_the_catalogue(self):
        for product_id in (self.carrots.id, self.backoffice.id, 999999999):
            response = self.get(f"{API}/products/{product_id}/image", self.token)
            self.assertEqual(response.status_code, 404, product_id)
            self.assertEqual(response.json()["error"]["code"], "NOT_FOUND")
