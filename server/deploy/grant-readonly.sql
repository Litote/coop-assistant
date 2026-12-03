-- Read access for the server to the Odoo copy: exactly the tables it reads, nothing else
-- (the copy also holds password hashes' neighbours: accounting, members' personal data…).
--
-- Run on the copy after each restore, by restore-odoo-copy.sh. The role itself is
-- created once:   CREATE ROLE coop_app_reader LOGIN PASSWORD '…';
REVOKE ALL ON SCHEMA public FROM coop_app_reader;
GRANT USAGE ON SCHEMA public TO coop_app_reader;
GRANT SELECT ON
    account_tax,
    account_tax_filiation_rel,
    ir_attachment,
    ir_module_module,
    ir_translation,
    pos_category,
    pos_config,
    pos_order,
    pos_order_line,
    product_category,
    product_pricelist_item,
    product_product,
    product_taxes_rel,
    product_template,
    res_company,
    res_currency,
    res_partner,
    res_users,
    uom_uom
TO coop_app_reader;
