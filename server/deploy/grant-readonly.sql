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
    product_label,
    product_label_product_rel,
    product_pricelist_item,
    product_product,
    product_taxes_rel,
    product_template,
    res_company,
    res_currency,
    res_partner,
    res_users,
    stock_location,
    stock_quant,
    uom_uom
TO coop_app_reader;

-- The shifts, when the cooperative manages them in Odoo (coop_shift): only the columns the
-- server reads. Leaves (shift_leave, shift_leave_type) are deliberately not granted.
-- Without these grants the server works the same, without the "shifts" feature: a column
-- missing from other versions of the modules must not stop the nightly restore.
DO $$
BEGIN
    IF to_regclass('public.shift_registration') IS NOT NULL AND to_regclass('public.shift_shift') IS NOT NULL THEN
        GRANT SELECT (id, partner_id, shift_id, state, exchange_state, is_technical, write_date)
            ON shift_registration TO coop_app_reader;
        GRANT SELECT (id, name, date_begin, date_end, state, active)
            ON shift_shift TO coop_app_reader;
    END IF;
EXCEPTION
    WHEN undefined_column THEN
        RAISE WARNING 'Shifts not granted: %', SQLERRM;
END $$;
