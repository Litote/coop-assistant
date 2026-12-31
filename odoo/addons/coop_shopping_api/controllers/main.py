import base64
import json
from datetime import datetime, timedelta

from dateutil.relativedelta import relativedelta
from odoo.addons.base.models.res_users import KEY_CRYPT_CONTEXT
from odoo.exceptions import AccessDenied
from odoo.http import request

from odoo import fields, http

from ..api import API_BASE, API_KEY_SCOPE, API_VERSION, CORS_ORIGIN, json_error, json_response

TOKEN_VALIDITY_DAYS = 365
PURCHASE_HISTORY_MONTHS = 60
PURCHASE_PAGE_ORDERS = 100
PRODUCT_PAGE_SIZE = 500
PAID_STATES = ("paid", "done", "invoiced")
MAX_DEVICE_NAME = 60
PRODUCT_MODEL = "product.product"
TEMPLATE_MODEL = "product.template"
ORDER_MODEL = "pos.order"
# A record written by a transaction still open when a sync runs carries a write
# date older than the cursor that sync hands out, and would never be served.
# Final cursors therefore never point closer to "now" than this margin: recent
# changes are served again on the next sync (clients upsert by id).
CURSOR_SAFETY_MARGIN = timedelta(minutes=5)
# API label -> system parameter naming its product tags (comma separated), and the default names.
LABEL_TAGS = {
    "organic": ("coop_shopping_api.organic_tags", "Bio,Organic"),
    "local": ("coop_shopping_api.local_tags", "Local"),
}
# How far from the entered value the rounding of a weight or volume may be, at worst.
MAX_SIZE_ERROR = 0.02


def _route(path, methods, auth="coop_app"):
    return http.route(
        path,
        type="http",
        auth=auth,
        methods=methods,
        csrf=False,
        cors=CORS_ORIGIN,
        save_session=False,
        # Explicit: Odoo would otherwise serve ``auth="none"`` routes read-only,
        # and logging in writes (login cooldown, device token).
        readonly=methods == ["GET"],
    )


def _json_body():
    try:
        body = json.loads(request.httprequest.get_data(as_text=True) or "{}")
    except ValueError:
        return None
    return body if isinstance(body, dict) else None


def _encode_cursor(key, bootstrap_start=None, scope=None):
    """Opaque cursor for the keyset position ``key = (write_date, record_id)``.

    ``bootstrap_start`` marks a first sync still in progress, and when it began.
    ``scope`` says what the cursor was computed for (see ``_purchase_scope``).
    """
    raw = f"{key[0].isoformat()}|{key[1]}|{bootstrap_start.isoformat() if bootstrap_start else ''}"
    if scope:
        raw += f"|{scope}"
    return base64.urlsafe_b64encode(raw.encode()).decode()


def _decode_cursor(cursor):
    """Return ``(key, bootstrap_start, scope)``, or ``None`` when the cursor is malformed."""
    try:
        parts = base64.urlsafe_b64decode(cursor.encode()).decode().split("|")
        if len(parts) not in (3, 4):
            return None
        write_date, record_id, bootstrap_start = parts[:3]
        return (
            (datetime.fromisoformat(write_date), int(record_id)),
            datetime.fromisoformat(bootstrap_start) if bootstrap_start else None,
            parts[3] if len(parts) == 4 else "",
        )
    # binascii.Error (bad base64) and UnicodeDecodeError are both ValueErrors.
    except ValueError:
        return None


def _label_tags():
    """The product tags served as labels: ``{tag id: label}``."""
    params = request.env["ir.config_parameter"].sudo()
    names = {
        label: {name.strip().lower() for name in params.get_param(parameter, default).split(",") if name.strip()}
        for label, (parameter, default) in LABEL_TAGS.items()
    }
    # Tag names are translated: matched in every language, so that the labels do
    # not depend on the member's.
    languages = [code for code, _name in request.env["res.lang"].get_installed()]
    label_tags = {}
    for tag in request.env["product.tag"].sudo().search([], order="id"):
        tag_names = {tag.with_context(lang=language).name.strip().lower() for language in languages}
        label = next((label for label in LABEL_TAGS if names[label] & tag_names), None)
        if label:
            label_tags[tag.id] = label
    return label_tags


