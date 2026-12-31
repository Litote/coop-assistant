#!/usr/bin/env bash
# Regenerates ../src/test/resources/odoo12-fixture.sql from a real Odoo 12.
#
# The tables dumped are exactly those the server reads (see deploy/readonly-role.sql),
# plus the fixture_* tables holding what Odoo itself computed.
set -euo pipefail
cd "$(dirname "$0")"

TABLES=(
  account_tax account_tax_filiation_rel ir_attachment ir_module_module ir_translation
  pos_category pos_config pos_order pos_order_line product_category product_label product_label_product_rel
  product_pricelist_item
  product_product product_taxes_rel product_template res_company res_currency res_partner
  res_users shift_registration shift_shift stock_location stock_quant uom_uom fixture_meta fixture_expected_price
)
OUT=../src/test/resources/odoo12-fixture.sql
COMPOSE=(docker compose -p coop-odoo12-fixture)

trap '"${COMPOSE[@]}" down -v' EXIT
"${COMPOSE[@]}" up -d db
until "${COMPOSE[@]}" exec -T db pg_isready -U odoo >/dev/null 2>&1; do sleep 1; done
"${COMPOSE[@]}" run --rm odoo odoo -d fixture -i point_of_sale,l10n_generic_coa,coop_fixture_fields \
  --load-language=fr_FR --without-demo=all --stop-after-init
"${COMPOSE[@]}" run --rm -T odoo odoo shell -d fixture < seed.py
"${COMPOSE[@]}" exec -T db psql -v ON_ERROR_STOP=1 -U odoo -d fixture < cleanup.sql
args=()
for table in "${TABLES[@]}"; do args+=(-t "public.$table"); done
"${COMPOSE[@]}" exec -T db pg_dump -U odoo --no-owner --no-privileges "${args[@]}" fixture > "$OUT"
echo "Wrote $OUT ($(wc -c < "$OUT") bytes)"
