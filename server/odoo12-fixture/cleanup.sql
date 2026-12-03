-- Keep the fixture small: only what the Ktor server reads.
-- The fixture holds a subset of Odoo's tables: drop the foreign keys to the others.
DO $$
DECLARE
    constraint_row record;
BEGIN
    FOR constraint_row IN
        SELECT conrelid::regclass AS table_name, conname
          FROM pg_constraint
         WHERE contype = 'f' AND connamespace = 'public'::regnamespace
    LOOP
        EXECUTE format('ALTER TABLE %s DROP CONSTRAINT %I', constraint_row.table_name, constraint_row.conname);
    END LOOP;
END $$;

DELETE FROM ir_translation
 WHERE name NOT IN ('product.template,name', 'uom.uom,name', 'pos.category,name');
DELETE FROM ir_attachment WHERE res_model IS DISTINCT FROM 'product.template'
                            AND res_model IS DISTINCT FROM 'product.product';
-- Only the module the server checks (its version); the others' rows carry nothing useful.
DELETE FROM ir_module_module WHERE name <> 'base';
UPDATE ir_module_module SET description = NULL, menus_by_module = NULL, reports_by_module = NULL,
                            views_by_module = NULL, author = NULL, maintainer = NULL, contributors = NULL,
                            website = NULL, url = NULL;