def _labels_of(product, label_tags):
    found = {label_tags[tag.id] for tag in product.all_product_tag_ids if tag.id in label_tags}
    return [label for label in LABEL_TAGS if label in found]


def _label_scope(label_tags):
    """What the labels served were computed for: a cursor computed for other
    labels starts over, or the products already synced would keep theirs."""
    return "l" + ",".join(f"{tag_id}:{label}" for tag_id, label in label_tags.items())


def _size_digits():
    """Decimals Odoo keeps of the weights and of the volumes."""
    precision = request.env["decimal.precision"]
    return precision.precision_get("Stock Weight"), precision.precision_get("Volume")


def _product_scope(label_tags):
    """What a catalogue cursor is computed for: the labels, the precision that
    decides which weights and volumes are served, and the fields served (``s``:
    creation, last sale and stock), or the products already synced would never get the new ones."""
    return "{}d{}.{}s".format(_label_scope(label_tags), *_size_digits())


def _precise(size, digits):
    """Whether ``size``, rounded to ``digits`` decimals, is close enough to what was entered."""
    return 0.5 * 10**-digits <= MAX_SIZE_ERROR * size + 1e-9


def _purchase_scope(label_tags):
    """What a purchase cursor is computed for: the history window and the
    labels. A cursor computed for another window starts over, or the older
    tickets a wider window brings would never be served."""
    return f"m{PURCHASE_HISTORY_MONTHS}{_label_scope(label_tags)}"


def _settled(key):
    """Position a final cursor may point to: ``key``, held back by the safety margin."""
    limit = request.env.cr.now() - CURSOR_SAFETY_MARGIN
    return key if key[0] <= limit else (limit, 0)


_START = (datetime.min, 0)
# When what the catalogue says of a product last changed (NULLs are ignored).
_CHANGED = "GREATEST(pp.write_date, pt.write_date, sale.changed, quant.changed)"
# What makes a product part of the shop's catalogue.
_IN_CATALOGUE = "pp.active AND pt.active AND pt.available_in_pos AND pt.sale_ok"


def _invalid_cursor():
    return json_error(400, "INVALID_CURSOR", "Unknown cursor.")


class CoopShoppingApi(http.Controller):
    @_route("/.well-known/coop-app.json", ["GET"], auth="none")
    def discovery(self):
        company = request.env["res.company"].sudo().search([], order="id", limit=1)
        module = request.env["ir.module.module"].sudo().search([("name", "=", "coop_shopping_api")])
        return json_response(
            {
                "name": company.name,
                "api_version": API_VERSION,
                "api_base": API_BASE,
                "module_version": module.installed_version,
                "features": ["purchases", "products"],
            }
        )

    @_route(f"{API_BASE}/login", ["POST"], auth="none")
    def login(self):
        body = _json_body() or {}
        login, password = body.get("login"), body.get("password")
        if not isinstance(login, str) or not isinstance(password, str) or not login or not password:
            return json_error(400, "INVALID_PAYLOAD", "login and password are required.")
        device = body.get("device_name")
        device = device.strip()[:MAX_DEVICE_NAME] if isinstance(device, str) else ""
        try:
            # Standard credential check: Odoo's login cooldown applies.
            auth_info = request.env["res.users"].authenticate(
                request.db, {"login": login, "password": password, "type": "password"}, {"interactive": False}
            )
        except AccessDenied:
            return json_error(401, "INVALID_CREDENTIALS", "Wrong login or password.")
        env = request.env(user=auth_info["uid"], su=True)
        if env.user._mfa_url():
            return json_error(
                403, "MFA_NOT_SUPPORTED", "Accounts with two-factor authentication are not supported yet."
            )
        token = env["res.users.apikeys"]._generate(
            API_KEY_SCOPE,
            f"Coop app - {device or 'device'}",
            fields.Datetime.now() + timedelta(days=TOKEN_VALIDITY_DAYS),
        )
        return json_response({"token": token})

    @_route(f"{API_BASE}/logout", ["POST"])
    def logout(self):
        token = request.httprequest.headers["Authorization"].partition(" ")[2].strip()
        request.env.cr.execute(
            "SELECT id, key FROM res_users_apikeys WHERE index = %s AND user_id = %s AND scope = %s",
            [token[:8], request.env.uid, API_KEY_SCOPE],
        )
        key_ids = [
            key_id for key_id, key_hash in request.env.cr.fetchall() if KEY_CRYPT_CONTEXT.verify(token, key_hash)
        ]
        request.env["res.users.apikeys"].browse(key_ids)._remove()
        return json_response({})

    @_route(f"{API_BASE}/me", ["GET"])
    def me(self):
        return json_response(self._me())

    @_route(f"{API_BASE}/me/consent", ["POST"])
    def consent(self):
        enabled = (_json_body() or {}).get("purchase_history")
        if not isinstance(enabled, bool):
            return json_error(400, "INVALID_PAYLOAD", "purchase_history (boolean) is required.")
        partner = request.env.user.partner_id.sudo()
        if partner.coop_app_purchase_consent != enabled:
            partner.write(
                {"coop_app_purchase_consent": enabled, "coop_app_purchase_consent_date": fields.Datetime.now()}
            )
        return json_response(self._me())

    @_route(f"{API_BASE}/purchases", ["GET"])
    def purchases(self, cursor=None):
        user = request.env.user
        if not user.partner_id.sudo().coop_app_purchase_consent:
            return json_error(403, "CONSENT_REQUIRED", "Purchase history is not enabled for this member.")
        decoded = _decode_cursor(cursor) if cursor else (_START, None, None)
        if decoded is None:
            return _invalid_cursor()
        label_tags = _label_tags()
        scope = _purchase_scope(label_tags)
        after = decoded[0] if decoded[2] == scope else _START
        partners = user._coop_app_purchase_partners()
        # Orders are keyed on (write_date, id): an order paid or closed after the
        # client's last call is served (again); the client upserts lines by id.
        request.env[ORDER_MODEL].flush_model()
        request.env.cr.execute(
            """
            SELECT id, write_date
              FROM pos_order
             WHERE partner_id = ANY(%s)
               AND state = ANY(%s)
               AND date_order >= %s
               AND (write_date, id) > (%s, %s)
             ORDER BY write_date, id
             LIMIT %s
            """,
            [
                partners.ids,
                list(PAID_STATES),
                fields.Datetime.now() - relativedelta(months=PURCHASE_HISTORY_MONTHS),
                after[0],
                after[1],
                PURCHASE_PAGE_ORDERS + 1,
            ],
        )
        rows = request.env.cr.fetchall()
        has_more = len(rows) > PURCHASE_PAGE_ORDERS
        rows = rows[:PURCHASE_PAGE_ORDERS]
        next_cursor = _encode_cursor(after, scope=scope) if cursor else None
        if rows:
            last = (rows[-1][1], rows[-1][0])
            next_cursor = _encode_cursor(last if has_more else _settled(last), scope=scope)
        # Explicit sudo: a portal member has no access to point-of-sale records.
        # The orders above are strictly the member's own; only whitelisted
        # purchase fields leave (no cashier, session or payment data).
        orders = request.env[ORDER_MODEL].sudo().browse([row[0] for row in rows])
        lines = [
            {
                "id": line.id,
                "order_id": order.id,
                "date": fields.Datetime.to_string(order.date_order),
                "order_ref": order.pos_reference or order.name,
                "buyer": order.partner_id.name,
                "product_id": line.product_id.id,
                "product_name": line.full_product_name or line.product_id.display_name,
                "barcode": line.product_id.barcode or None,
                "uom": line.product_uom_id.name,
                "qty": line.qty,
                "total_incl": line.price_subtotal_incl,
                # As in the catalogue, so a product no longer sold keeps its own.
                "category": line.product_id.pos_categ_ids[:1].name or line.product_id.categ_id.name,
                "labels": _labels_of(line.product_id, label_tags),
            }
            for order in orders
            for line in order.lines
        ]
        return json_response(
            {
                "lines": lines,
                "next_cursor": next_cursor,
                "has_more": has_more,
            }
        )

    @_route(f"{API_BASE}/products", ["GET"])
    def products(self, cursor=None):
        decoded = _decode_cursor(cursor) if cursor else (_START, request.env.cr.now(), "")
        if decoded is None:
            return _invalid_cursor()
        after, bootstrap_start, received_scope = decoded
        label_tags = _label_tags()
        scope = _product_scope(label_tags)
        if cursor and received_scope != scope:
            # Everything again, products out of the catalogue included since the
            # app may still hold them.
            after, bootstrap_start = _START, None
        company = request.env.company
        request.env[PRODUCT_MODEL].flush_model()
        request.env[TEMPLATE_MODEL].flush_model()
        request.env[ORDER_MODEL].flush_model()
        request.env["pos.order.line"].flush_model()
        request.env["stock.quant"].flush_model()
        # Keyed on the latest write date of the variant, the template (the name and the
        # price live there), the sales and the stock. Sales and stock moves before the
        # cursor do not change what comes after it. The stock of any location counts:
        # Odoo deletes the shop's emptied quant, but the one the goods went to is
        # written at the same time. A first sync (all its pages)
        # lists the catalogue only; afterwards, products that left the catalogue
        # are served too (inactive) so the app drops them.
        request.env.cr.execute(
            f"""
            SELECT pp.id, {_CHANGED} AS changed, ({_IN_CATALOGUE}) AS in_catalogue
              FROM product_product pp
              JOIN product_template pt ON pt.id = pp.product_tmpl_id
              LEFT JOIN (SELECT l.product_id, MAX(o.write_date) AS changed
                           FROM pos_order o JOIN pos_order_line l ON l.order_id = o.id
                          WHERE o.write_date >= %s AND o.state = ANY(%s) AND l.qty > 0
                          GROUP BY l.product_id) sale ON sale.product_id = pp.id
              LEFT JOIN (SELECT product_id, MAX(write_date) AS changed FROM stock_quant
                          WHERE write_date >= %s GROUP BY product_id) quant ON quant.product_id = pp.id
             WHERE ({_CHANGED}, pp.id) > (%s, %s)
               AND (pt.company_id IS NULL OR pt.company_id = %s)
               AND (%s OR ({_IN_CATALOGUE}))
             ORDER BY changed, pp.id
             LIMIT %s
            """,
            [
                after[0],
                list(PAID_STATES),
                after[0],
                after[0],
                after[1],
                company.id,
                bootstrap_start is None,
                PRODUCT_PAGE_SIZE + 1,
            ],
        )
        rows = request.env.cr.fetchall()
        has_more = len(rows) > PRODUCT_PAGE_SIZE
        rows = rows[:PRODUCT_PAGE_SIZE]
        last = (rows[-1][1], rows[-1][0]) if rows else after
        if has_more:
            next_cursor = _encode_cursor(last, bootstrap_start, scope)
        elif bootstrap_start:
            # First sync complete: from now on, serve what changed since it began.
            next_cursor = _encode_cursor((bootstrap_start - CURSOR_SAFETY_MARGIN, 0), scope=scope)
        else:
            next_cursor = _encode_cursor(_settled(last) if rows else after, scope=scope)
        in_catalogue = {product_id: active for product_id, _changed, active in rows}
        # Explicit sudo: a portal member cannot read unpublished products. Only
        # the whitelisted fields below leave (never the cost or the suppliers).
        products = (
            request.env[PRODUCT_MODEL]
            .sudo()
            .with_context(active_test=False, display_default_code=False)
            .browse(list(in_catalogue))
        )
        with_image = self._products_with_image(products)
        last_sales = self._last_sales(products, company)
        stocks = self._stocks(products, company)
        return json_response(
            {
                "products": [
                    {
                        "id": product.id,
                        "name": product.display_name,
                        "barcode": product.barcode or None,
                        "category": product.pos_categ_ids[:1].name or product.categ_id.name,
                        "uom": product.uom_id.name,
                        "price_incl": self._price_incl(product, company),
                        "has_image": product.id in with_image,
                        "active": in_catalogue[product.id],
                        "labels": _labels_of(product, label_tags),
                        **self._weight_and_volume(product),
                        "created": fields.Date.to_string(product.create_date),
                        "last_sale": last_sales.get(product.id),
                        "stock": stocks.get(product.id, 0.0) if product.is_storable else None,
                    }
                    for product in products
                ],
                "next_cursor": next_cursor,
                "has_more": has_more,
            }
        )

    @_route(f"{API_BASE}/products/<int:product_id>/image", ["GET"])
    def product_image(self, product_id):
        product = request.env[PRODUCT_MODEL].sudo().browse(product_id).exists()
        if not (product.available_in_pos and product.sale_ok and product.image_256):
            return json_error(404, "NOT_FOUND", "No image for this product.")
        return request.env["ir.binary"]._get_image_stream_from(product, "image_256").get_response()

    @staticmethod
    def _products_with_image(products):
        """Ids of the ``products`` that have a picture, their own or their template's.

        Looked up on the attachments rather than by reading the images themselves.
        """
        request.env.cr.execute(
            """
            SELECT res_model, res_id
              FROM ir_attachment
             WHERE (res_model = 'product.product' AND res_field = 'image_variant_1920' AND res_id = ANY(%s))
                OR (res_model = 'product.template' AND res_field = 'image_1920' AND res_id = ANY(%s))
            """,
            [products.ids, products.product_tmpl_id.ids],
        )
        pictured = set(request.env.cr.fetchall())
        return {
            product.id
            for product in products
            if (PRODUCT_MODEL, product.id) in pictured or (TEMPLATE_MODEL, product.product_tmpl_id.id) in pictured
        }

    @staticmethod
    def _last_sales(products, company):
        """The day (UTC) the shop last sold each of the ``products``, returns aside.

        Over every member's tickets: only the day leaves, never whose ticket it is.
        """
        request.env.cr.execute(
            """
            SELECT l.product_id, MAX(o.date_order)
              FROM pos_order_line l
              JOIN pos_order o ON o.id = l.order_id
             WHERE l.product_id = ANY(%s) AND l.qty > 0 AND o.state = ANY(%s) AND o.company_id = %s
             GROUP BY l.product_id
            """,
            [products.ids, list(PAID_STATES), company.id],
        )
        return {product_id: fields.Date.to_string(sold) for product_id, sold in request.env.cr.fetchall()}

    @staticmethod
    def _stocks(products, company):
        """Quantity on hand of the ``products`` in the shop's internal locations."""
        request.env.cr.execute(
            """
            SELECT q.product_id, SUM(q.quantity)::float
              FROM stock_quant q
              JOIN stock_location sl ON sl.id = q.location_id
             WHERE q.product_id = ANY(%s) AND sl.usage = 'internal' AND sl.company_id = %s
             GROUP BY q.product_id
            """,
            [products.ids, company.id],
        )
        return dict(request.env.cr.fetchall())

    @staticmethod
    def _weight_and_volume(product):
        """Of one unit, in kilograms and in litres; ``None`` when not filled in or too rounded.

        Odoo holds them in the units chosen in its settings (kg or lb, m³ or ft³).
        """
        template = request.env[TEMPLATE_MODEL].sudo()
        weight = template._get_weight_uom_id_from_ir_config_parameter()._compute_quantity(
            product.weight, request.env.ref("uom.product_uom_kgm").sudo(), round=False
        )
        volume = template._get_volume_uom_id_from_ir_config_parameter()._compute_quantity(
            product.volume, request.env.ref("uom.product_uom_litre").sudo(), round=False
        )
        weight_digits, volume_digits = _size_digits()
        return {
            "weight": round(weight, 6) or None if _precise(product.weight, weight_digits) else None,
            "volume": round(volume, 6) or None if _precise(product.volume, volume_digits) else None,
        }

    @staticmethod
    def _price_incl(product, company):
        """Public price of one unit, taxes included."""
        taxes = product.taxes_id._filter_taxes_by_company(company)
        return taxes.compute_all(product.lst_price, product=product)["total_included"]

    def _me(self):
        user = request.env.user
        partner = user.partner_id.sudo()
        return {
            "name": partner.name,
            "member_number": user._coop_app_member_number(),
            "purchase_history_consent": partner.coop_app_purchase_consent,
        }
