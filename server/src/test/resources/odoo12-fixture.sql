--
-- PostgreSQL database dump
--

-- Dumped from database version 12.22 (Debian 12.22-1.pgdg120+1)
-- Dumped by pg_dump version 12.22 (Debian 12.22-1.pgdg120+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: product_product; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_product (
    id integer NOT NULL,
    message_main_attachment_id integer,
    default_code character varying,
    active boolean,
    product_tmpl_id integer NOT NULL,
    barcode character varying,
    volume double precision,
    weight numeric,
    create_uid integer,
    create_date timestamp without time zone,
    write_uid integer,
    write_date timestamp without time zone
);


--
-- Name: TABLE product_product; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.product_product IS 'Product';


--
-- Name: COLUMN product_product.message_main_attachment_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_product.message_main_attachment_id IS 'Main Attachment';


--
-- Name: COLUMN product_product.default_code; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_product.default_code IS 'Internal Reference';


--
-- Name: COLUMN product_product.active; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_product.active IS 'Active';


--
-- Name: COLUMN product_product.product_tmpl_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_product.product_tmpl_id IS 'Product Template';


--
-- Name: COLUMN product_product.barcode; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_product.barcode IS 'Barcode';


--
-- Name: COLUMN product_product.volume; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_product.volume IS 'Volume';


--
-- Name: COLUMN product_product.weight; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_product.weight IS 'Weight';


--
-- Name: COLUMN product_product.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_product.create_uid IS 'Created by';


--
-- Name: COLUMN product_product.create_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_product.create_date IS 'Created on';


--
-- Name: COLUMN product_product.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_product.write_uid IS 'Last Updated by';


--
-- Name: COLUMN product_product.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_product.write_date IS 'Last Updated on';


--
-- Name: product_template; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_template (
    id integer NOT NULL,
    message_main_attachment_id integer,
    name character varying NOT NULL,
    sequence integer,
    description text,
    description_purchase text,
    description_sale text,
    type character varying NOT NULL,
    rental boolean,
    categ_id integer NOT NULL,
    list_price numeric,
    volume numeric,
    weight numeric,
    sale_ok boolean,
    purchase_ok boolean,
    uom_id integer NOT NULL,
    uom_po_id integer NOT NULL,
    company_id integer,
    active boolean,
    color integer,
    default_code character varying,
    create_uid integer,
    create_date timestamp without time zone,
    write_uid integer,
    write_date timestamp without time zone,
    responsible_id integer NOT NULL,
    sale_delay double precision,
    tracking character varying NOT NULL,
    description_picking text,
    description_pickingout text,
    description_pickingin text,
    available_in_pos boolean,
    to_weight boolean,
    pos_categ_id integer,
    volume_uom_id integer,
    weight_uom_id integer
);


--
-- Name: TABLE product_template; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.product_template IS 'Product Template';


--
-- Name: COLUMN product_template.message_main_attachment_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.message_main_attachment_id IS 'Main Attachment';


--
-- Name: COLUMN product_template.name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.name IS 'Name';


--
-- Name: COLUMN product_template.sequence; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.sequence IS 'Sequence';


--
-- Name: COLUMN product_template.description; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.description IS 'Description';


--
-- Name: COLUMN product_template.description_purchase; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.description_purchase IS 'Purchase Description';


--
-- Name: COLUMN product_template.description_sale; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.description_sale IS 'Sale Description';


--
-- Name: COLUMN product_template.type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.type IS 'Product Type';


--
-- Name: COLUMN product_template.rental; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.rental IS 'Can be Rent';


--
-- Name: COLUMN product_template.categ_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.categ_id IS 'Product Category';


--
-- Name: COLUMN product_template.list_price; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.list_price IS 'Sales Price';


--
-- Name: COLUMN product_template.volume; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.volume IS 'Volume';


--
-- Name: COLUMN product_template.weight; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.weight IS 'Weight';


--
-- Name: COLUMN product_template.sale_ok; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.sale_ok IS 'Can be Sold';


--
-- Name: COLUMN product_template.purchase_ok; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.purchase_ok IS 'Can be Purchased';


--
-- Name: COLUMN product_template.uom_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.uom_id IS 'Unit of Measure';


--
-- Name: COLUMN product_template.uom_po_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.uom_po_id IS 'Purchase Unit of Measure';


--
-- Name: COLUMN product_template.company_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.company_id IS 'Company';


--
-- Name: COLUMN product_template.active; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.active IS 'Active';


--
-- Name: COLUMN product_template.color; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.color IS 'Color Index';


--
-- Name: COLUMN product_template.default_code; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.default_code IS 'Internal Reference';


--
-- Name: COLUMN product_template.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.create_uid IS 'Created by';


--
-- Name: COLUMN product_template.create_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.create_date IS 'Created on';


--
-- Name: COLUMN product_template.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.write_uid IS 'Last Updated by';


--
-- Name: COLUMN product_template.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.write_date IS 'Last Updated on';


--
-- Name: COLUMN product_template.responsible_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.responsible_id IS 'Responsible';


--
-- Name: COLUMN product_template.sale_delay; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.sale_delay IS 'Customer Lead Time';


--
-- Name: COLUMN product_template.tracking; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.tracking IS 'Tracking';


--
-- Name: COLUMN product_template.description_picking; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.description_picking IS 'Description on Picking';


--
-- Name: COLUMN product_template.description_pickingout; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.description_pickingout IS 'Description on Delivery Orders';


--
-- Name: COLUMN product_template.description_pickingin; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.description_pickingin IS 'Description on Receptions';


--
-- Name: COLUMN product_template.available_in_pos; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.available_in_pos IS 'Available in POS';


--
-- Name: COLUMN product_template.to_weight; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.to_weight IS 'To Weigh With Scale';


--
-- Name: COLUMN product_template.pos_categ_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.pos_categ_id IS 'Point of Sale Category';


--
-- Name: COLUMN product_template.volume_uom_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.volume_uom_id IS 'Volume Uom';


--
-- Name: COLUMN product_template.weight_uom_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_template.weight_uom_id IS 'Weight Unit of Measure';


--
-- Name: res_company; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.res_company (
    id integer NOT NULL,
    name character varying NOT NULL,
    partner_id integer NOT NULL,
    currency_id integer NOT NULL,
    sequence integer,
    create_date timestamp without time zone,
    parent_id integer,
    report_header text,
    report_footer text,
    logo_web bytea,
    account_no character varying,
    email character varying,
    phone character varying,
    company_registry character varying,
    paperformat_id integer,
    external_report_layout_id integer,
    base_onboarding_company_state character varying,
    create_uid integer,
    write_uid integer,
    write_date timestamp without time zone,
    nomenclature_id integer,
    partner_gid integer,
    snailmail_color boolean,
    snailmail_duplex boolean,
    propagation_minimum_delta integer,
    internal_transit_location_id integer,
    fiscalyear_last_day integer NOT NULL,
    fiscalyear_last_month integer NOT NULL,
    period_lock_date date,
    fiscalyear_lock_date date,
    transfer_account_id integer,
    expects_chart_of_accounts boolean,
    chart_template_id integer,
    bank_account_code_prefix character varying,
    cash_account_code_prefix character varying,
    transfer_account_code_prefix character varying,
    account_sale_tax_id integer,
    account_purchase_tax_id integer,
    tax_cash_basis_journal_id integer,
    tax_calculation_rounding_method character varying,
    currency_exchange_journal_id integer,
    anglo_saxon_accounting boolean,
    property_stock_account_input_categ_id integer,
    property_stock_account_output_categ_id integer,
    property_stock_valuation_account_id integer,
    overdue_msg text,
    tax_exigibility boolean,
    account_bank_reconciliation_start date,
    incoterm_id integer,
    invoice_reference_type character varying,
    qr_code boolean,
    invoice_is_email boolean,
    invoice_is_print boolean,
    account_opening_move_id integer,
    account_setup_bank_data_state character varying,
    account_setup_fy_data_state character varying,
    account_setup_coa_state character varying,
    account_onboarding_invoice_layout_state character varying,
    account_onboarding_sample_invoice_state character varying,
    account_onboarding_sale_tax_state character varying,
    account_invoice_onboarding_state character varying,
    account_dashboard_onboarding_state character varying,
    payment_acquirer_onboarding_state character varying,
    payment_onboarding_payment_method character varying,
    invoice_is_snailmail boolean
);


--
-- Name: COLUMN res_company.parent_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.parent_id IS 'Parent Company';


--
-- Name: COLUMN res_company.report_header; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.report_header IS 'Company Tagline';


--
-- Name: COLUMN res_company.report_footer; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.report_footer IS 'Report Footer';


--
-- Name: COLUMN res_company.logo_web; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.logo_web IS 'Logo Web';


--
-- Name: COLUMN res_company.account_no; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.account_no IS 'Account No.';


--
-- Name: COLUMN res_company.email; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.email IS 'Email';


--
-- Name: COLUMN res_company.phone; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.phone IS 'Phone';


--
-- Name: COLUMN res_company.company_registry; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.company_registry IS 'Company Registry';


--
-- Name: COLUMN res_company.paperformat_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.paperformat_id IS 'Paper format';


--
-- Name: COLUMN res_company.external_report_layout_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.external_report_layout_id IS 'Document Template';


--
-- Name: COLUMN res_company.base_onboarding_company_state; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.base_onboarding_company_state IS 'State of the onboarding company step';


--
-- Name: COLUMN res_company.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.create_uid IS 'Created by';


--
-- Name: COLUMN res_company.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.write_uid IS 'Last Updated by';


--
-- Name: COLUMN res_company.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.write_date IS 'Last Updated on';


--
-- Name: COLUMN res_company.nomenclature_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.nomenclature_id IS 'Nomenclature';


--
-- Name: COLUMN res_company.partner_gid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.partner_gid IS 'Company database ID';


--
-- Name: COLUMN res_company.snailmail_color; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.snailmail_color IS 'Color';


--
-- Name: COLUMN res_company.snailmail_duplex; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.snailmail_duplex IS 'Both sides';


--
-- Name: COLUMN res_company.propagation_minimum_delta; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.propagation_minimum_delta IS 'Minimum Delta for Propagation of a Date Change on moves linked together';


--
-- Name: COLUMN res_company.internal_transit_location_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.internal_transit_location_id IS 'Internal Transit Location';


--
-- Name: COLUMN res_company.fiscalyear_last_day; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.fiscalyear_last_day IS 'Fiscalyear Last Day';


--
-- Name: COLUMN res_company.fiscalyear_last_month; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.fiscalyear_last_month IS 'Fiscalyear Last Month';


--
-- Name: COLUMN res_company.period_lock_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.period_lock_date IS 'Lock Date for Non-Advisers';


--
-- Name: COLUMN res_company.fiscalyear_lock_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.fiscalyear_lock_date IS 'Lock Date';


--
-- Name: COLUMN res_company.transfer_account_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.transfer_account_id IS 'Inter-Banks Transfer Account';


--
-- Name: COLUMN res_company.expects_chart_of_accounts; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.expects_chart_of_accounts IS 'Expects a Chart of Accounts';


--
-- Name: COLUMN res_company.chart_template_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.chart_template_id IS 'Chart Template';


--
-- Name: COLUMN res_company.bank_account_code_prefix; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.bank_account_code_prefix IS 'Prefix of the bank accounts';


--
-- Name: COLUMN res_company.cash_account_code_prefix; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.cash_account_code_prefix IS 'Prefix of the cash accounts';


--
-- Name: COLUMN res_company.transfer_account_code_prefix; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.transfer_account_code_prefix IS 'Prefix of the transfer accounts';


--
-- Name: COLUMN res_company.account_sale_tax_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.account_sale_tax_id IS 'Default Sale Tax';


--
-- Name: COLUMN res_company.account_purchase_tax_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.account_purchase_tax_id IS 'Default Purchase Tax';


--
-- Name: COLUMN res_company.tax_cash_basis_journal_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.tax_cash_basis_journal_id IS 'Cash Basis Journal';


--
-- Name: COLUMN res_company.tax_calculation_rounding_method; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.tax_calculation_rounding_method IS 'Tax Calculation Rounding Method';


--
-- Name: COLUMN res_company.currency_exchange_journal_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.currency_exchange_journal_id IS 'Exchange Gain or Loss Journal';


--
-- Name: COLUMN res_company.anglo_saxon_accounting; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.anglo_saxon_accounting IS 'Use anglo-saxon accounting';


--
-- Name: COLUMN res_company.property_stock_account_input_categ_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.property_stock_account_input_categ_id IS 'Input Account for Stock Valuation';


--
-- Name: COLUMN res_company.property_stock_account_output_categ_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.property_stock_account_output_categ_id IS 'Output Account for Stock Valuation';


--
-- Name: COLUMN res_company.property_stock_valuation_account_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.property_stock_valuation_account_id IS 'Account Template for Stock Valuation';


--
-- Name: COLUMN res_company.overdue_msg; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.overdue_msg IS 'Overdue Payments Message';


--
-- Name: COLUMN res_company.tax_exigibility; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.tax_exigibility IS 'Use Cash Basis';


--
-- Name: COLUMN res_company.account_bank_reconciliation_start; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.account_bank_reconciliation_start IS 'Bank Reconciliation Threshold';


--
-- Name: COLUMN res_company.incoterm_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.incoterm_id IS 'Default incoterm';


--
-- Name: COLUMN res_company.invoice_reference_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.invoice_reference_type IS 'Default Communication Type';


--
-- Name: COLUMN res_company.qr_code; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.qr_code IS 'Display SEPA QR code';


--
-- Name: COLUMN res_company.invoice_is_email; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.invoice_is_email IS 'Email by default';


--
-- Name: COLUMN res_company.invoice_is_print; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.invoice_is_print IS 'Print by default';


--
-- Name: COLUMN res_company.account_opening_move_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.account_opening_move_id IS 'Opening Journal Entry';


--
-- Name: COLUMN res_company.account_setup_bank_data_state; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.account_setup_bank_data_state IS 'State of the onboarding bank data step';


--
-- Name: COLUMN res_company.account_setup_fy_data_state; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.account_setup_fy_data_state IS 'State of the onboarding fiscal year step';


--
-- Name: COLUMN res_company.account_setup_coa_state; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.account_setup_coa_state IS 'State of the onboarding charts of account step';


--
-- Name: COLUMN res_company.account_onboarding_invoice_layout_state; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.account_onboarding_invoice_layout_state IS 'State of the onboarding invoice layout step';


--
-- Name: COLUMN res_company.account_onboarding_sample_invoice_state; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.account_onboarding_sample_invoice_state IS 'State of the onboarding sample invoice step';


--
-- Name: COLUMN res_company.account_onboarding_sale_tax_state; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.account_onboarding_sale_tax_state IS 'State of the onboarding sale tax step';


--
-- Name: COLUMN res_company.account_invoice_onboarding_state; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.account_invoice_onboarding_state IS 'State of the account invoice onboarding panel';


--
-- Name: COLUMN res_company.account_dashboard_onboarding_state; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.account_dashboard_onboarding_state IS 'State of the account dashboard onboarding panel';


--
-- Name: COLUMN res_company.payment_acquirer_onboarding_state; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.payment_acquirer_onboarding_state IS 'State of the onboarding payment acquirer step';


--
-- Name: COLUMN res_company.payment_onboarding_payment_method; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.payment_onboarding_payment_method IS 'Selected onboarding payment method';


--
-- Name: COLUMN res_company.invoice_is_snailmail; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_company.invoice_is_snailmail IS 'Send by Letter by default';


--
-- Name: res_partner; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.res_partner (
    id integer NOT NULL,
    name character varying,
    company_id integer,
    create_date timestamp without time zone,
    display_name character varying,
    date date,
    title integer,
    parent_id integer,
    ref character varying,
    lang character varying,
    tz character varying,
    user_id integer,
    vat character varying,
    website character varying,
    comment text,
    credit_limit double precision,
    barcode character varying,
    active boolean,
    customer boolean,
    supplier boolean,
    employee boolean,
    function character varying,
    type character varying,
    street character varying,
    street2 character varying,
    zip character varying,
    city character varying,
    state_id integer,
    country_id integer,
    email character varying,
    phone character varying,
    mobile character varying,
    is_company boolean,
    industry_id integer,
    color integer,
    partner_share boolean,
    commercial_partner_id integer,
    commercial_company_name character varying,
    company_name character varying,
    create_uid integer,
    write_uid integer,
    write_date timestamp without time zone,
    message_main_attachment_id integer,
    message_bounce integer,
    signup_token character varying,
    signup_type character varying,
    signup_expiration timestamp without time zone,
    partner_gid integer,
    additional_info character varying,
    picking_warn character varying,
    picking_warn_msg text,
    debit_limit numeric,
    last_time_entries_checked timestamp without time zone,
    invoice_warn character varying,
    invoice_warn_msg text,
    is_member boolean,
    is_associated_people boolean,
    barcode_base integer,
    cooperative_state character varying,
    shift_type character varying,
    final_standard_point double precision,
    final_ftop_point double precision,
    date_alert_stop date,
    date_delay_stop date,
    CONSTRAINT res_partner_check_name CHECK (((((type)::text = 'contact'::text) AND (name IS NOT NULL)) OR ((type)::text <> 'contact'::text)))
);


--
-- Name: COLUMN res_partner.display_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.display_name IS 'Display Name';


--
-- Name: COLUMN res_partner.date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.date IS 'Date';


--
-- Name: COLUMN res_partner.title; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.title IS 'Title';


--
-- Name: COLUMN res_partner.parent_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.parent_id IS 'Related Company';


--
-- Name: COLUMN res_partner.ref; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.ref IS 'Internal Reference';


--
-- Name: COLUMN res_partner.lang; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.lang IS 'Language';


--
-- Name: COLUMN res_partner.tz; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.tz IS 'Timezone';


--
-- Name: COLUMN res_partner.user_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.user_id IS 'Salesperson';


--
-- Name: COLUMN res_partner.vat; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.vat IS 'Tax ID';


--
-- Name: COLUMN res_partner.website; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.website IS 'Website';


--
-- Name: COLUMN res_partner.comment; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.comment IS 'Notes';


--
-- Name: COLUMN res_partner.credit_limit; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.credit_limit IS 'Credit Limit';


--
-- Name: COLUMN res_partner.barcode; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.barcode IS 'Barcode';


--
-- Name: COLUMN res_partner.active; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.active IS 'Active';


--
-- Name: COLUMN res_partner.customer; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.customer IS 'Is a Customer';


--
-- Name: COLUMN res_partner.supplier; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.supplier IS 'Is a Vendor';


--
-- Name: COLUMN res_partner.employee; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.employee IS 'Employee';


--
-- Name: COLUMN res_partner.function; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.function IS 'Job Position';


--
-- Name: COLUMN res_partner.type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.type IS 'Address Type';


--
-- Name: COLUMN res_partner.street; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.street IS 'Street';


--
-- Name: COLUMN res_partner.street2; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.street2 IS 'Street2';


--
-- Name: COLUMN res_partner.zip; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.zip IS 'Zip';


--
-- Name: COLUMN res_partner.city; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.city IS 'City';


--
-- Name: COLUMN res_partner.state_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.state_id IS 'State';


--
-- Name: COLUMN res_partner.country_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.country_id IS 'Country';


--
-- Name: COLUMN res_partner.email; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.email IS 'Email';


--
-- Name: COLUMN res_partner.phone; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.phone IS 'Phone';


--
-- Name: COLUMN res_partner.mobile; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.mobile IS 'Mobile';


--
-- Name: COLUMN res_partner.is_company; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.is_company IS 'Is a Company';


--
-- Name: COLUMN res_partner.industry_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.industry_id IS 'Industry';


--
-- Name: COLUMN res_partner.color; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.color IS 'Color Index';


--
-- Name: COLUMN res_partner.partner_share; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.partner_share IS 'Share Partner';


--
-- Name: COLUMN res_partner.commercial_partner_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.commercial_partner_id IS 'Commercial Entity';


--
-- Name: COLUMN res_partner.commercial_company_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.commercial_company_name IS 'Company Name Entity';


--
-- Name: COLUMN res_partner.company_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.company_name IS 'Company Name';


--
-- Name: COLUMN res_partner.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.create_uid IS 'Created by';


--
-- Name: COLUMN res_partner.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.write_uid IS 'Last Updated by';


--
-- Name: COLUMN res_partner.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.write_date IS 'Last Updated on';


--
-- Name: COLUMN res_partner.message_main_attachment_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.message_main_attachment_id IS 'Main Attachment';


--
-- Name: COLUMN res_partner.message_bounce; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.message_bounce IS 'Bounce';


--
-- Name: COLUMN res_partner.signup_token; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.signup_token IS 'Signup Token';


--
-- Name: COLUMN res_partner.signup_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.signup_type IS 'Signup Token Type';


--
-- Name: COLUMN res_partner.signup_expiration; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.signup_expiration IS 'Signup Expiration';


--
-- Name: COLUMN res_partner.partner_gid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.partner_gid IS 'Company database ID';


--
-- Name: COLUMN res_partner.additional_info; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.additional_info IS 'Additional info';


--
-- Name: COLUMN res_partner.picking_warn; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.picking_warn IS 'Stock Picking';


--
-- Name: COLUMN res_partner.picking_warn_msg; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.picking_warn_msg IS 'Message for Stock Picking';


--
-- Name: COLUMN res_partner.debit_limit; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.debit_limit IS 'Payable Limit';


--
-- Name: COLUMN res_partner.last_time_entries_checked; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.last_time_entries_checked IS 'Latest Invoices & Payments Matching Date';


--
-- Name: COLUMN res_partner.invoice_warn; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.invoice_warn IS 'Invoice';


--
-- Name: COLUMN res_partner.invoice_warn_msg; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.invoice_warn_msg IS 'Message for Invoice';


--
-- Name: COLUMN res_partner.is_member; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.is_member IS 'Is Member';


--
-- Name: COLUMN res_partner.is_associated_people; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.is_associated_people IS 'Is Associated People';


--
-- Name: COLUMN res_partner.barcode_base; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.barcode_base IS 'Barcode Base';


--
-- Name: COLUMN res_partner.cooperative_state; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.cooperative_state IS 'Cooperative State';


--
-- Name: COLUMN res_partner.shift_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.shift_type IS 'Shift Type';


--
-- Name: COLUMN res_partner.final_standard_point; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.final_standard_point IS 'Final Standard Point';


--
-- Name: COLUMN res_partner.final_ftop_point; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.final_ftop_point IS 'Final Ftop Point';


--
-- Name: COLUMN res_partner.date_alert_stop; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.date_alert_stop IS 'Date Alert Stop';


--
-- Name: COLUMN res_partner.date_delay_stop; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_partner.date_delay_stop IS 'Date Delay Stop';


--
-- Name: CONSTRAINT res_partner_check_name ON res_partner; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON CONSTRAINT res_partner_check_name ON public.res_partner IS 'CHECK( (type=''contact'' AND name IS NOT NULL) or (type!=''contact'') )';


--
-- Name: uom_uom; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.uom_uom (
    id integer NOT NULL,
    name character varying NOT NULL,
    category_id integer NOT NULL,
    factor numeric NOT NULL,
    rounding numeric NOT NULL,
    active boolean,
    uom_type character varying NOT NULL,
    measure_type character varying,
    create_uid integer,
    create_date timestamp without time zone,
    write_uid integer,
    write_date timestamp without time zone,
    CONSTRAINT uom_uom_factor_gt_zero CHECK ((factor <> (0)::numeric)),
    CONSTRAINT uom_uom_factor_reference_is_one CHECK (((((uom_type)::text = 'reference'::text) AND (factor = 1.0)) OR ((uom_type)::text <> 'reference'::text))),
    CONSTRAINT uom_uom_rounding_gt_zero CHECK ((rounding > (0)::numeric))
);


--
-- Name: TABLE uom_uom; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.uom_uom IS 'Product Unit of Measure';


--
-- Name: COLUMN uom_uom.name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.uom_uom.name IS 'Unit of Measure';


--
-- Name: COLUMN uom_uom.category_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.uom_uom.category_id IS 'Category';


--
-- Name: COLUMN uom_uom.factor; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.uom_uom.factor IS 'Ratio';


--
-- Name: COLUMN uom_uom.rounding; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.uom_uom.rounding IS 'Rounding Precision';


--
-- Name: COLUMN uom_uom.active; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.uom_uom.active IS 'Active';


--
-- Name: COLUMN uom_uom.uom_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.uom_uom.uom_type IS 'Type';


--
-- Name: COLUMN uom_uom.measure_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.uom_uom.measure_type IS 'Type of measurement category';


--
-- Name: COLUMN uom_uom.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.uom_uom.create_uid IS 'Created by';


--
-- Name: COLUMN uom_uom.create_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.uom_uom.create_date IS 'Created on';


--
-- Name: COLUMN uom_uom.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.uom_uom.write_uid IS 'Last Updated by';


--
-- Name: COLUMN uom_uom.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.uom_uom.write_date IS 'Last Updated on';


--
-- Name: CONSTRAINT uom_uom_factor_gt_zero ON uom_uom; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON CONSTRAINT uom_uom_factor_gt_zero ON public.uom_uom IS 'CHECK (factor!=0)';


--
-- Name: CONSTRAINT uom_uom_factor_reference_is_one ON uom_uom; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON CONSTRAINT uom_uom_factor_reference_is_one ON public.uom_uom IS 'CHECK((uom_type = ''reference'' AND factor = 1.0) OR (uom_type != ''reference''))';


--
-- Name: CONSTRAINT uom_uom_rounding_gt_zero ON uom_uom; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON CONSTRAINT uom_uom_rounding_gt_zero ON public.uom_uom IS 'CHECK (rounding>0)';


--
-- Name: account_tax; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.account_tax (
    id integer NOT NULL,
    name character varying NOT NULL,
    type_tax_use character varying NOT NULL,
    amount_type character varying NOT NULL,
    active boolean,
    company_id integer NOT NULL,
    sequence integer NOT NULL,
    amount numeric NOT NULL,
    account_id integer,
    refund_account_id integer,
    description character varying,
    price_include boolean,
    include_base_amount boolean,
    analytic boolean,
    tax_group_id integer NOT NULL,
    tax_exigibility character varying,
    cash_basis_account_id integer,
    cash_basis_base_account_id integer,
    create_uid integer,
    create_date timestamp without time zone,
    write_uid integer,
    write_date timestamp without time zone
);


--
-- Name: TABLE account_tax; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.account_tax IS 'Tax';


--
-- Name: COLUMN account_tax.name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.name IS 'Tax Name';


--
-- Name: COLUMN account_tax.type_tax_use; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.type_tax_use IS 'Tax Scope';


--
-- Name: COLUMN account_tax.amount_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.amount_type IS 'Tax Computation';


--
-- Name: COLUMN account_tax.active; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.active IS 'Active';


--
-- Name: COLUMN account_tax.company_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.company_id IS 'Company';


--
-- Name: COLUMN account_tax.sequence; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.sequence IS 'Sequence';


--
-- Name: COLUMN account_tax.amount; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.amount IS 'Amount';


--
-- Name: COLUMN account_tax.account_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.account_id IS 'Tax Account';


--
-- Name: COLUMN account_tax.refund_account_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.refund_account_id IS 'Tax Account on Credit Notes';


--
-- Name: COLUMN account_tax.description; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.description IS 'Label on Invoices';


--
-- Name: COLUMN account_tax.price_include; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.price_include IS 'Included in Price';


--
-- Name: COLUMN account_tax.include_base_amount; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.include_base_amount IS 'Affect Base of Subsequent Taxes';


--
-- Name: COLUMN account_tax.analytic; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.analytic IS 'Include in Analytic Cost';


--
-- Name: COLUMN account_tax.tax_group_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.tax_group_id IS 'Tax Group';


--
-- Name: COLUMN account_tax.tax_exigibility; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.tax_exigibility IS 'Tax Due';


--
-- Name: COLUMN account_tax.cash_basis_account_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.cash_basis_account_id IS 'Tax Received Account';


--
-- Name: COLUMN account_tax.cash_basis_base_account_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.cash_basis_base_account_id IS 'Base Tax Received Account';


--
-- Name: COLUMN account_tax.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.create_uid IS 'Created by';


--
-- Name: COLUMN account_tax.create_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.create_date IS 'Created on';


--
-- Name: COLUMN account_tax.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.write_uid IS 'Last Updated by';


--
-- Name: COLUMN account_tax.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.account_tax.write_date IS 'Last Updated on';


--
-- Name: account_tax_filiation_rel; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.account_tax_filiation_rel (
    parent_tax integer NOT NULL,
    child_tax integer NOT NULL
);


--
-- Name: TABLE account_tax_filiation_rel; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.account_tax_filiation_rel IS 'RELATION BETWEEN account_tax AND account_tax';


--
-- Name: account_tax_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.account_tax_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: account_tax_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.account_tax_id_seq OWNED BY public.account_tax.id;


--
-- Name: fixture_expected_price; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.fixture_expected_price (
    product_id integer NOT NULL,
    price_incl numeric NOT NULL
);


--
-- Name: fixture_meta; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.fixture_meta (
    generated_at timestamp without time zone NOT NULL
);


--
-- Name: ir_attachment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ir_attachment (
    id integer NOT NULL,
    name character varying NOT NULL,
    datas_fname character varying,
    description text,
    res_name character varying,
    res_model character varying,
    res_model_name character varying,
    res_field character varying,
    res_id integer,
    company_id integer,
    type character varying NOT NULL,
    url character varying(1024),
    public boolean,
    access_token character varying,
    db_datas bytea,
    store_fname character varying,
    file_size integer,
    checksum character varying(40),
    mimetype character varying,
    index_content text,
    active boolean,
    create_uid integer,
    create_date timestamp without time zone,
    write_uid integer,
    write_date timestamp without time zone
);


--
-- Name: TABLE ir_attachment; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ir_attachment IS 'Attachment';


--
-- Name: COLUMN ir_attachment.name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.name IS 'Name';


--
-- Name: COLUMN ir_attachment.datas_fname; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.datas_fname IS 'Filename';


--
-- Name: COLUMN ir_attachment.description; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.description IS 'Description';


--
-- Name: COLUMN ir_attachment.res_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.res_name IS 'Resource Name';


--
-- Name: COLUMN ir_attachment.res_model; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.res_model IS 'Resource Model';


--
-- Name: COLUMN ir_attachment.res_model_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.res_model_name IS 'Res Model Name';


--
-- Name: COLUMN ir_attachment.res_field; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.res_field IS 'Resource Field';


--
-- Name: COLUMN ir_attachment.res_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.res_id IS 'Resource ID';


--
-- Name: COLUMN ir_attachment.company_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.company_id IS 'Company';


--
-- Name: COLUMN ir_attachment.type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.type IS 'Type';


--
-- Name: COLUMN ir_attachment.url; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.url IS 'Url';


--
-- Name: COLUMN ir_attachment.public; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.public IS 'Is public document';


--
-- Name: COLUMN ir_attachment.access_token; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.access_token IS 'Access Token';


--
-- Name: COLUMN ir_attachment.db_datas; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.db_datas IS 'Database Data';


--
-- Name: COLUMN ir_attachment.store_fname; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.store_fname IS 'Stored Filename';


--
-- Name: COLUMN ir_attachment.file_size; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.file_size IS 'File Size';


--
-- Name: COLUMN ir_attachment.checksum; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.checksum IS 'Checksum/SHA1';


--
-- Name: COLUMN ir_attachment.mimetype; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.mimetype IS 'Mime Type';


--
-- Name: COLUMN ir_attachment.index_content; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.index_content IS 'Indexed Content';


--
-- Name: COLUMN ir_attachment.active; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.active IS 'Active';


--
-- Name: COLUMN ir_attachment.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.create_uid IS 'Created by';


--
-- Name: COLUMN ir_attachment.create_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.create_date IS 'Created on';


--
-- Name: COLUMN ir_attachment.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.write_uid IS 'Last Updated by';


--
-- Name: COLUMN ir_attachment.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_attachment.write_date IS 'Last Updated on';


--
-- Name: ir_attachment_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.ir_attachment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: ir_attachment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.ir_attachment_id_seq OWNED BY public.ir_attachment.id;


--
-- Name: ir_module_module; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ir_module_module (
    id integer NOT NULL,
    create_uid integer,
    create_date timestamp without time zone,
    write_date timestamp without time zone,
    write_uid integer,
    website character varying,
    summary character varying,
    name character varying NOT NULL,
    author character varying,
    icon character varying,
    state character varying(16),
    latest_version character varying,
    shortdesc character varying,
    category_id integer,
    description text,
    application boolean DEFAULT false,
    demo boolean DEFAULT false,
    web boolean DEFAULT false,
    license character varying(32),
    sequence integer DEFAULT 100,
    auto_install boolean DEFAULT false,
    to_buy boolean DEFAULT false,
    maintainer character varying,
    contributors text,
    published_version character varying,
    url character varying,
    menus_by_module text,
    reports_by_module text,
    views_by_module text
);


--
-- Name: COLUMN ir_module_module.maintainer; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_module_module.maintainer IS 'Maintainer';


--
-- Name: COLUMN ir_module_module.contributors; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_module_module.contributors IS 'Contributors';


--
-- Name: COLUMN ir_module_module.published_version; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_module_module.published_version IS 'Published Version';


--
-- Name: COLUMN ir_module_module.url; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_module_module.url IS 'URL';


--
-- Name: COLUMN ir_module_module.menus_by_module; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_module_module.menus_by_module IS 'Menus';


--
-- Name: COLUMN ir_module_module.reports_by_module; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_module_module.reports_by_module IS 'Reports';


--
-- Name: COLUMN ir_module_module.views_by_module; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_module_module.views_by_module IS 'Views';


--
-- Name: ir_module_module_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.ir_module_module_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: ir_module_module_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.ir_module_module_id_seq OWNED BY public.ir_module_module.id;


--
-- Name: ir_translation; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ir_translation (
    id integer NOT NULL,
    name character varying NOT NULL,
    res_id integer,
    lang character varying,
    type character varying,
    src text,
    value text,
    module character varying,
    state character varying,
    comments text
);


--
-- Name: TABLE ir_translation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.ir_translation IS 'Translation';


--
-- Name: COLUMN ir_translation.name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_translation.name IS 'Translated field';


--
-- Name: COLUMN ir_translation.res_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_translation.res_id IS 'Record ID';


--
-- Name: COLUMN ir_translation.lang; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_translation.lang IS 'Language';


--
-- Name: COLUMN ir_translation.type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_translation.type IS 'Type';


--
-- Name: COLUMN ir_translation.src; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_translation.src IS 'Internal Source';


--
-- Name: COLUMN ir_translation.value; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_translation.value IS 'Translation Value';


--
-- Name: COLUMN ir_translation.module; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_translation.module IS 'Module';


--
-- Name: COLUMN ir_translation.state; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_translation.state IS 'Status';


--
-- Name: COLUMN ir_translation.comments; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.ir_translation.comments IS 'Translation comments';


--
-- Name: ir_translation_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.ir_translation_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: ir_translation_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.ir_translation_id_seq OWNED BY public.ir_translation.id;


--
-- Name: pos_category; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pos_category (
    id integer NOT NULL,
    name character varying NOT NULL,
    parent_id integer,
    sequence integer,
    create_uid integer,
    create_date timestamp without time zone,
    write_uid integer,
    write_date timestamp without time zone
);


--
-- Name: TABLE pos_category; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.pos_category IS 'Point of Sale Category';


--
-- Name: COLUMN pos_category.name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_category.name IS 'Name';


--
-- Name: COLUMN pos_category.parent_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_category.parent_id IS 'Parent Category';


--
-- Name: COLUMN pos_category.sequence; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_category.sequence IS 'Sequence';


--
-- Name: COLUMN pos_category.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_category.create_uid IS 'Created by';


--
-- Name: COLUMN pos_category.create_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_category.create_date IS 'Created on';


--
-- Name: COLUMN pos_category.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_category.write_uid IS 'Last Updated by';


--
-- Name: COLUMN pos_category.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_category.write_date IS 'Last Updated on';


--
-- Name: pos_category_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pos_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pos_category_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pos_category_id_seq OWNED BY public.pos_category.id;


--
-- Name: pos_config; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pos_config (
    id integer NOT NULL,
    name character varying NOT NULL,
    picking_type_id integer,
    stock_location_id integer NOT NULL,
    journal_id integer,
    invoice_journal_id integer,
    iface_cashdrawer boolean,
    iface_payment_terminal boolean,
    iface_electronic_scale boolean,
    iface_vkeyboard boolean,
    iface_customer_facing_display boolean,
    iface_print_via_proxy boolean,
    iface_scan_via_proxy boolean,
    iface_big_scrollbars boolean,
    iface_print_auto boolean,
    iface_print_skip_screen boolean,
    iface_precompute_cash boolean,
    iface_tax_included character varying NOT NULL,
    iface_start_categ_id integer,
    iface_display_categ_images boolean,
    restrict_price_control boolean,
    cash_control boolean,
    receipt_header text,
    receipt_footer text,
    proxy_ip character varying(45),
    active boolean,
    uuid character varying,
    sequence_id integer,
    sequence_line_id integer,
    group_by boolean,
    pricelist_id integer NOT NULL,
    company_id integer NOT NULL,
    barcode_nomenclature_id integer,
    group_pos_manager_id integer,
    group_pos_user_id integer,
    iface_tipproduct boolean,
    tip_product_id integer,
    default_fiscal_position_id integer,
    customer_facing_display_html text,
    use_pricelist boolean,
    tax_regime boolean,
    tax_regime_selection boolean,
    barcode_scanner boolean,
    start_category boolean,
    module_account boolean,
    module_pos_restaurant boolean,
    module_pos_discount boolean,
    module_pos_loyalty boolean,
    module_pos_mercury boolean,
    module_pos_reprint boolean,
    is_posbox boolean,
    is_header_or_footer boolean,
    create_uid integer,
    create_date timestamp without time zone,
    write_uid integer,
    write_date timestamp without time zone,
    rounding_method integer,
    cash_rounding boolean,
    only_round_cash_method boolean
);


--
-- Name: TABLE pos_config; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.pos_config IS 'Point of Sale Configuration';


--
-- Name: COLUMN pos_config.name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.name IS 'Point of Sale Name';


--
-- Name: COLUMN pos_config.picking_type_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.picking_type_id IS 'Operation Type';


--
-- Name: COLUMN pos_config.stock_location_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.stock_location_id IS 'Stock Location';


--
-- Name: COLUMN pos_config.journal_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.journal_id IS 'Sales Journal';


--
-- Name: COLUMN pos_config.invoice_journal_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.invoice_journal_id IS 'Invoice Journal';


--
-- Name: COLUMN pos_config.iface_cashdrawer; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.iface_cashdrawer IS 'Cashdrawer';


--
-- Name: COLUMN pos_config.iface_payment_terminal; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.iface_payment_terminal IS 'Payment Terminal';


--
-- Name: COLUMN pos_config.iface_electronic_scale; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.iface_electronic_scale IS 'Electronic Scale';


--
-- Name: COLUMN pos_config.iface_vkeyboard; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.iface_vkeyboard IS 'Virtual KeyBoard';


--
-- Name: COLUMN pos_config.iface_customer_facing_display; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.iface_customer_facing_display IS 'Customer Facing Display';


--
-- Name: COLUMN pos_config.iface_print_via_proxy; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.iface_print_via_proxy IS 'Print via Proxy';


--
-- Name: COLUMN pos_config.iface_scan_via_proxy; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.iface_scan_via_proxy IS 'Scan via Proxy';


--
-- Name: COLUMN pos_config.iface_big_scrollbars; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.iface_big_scrollbars IS 'Large Scrollbars';


--
-- Name: COLUMN pos_config.iface_print_auto; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.iface_print_auto IS 'Automatic Receipt Printing';


--
-- Name: COLUMN pos_config.iface_print_skip_screen; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.iface_print_skip_screen IS 'Skip Preview Screen';


--
-- Name: COLUMN pos_config.iface_precompute_cash; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.iface_precompute_cash IS 'Prefill Cash Payment';


--
-- Name: COLUMN pos_config.iface_tax_included; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.iface_tax_included IS 'Tax Display';


--
-- Name: COLUMN pos_config.iface_start_categ_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.iface_start_categ_id IS 'Initial Category';


--
-- Name: COLUMN pos_config.iface_display_categ_images; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.iface_display_categ_images IS 'Display Category Pictures';


--
-- Name: COLUMN pos_config.restrict_price_control; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.restrict_price_control IS 'Restrict Price Modifications to Managers';


--
-- Name: COLUMN pos_config.cash_control; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.cash_control IS 'Cash Control';


--
-- Name: COLUMN pos_config.receipt_header; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.receipt_header IS 'Receipt Header';


--
-- Name: COLUMN pos_config.receipt_footer; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.receipt_footer IS 'Receipt Footer';


--
-- Name: COLUMN pos_config.proxy_ip; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.proxy_ip IS 'IP Address';


--
-- Name: COLUMN pos_config.active; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.active IS 'Active';


--
-- Name: COLUMN pos_config.uuid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.uuid IS 'Uuid';


--
-- Name: COLUMN pos_config.sequence_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.sequence_id IS 'Order IDs Sequence';


--
-- Name: COLUMN pos_config.sequence_line_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.sequence_line_id IS 'Order Line IDs Sequence';


--
-- Name: COLUMN pos_config.group_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.group_by IS 'Group Journal Items';


--
-- Name: COLUMN pos_config.pricelist_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.pricelist_id IS 'Default Pricelist';


--
-- Name: COLUMN pos_config.company_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.company_id IS 'Company';


--
-- Name: COLUMN pos_config.barcode_nomenclature_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.barcode_nomenclature_id IS 'Barcode Nomenclature';


--
-- Name: COLUMN pos_config.group_pos_manager_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.group_pos_manager_id IS 'Point of Sale Manager Group';


--
-- Name: COLUMN pos_config.group_pos_user_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.group_pos_user_id IS 'Point of Sale User Group';


--
-- Name: COLUMN pos_config.iface_tipproduct; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.iface_tipproduct IS 'Product tips';


--
-- Name: COLUMN pos_config.tip_product_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.tip_product_id IS 'Tip Product';


--
-- Name: COLUMN pos_config.default_fiscal_position_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.default_fiscal_position_id IS 'Default Fiscal Position';


--
-- Name: COLUMN pos_config.customer_facing_display_html; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.customer_facing_display_html IS 'Customer facing display content';


--
-- Name: COLUMN pos_config.use_pricelist; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.use_pricelist IS 'Use a pricelist.';


--
-- Name: COLUMN pos_config.tax_regime; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.tax_regime IS 'Tax Regime';


--
-- Name: COLUMN pos_config.tax_regime_selection; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.tax_regime_selection IS 'Tax Regime Selection value';


--
-- Name: COLUMN pos_config.barcode_scanner; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.barcode_scanner IS 'Barcode Scanner';


--
-- Name: COLUMN pos_config.start_category; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.start_category IS 'Set Start Category';


--
-- Name: COLUMN pos_config.module_account; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.module_account IS 'Invoicing';


--
-- Name: COLUMN pos_config.module_pos_restaurant; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.module_pos_restaurant IS 'Is a Bar/Restaurant';


--
-- Name: COLUMN pos_config.module_pos_discount; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.module_pos_discount IS 'Global Discounts';


--
-- Name: COLUMN pos_config.module_pos_loyalty; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.module_pos_loyalty IS 'Loyalty Program';


--
-- Name: COLUMN pos_config.module_pos_mercury; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.module_pos_mercury IS 'Integrated Card Payments';


--
-- Name: COLUMN pos_config.module_pos_reprint; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.module_pos_reprint IS 'Reprint Receipt';


--
-- Name: COLUMN pos_config.is_posbox; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.is_posbox IS 'PosBox';


--
-- Name: COLUMN pos_config.is_header_or_footer; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.is_header_or_footer IS 'Header & Footer';


--
-- Name: COLUMN pos_config.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.create_uid IS 'Created by';


--
-- Name: COLUMN pos_config.create_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.create_date IS 'Created on';


--
-- Name: COLUMN pos_config.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.write_uid IS 'Last Updated by';


--
-- Name: COLUMN pos_config.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.write_date IS 'Last Updated on';


--
-- Name: COLUMN pos_config.rounding_method; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.rounding_method IS 'Cash rounding';


--
-- Name: COLUMN pos_config.cash_rounding; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.cash_rounding IS 'Cash Rounding';


--
-- Name: COLUMN pos_config.only_round_cash_method; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_config.only_round_cash_method IS 'Only apply rounding on cash';


--
-- Name: pos_config_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pos_config_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pos_config_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pos_config_id_seq OWNED BY public.pos_config.id;


--
-- Name: pos_order; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pos_order (
    id integer NOT NULL,
    name character varying NOT NULL,
    company_id integer NOT NULL,
    date_order timestamp without time zone,
    user_id integer,
    amount_tax numeric NOT NULL,
    amount_total numeric NOT NULL,
    amount_paid numeric NOT NULL,
    amount_return numeric NOT NULL,
    pricelist_id integer NOT NULL,
    partner_id integer,
    sequence_number integer,
    session_id integer NOT NULL,
    state character varying,
    invoice_id integer,
    account_move integer,
    picking_id integer,
    location_id integer,
    note text,
    nb_print integer,
    pos_reference character varying,
    sale_journal integer,
    fiscal_position_id integer,
    create_uid integer,
    create_date timestamp without time zone,
    write_uid integer,
    write_date timestamp without time zone
);


--
-- Name: TABLE pos_order; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.pos_order IS 'Point of Sale Orders';


--
-- Name: COLUMN pos_order.name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.name IS 'Order Ref';


--
-- Name: COLUMN pos_order.company_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.company_id IS 'Company';


--
-- Name: COLUMN pos_order.date_order; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.date_order IS 'Order Date';


--
-- Name: COLUMN pos_order.user_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.user_id IS 'Salesperson';


--
-- Name: COLUMN pos_order.amount_tax; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.amount_tax IS 'Taxes';


--
-- Name: COLUMN pos_order.amount_total; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.amount_total IS 'Total';


--
-- Name: COLUMN pos_order.amount_paid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.amount_paid IS 'Paid';


--
-- Name: COLUMN pos_order.amount_return; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.amount_return IS 'Returned';


--
-- Name: COLUMN pos_order.pricelist_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.pricelist_id IS 'Pricelist';


--
-- Name: COLUMN pos_order.partner_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.partner_id IS 'Customer';


--
-- Name: COLUMN pos_order.sequence_number; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.sequence_number IS 'Sequence Number';


--
-- Name: COLUMN pos_order.session_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.session_id IS 'Session';


--
-- Name: COLUMN pos_order.state; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.state IS 'Status';


--
-- Name: COLUMN pos_order.invoice_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.invoice_id IS 'Invoice';


--
-- Name: COLUMN pos_order.account_move; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.account_move IS 'Journal Entry';


--
-- Name: COLUMN pos_order.picking_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.picking_id IS 'Picking';


--
-- Name: COLUMN pos_order.location_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.location_id IS 'Location';


--
-- Name: COLUMN pos_order.note; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.note IS 'Internal Notes';


--
-- Name: COLUMN pos_order.nb_print; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.nb_print IS 'Number of Print';


--
-- Name: COLUMN pos_order.pos_reference; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.pos_reference IS 'Receipt Ref';


--
-- Name: COLUMN pos_order.sale_journal; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.sale_journal IS 'Sales Journal';


--
-- Name: COLUMN pos_order.fiscal_position_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.fiscal_position_id IS 'Fiscal Position';


--
-- Name: COLUMN pos_order.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.create_uid IS 'Created by';


--
-- Name: COLUMN pos_order.create_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.create_date IS 'Created on';


--
-- Name: COLUMN pos_order.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.write_uid IS 'Last Updated by';


--
-- Name: COLUMN pos_order.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order.write_date IS 'Last Updated on';


--
-- Name: pos_order_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pos_order_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pos_order_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pos_order_id_seq OWNED BY public.pos_order.id;


--
-- Name: pos_order_line; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pos_order_line (
    id integer NOT NULL,
    company_id integer NOT NULL,
    name character varying NOT NULL,
    notice character varying,
    product_id integer NOT NULL,
    price_unit numeric,
    qty numeric,
    price_subtotal numeric NOT NULL,
    price_subtotal_incl numeric NOT NULL,
    discount numeric,
    order_id integer,
    create_uid integer,
    create_date timestamp without time zone,
    write_uid integer,
    write_date timestamp without time zone
);


--
-- Name: TABLE pos_order_line; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.pos_order_line IS 'Point of Sale Order Lines';


--
-- Name: COLUMN pos_order_line.company_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order_line.company_id IS 'Company';


--
-- Name: COLUMN pos_order_line.name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order_line.name IS 'Line No';


--
-- Name: COLUMN pos_order_line.notice; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order_line.notice IS 'Discount Notice';


--
-- Name: COLUMN pos_order_line.product_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order_line.product_id IS 'Product';


--
-- Name: COLUMN pos_order_line.price_unit; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order_line.price_unit IS 'Unit Price';


--
-- Name: COLUMN pos_order_line.qty; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order_line.qty IS 'Quantity';


--
-- Name: COLUMN pos_order_line.price_subtotal; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order_line.price_subtotal IS 'Subtotal w/o Tax';


--
-- Name: COLUMN pos_order_line.price_subtotal_incl; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order_line.price_subtotal_incl IS 'Subtotal';


--
-- Name: COLUMN pos_order_line.discount; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order_line.discount IS 'Discount (%)';


--
-- Name: COLUMN pos_order_line.order_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order_line.order_id IS 'Order Ref';


--
-- Name: COLUMN pos_order_line.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order_line.create_uid IS 'Created by';


--
-- Name: COLUMN pos_order_line.create_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order_line.create_date IS 'Created on';


--
-- Name: COLUMN pos_order_line.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order_line.write_uid IS 'Last Updated by';


--
-- Name: COLUMN pos_order_line.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pos_order_line.write_date IS 'Last Updated on';


--
-- Name: pos_order_line_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pos_order_line_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pos_order_line_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pos_order_line_id_seq OWNED BY public.pos_order_line.id;


--
-- Name: product_category; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_category (
    id integer NOT NULL,
    parent_path character varying,
    name character varying NOT NULL,
    complete_name character varying,
    parent_id integer,
    create_uid integer,
    create_date timestamp without time zone,
    write_uid integer,
    write_date timestamp without time zone,
    removal_strategy_id integer
);


--
-- Name: TABLE product_category; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.product_category IS 'Product Category';


--
-- Name: COLUMN product_category.name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_category.name IS 'Name';


--
-- Name: COLUMN product_category.complete_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_category.complete_name IS 'Complete Name';


--
-- Name: COLUMN product_category.parent_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_category.parent_id IS 'Parent Category';


--
-- Name: COLUMN product_category.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_category.create_uid IS 'Created by';


--
-- Name: COLUMN product_category.create_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_category.create_date IS 'Created on';


--
-- Name: COLUMN product_category.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_category.write_uid IS 'Last Updated by';


--
-- Name: COLUMN product_category.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_category.write_date IS 'Last Updated on';


--
-- Name: COLUMN product_category.removal_strategy_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_category.removal_strategy_id IS 'Force Removal Strategy';


--
-- Name: product_category_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: product_category_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_category_id_seq OWNED BY public.product_category.id;


--
-- Name: product_label; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_label (
    id integer NOT NULL,
    name character varying NOT NULL,
    code character varying NOT NULL,
    active boolean,
    create_uid integer,
    create_date timestamp without time zone,
    write_uid integer,
    write_date timestamp without time zone
);


--
-- Name: TABLE product_label; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.product_label IS 'Product label';


--
-- Name: COLUMN product_label.name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_label.name IS 'Name';


--
-- Name: COLUMN product_label.code; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_label.code IS 'Code';


--
-- Name: COLUMN product_label.active; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_label.active IS 'Active';


--
-- Name: COLUMN product_label.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_label.create_uid IS 'Created by';


--
-- Name: COLUMN product_label.create_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_label.create_date IS 'Created on';


--
-- Name: COLUMN product_label.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_label.write_uid IS 'Last Updated by';


--
-- Name: COLUMN product_label.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_label.write_date IS 'Last Updated on';


--
-- Name: product_label_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_label_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: product_label_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_label_id_seq OWNED BY public.product_label.id;


--
-- Name: product_label_product_rel; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_label_product_rel (
    product_template_id integer NOT NULL,
    product_label_id integer NOT NULL
);


--
-- Name: TABLE product_label_product_rel; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.product_label_product_rel IS 'RELATION BETWEEN product_template AND product_label';


--
-- Name: product_pricelist_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_pricelist_item (
    id integer NOT NULL,
    product_tmpl_id integer,
    product_id integer,
    categ_id integer,
    min_quantity integer,
    applied_on character varying NOT NULL,
    base character varying NOT NULL,
    base_pricelist_id integer,
    pricelist_id integer,
    price_surcharge numeric,
    price_discount numeric,
    price_round numeric,
    price_min_margin numeric,
    price_max_margin numeric,
    company_id integer,
    currency_id integer,
    date_start date,
    date_end date,
    compute_price character varying,
    fixed_price numeric,
    percent_price double precision,
    create_uid integer,
    create_date timestamp without time zone,
    write_uid integer,
    write_date timestamp without time zone
);


--
-- Name: TABLE product_pricelist_item; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.product_pricelist_item IS 'Pricelist Item';


--
-- Name: COLUMN product_pricelist_item.product_tmpl_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.product_tmpl_id IS 'Product Template';


--
-- Name: COLUMN product_pricelist_item.product_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.product_id IS 'Product';


--
-- Name: COLUMN product_pricelist_item.categ_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.categ_id IS 'Product Category';


--
-- Name: COLUMN product_pricelist_item.min_quantity; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.min_quantity IS 'Min. Quantity';


--
-- Name: COLUMN product_pricelist_item.applied_on; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.applied_on IS 'Apply On';


--
-- Name: COLUMN product_pricelist_item.base; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.base IS 'Based on';


--
-- Name: COLUMN product_pricelist_item.base_pricelist_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.base_pricelist_id IS 'Other Pricelist';


--
-- Name: COLUMN product_pricelist_item.pricelist_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.pricelist_id IS 'Pricelist';


--
-- Name: COLUMN product_pricelist_item.price_surcharge; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.price_surcharge IS 'Price Surcharge';


--
-- Name: COLUMN product_pricelist_item.price_discount; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.price_discount IS 'Price Discount';


--
-- Name: COLUMN product_pricelist_item.price_round; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.price_round IS 'Price Rounding';


--
-- Name: COLUMN product_pricelist_item.price_min_margin; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.price_min_margin IS 'Min. Price Margin';


--
-- Name: COLUMN product_pricelist_item.price_max_margin; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.price_max_margin IS 'Max. Price Margin';


--
-- Name: COLUMN product_pricelist_item.company_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.company_id IS 'Company';


--
-- Name: COLUMN product_pricelist_item.currency_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.currency_id IS 'Currency';


--
-- Name: COLUMN product_pricelist_item.date_start; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.date_start IS 'Start Date';


--
-- Name: COLUMN product_pricelist_item.date_end; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.date_end IS 'End Date';


--
-- Name: COLUMN product_pricelist_item.compute_price; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.compute_price IS 'Compute Price';


--
-- Name: COLUMN product_pricelist_item.fixed_price; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.fixed_price IS 'Fixed Price';


--
-- Name: COLUMN product_pricelist_item.percent_price; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.percent_price IS 'Percentage Price';


--
-- Name: COLUMN product_pricelist_item.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.create_uid IS 'Created by';


--
-- Name: COLUMN product_pricelist_item.create_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.create_date IS 'Created on';


--
-- Name: COLUMN product_pricelist_item.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.write_uid IS 'Last Updated by';


--
-- Name: COLUMN product_pricelist_item.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product_pricelist_item.write_date IS 'Last Updated on';


--
-- Name: product_pricelist_item_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_pricelist_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: product_pricelist_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_pricelist_item_id_seq OWNED BY public.product_pricelist_item.id;


--
-- Name: product_product_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_product_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: product_product_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_product_id_seq OWNED BY public.product_product.id;


--
-- Name: product_taxes_rel; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_taxes_rel (
    prod_id integer NOT NULL,
    tax_id integer NOT NULL
);


--
-- Name: TABLE product_taxes_rel; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.product_taxes_rel IS 'RELATION BETWEEN product_template AND account_tax';


--
-- Name: product_template_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_template_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: product_template_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_template_id_seq OWNED BY public.product_template.id;


--
-- Name: stock_location; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.stock_location (
    id integer NOT NULL,
    parent_path character varying,
    name character varying NOT NULL,
    complete_name character varying,
    active boolean,
    usage character varying NOT NULL,
    location_id integer,
    partner_id integer,
    comment text,
    posx integer,
    posy integer,
    posz integer,
    company_id integer,
    scrap_location boolean,
    return_location boolean,
    removal_strategy_id integer,
    putaway_strategy_id integer,
    barcode character varying,
    create_uid integer,
    create_date timestamp without time zone,
    write_uid integer,
    write_date timestamp without time zone,
    valuation_in_account_id integer,
    valuation_out_account_id integer
);


--
-- Name: TABLE stock_location; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.stock_location IS 'Inventory Locations';


--
-- Name: COLUMN stock_location.name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.name IS 'Location Name';


--
-- Name: COLUMN stock_location.complete_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.complete_name IS 'Full Location Name';


--
-- Name: COLUMN stock_location.active; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.active IS 'Active';


--
-- Name: COLUMN stock_location.usage; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.usage IS 'Location Type';


--
-- Name: COLUMN stock_location.location_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.location_id IS 'Parent Location';


--
-- Name: COLUMN stock_location.partner_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.partner_id IS 'Owner';


--
-- Name: COLUMN stock_location.comment; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.comment IS 'Additional Information';


--
-- Name: COLUMN stock_location.posx; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.posx IS 'Corridor (X)';


--
-- Name: COLUMN stock_location.posy; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.posy IS 'Shelves (Y)';


--
-- Name: COLUMN stock_location.posz; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.posz IS 'Height (Z)';


--
-- Name: COLUMN stock_location.company_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.company_id IS 'Company';


--
-- Name: COLUMN stock_location.scrap_location; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.scrap_location IS 'Is a Scrap Location?';


--
-- Name: COLUMN stock_location.return_location; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.return_location IS 'Is a Return Location?';


--
-- Name: COLUMN stock_location.removal_strategy_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.removal_strategy_id IS 'Removal Strategy';


--
-- Name: COLUMN stock_location.putaway_strategy_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.putaway_strategy_id IS 'Put Away Strategy';


--
-- Name: COLUMN stock_location.barcode; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.barcode IS 'Barcode';


--
-- Name: COLUMN stock_location.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.create_uid IS 'Created by';


--
-- Name: COLUMN stock_location.create_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.create_date IS 'Created on';


--
-- Name: COLUMN stock_location.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.write_uid IS 'Last Updated by';


--
-- Name: COLUMN stock_location.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.write_date IS 'Last Updated on';


--
-- Name: COLUMN stock_location.valuation_in_account_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.valuation_in_account_id IS 'Stock Valuation Account (Incoming)';


--
-- Name: COLUMN stock_location.valuation_out_account_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_location.valuation_out_account_id IS 'Stock Valuation Account (Outgoing)';


--
-- Name: stock_quant; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.stock_quant (
    id integer NOT NULL,
    product_id integer NOT NULL,
    company_id integer,
    location_id integer NOT NULL,
    lot_id integer,
    package_id integer,
    owner_id integer,
    quantity double precision NOT NULL,
    reserved_quantity double precision NOT NULL,
    in_date timestamp without time zone,
    create_uid integer,
    create_date timestamp without time zone,
    write_uid integer,
    write_date timestamp without time zone
);


--
-- Name: TABLE stock_quant; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.stock_quant IS 'Quants';


--
-- Name: COLUMN stock_quant.product_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_quant.product_id IS 'Product';


--
-- Name: COLUMN stock_quant.company_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_quant.company_id IS 'Company';


--
-- Name: COLUMN stock_quant.location_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_quant.location_id IS 'Location';


--
-- Name: COLUMN stock_quant.lot_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_quant.lot_id IS 'Lot/Serial Number';


--
-- Name: COLUMN stock_quant.package_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_quant.package_id IS 'Package';


--
-- Name: COLUMN stock_quant.owner_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_quant.owner_id IS 'Owner';


--
-- Name: COLUMN stock_quant.quantity; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_quant.quantity IS 'Quantity';


--
-- Name: COLUMN stock_quant.reserved_quantity; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_quant.reserved_quantity IS 'Reserved Quantity';


--
-- Name: COLUMN stock_quant.in_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_quant.in_date IS 'Incoming Date';


--
-- Name: COLUMN stock_quant.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_quant.create_uid IS 'Created by';


--
-- Name: COLUMN stock_quant.create_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_quant.create_date IS 'Created on';


--
-- Name: COLUMN stock_quant.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_quant.write_uid IS 'Last Updated by';


--
-- Name: COLUMN stock_quant.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.stock_quant.write_date IS 'Last Updated on';


--
-- Name: res_company_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.res_company_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: res_company_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.res_company_id_seq OWNED BY public.res_company.id;


--
-- Name: res_currency; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.res_currency (
    id integer NOT NULL,
    name character varying NOT NULL,
    symbol character varying NOT NULL,
    rounding numeric,
    decimal_places integer,
    active boolean,
    "position" character varying,
    currency_unit_label character varying,
    currency_subunit_label character varying,
    create_uid integer,
    create_date timestamp without time zone,
    write_uid integer,
    write_date timestamp without time zone,
    CONSTRAINT res_currency_rounding_gt_zero CHECK ((rounding > (0)::numeric))
);


--
-- Name: COLUMN res_currency.rounding; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_currency.rounding IS 'Rounding Factor';


--
-- Name: COLUMN res_currency.decimal_places; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_currency.decimal_places IS 'Decimal Places';


--
-- Name: COLUMN res_currency.active; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_currency.active IS 'Active';


--
-- Name: COLUMN res_currency."position"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_currency."position" IS 'Symbol Position';


--
-- Name: COLUMN res_currency.currency_unit_label; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_currency.currency_unit_label IS 'Currency Unit';


--
-- Name: COLUMN res_currency.currency_subunit_label; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_currency.currency_subunit_label IS 'Currency Subunit';


--
-- Name: COLUMN res_currency.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_currency.create_uid IS 'Created by';


--
-- Name: COLUMN res_currency.create_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_currency.create_date IS 'Created on';


--
-- Name: COLUMN res_currency.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_currency.write_uid IS 'Last Updated by';


--
-- Name: COLUMN res_currency.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_currency.write_date IS 'Last Updated on';


--
-- Name: CONSTRAINT res_currency_rounding_gt_zero ON res_currency; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON CONSTRAINT res_currency_rounding_gt_zero ON public.res_currency IS 'CHECK (rounding>0)';


--
-- Name: res_currency_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.res_currency_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: res_currency_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.res_currency_id_seq OWNED BY public.res_currency.id;


--
-- Name: res_partner_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.res_partner_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: res_partner_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.res_partner_id_seq OWNED BY public.res_partner.id;


--
-- Name: res_users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.res_users (
    id integer NOT NULL,
    active boolean DEFAULT true,
    login character varying NOT NULL,
    password character varying,
    company_id integer NOT NULL,
    partner_id integer NOT NULL,
    create_date timestamp without time zone,
    signature text,
    action_id integer,
    share boolean,
    create_uid integer,
    write_uid integer,
    write_date timestamp without time zone,
    alias_id integer,
    notification_type character varying NOT NULL,
    odoobot_state character varying NOT NULL,
    pos_security_pin character varying(32)
);


--
-- Name: COLUMN res_users.signature; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_users.signature IS 'Signature';


--
-- Name: COLUMN res_users.action_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_users.action_id IS 'Home Action';


--
-- Name: COLUMN res_users.share; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_users.share IS 'Share User';


--
-- Name: COLUMN res_users.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_users.create_uid IS 'Created by';


--
-- Name: COLUMN res_users.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_users.write_uid IS 'Last Updated by';


--
-- Name: COLUMN res_users.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_users.write_date IS 'Last Updated on';


--
-- Name: COLUMN res_users.alias_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_users.alias_id IS 'Alias';


--
-- Name: COLUMN res_users.notification_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_users.notification_type IS 'Notification Management';


--
-- Name: COLUMN res_users.odoobot_state; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_users.odoobot_state IS 'OdooBot Status';


--
-- Name: COLUMN res_users.pos_security_pin; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.res_users.pos_security_pin IS 'Security PIN';


--
-- Name: res_users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.res_users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: res_users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.res_users_id_seq OWNED BY public.res_users.id;


--
-- Name: shift_registration; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.shift_registration (
    id integer NOT NULL,
    partner_id integer,
    shift_id integer,
    state character varying,
    exchange_state character varying,
    is_technical boolean,
    create_uid integer,
    create_date timestamp without time zone,
    write_uid integer,
    write_date timestamp without time zone
);


--
-- Name: TABLE shift_registration; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.shift_registration IS 'Shift registration';


--
-- Name: COLUMN shift_registration.partner_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shift_registration.partner_id IS 'Partner';


--
-- Name: COLUMN shift_registration.shift_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shift_registration.shift_id IS 'Shift';


--
-- Name: COLUMN shift_registration.state; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shift_registration.state IS 'State';


--
-- Name: COLUMN shift_registration.exchange_state; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shift_registration.exchange_state IS 'Exchange State';


--
-- Name: COLUMN shift_registration.is_technical; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shift_registration.is_technical IS 'Is Technical';


--
-- Name: COLUMN shift_registration.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shift_registration.create_uid IS 'Created by';


--
-- Name: COLUMN shift_registration.create_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shift_registration.create_date IS 'Created on';


--
-- Name: COLUMN shift_registration.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shift_registration.write_uid IS 'Last Updated by';


--
-- Name: COLUMN shift_registration.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shift_registration.write_date IS 'Last Updated on';


--
-- Name: shift_registration_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.shift_registration_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: shift_registration_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.shift_registration_id_seq OWNED BY public.shift_registration.id;


--
-- Name: shift_shift; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.shift_shift (
    id integer NOT NULL,
    name character varying,
    date_begin timestamp without time zone,
    date_end timestamp without time zone,
    state character varying,
    active boolean,
    create_uid integer,
    create_date timestamp without time zone,
    write_uid integer,
    write_date timestamp without time zone
);


--
-- Name: TABLE shift_shift; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.shift_shift IS 'Shift';


--
-- Name: COLUMN shift_shift.name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shift_shift.name IS 'Name';


--
-- Name: COLUMN shift_shift.date_begin; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shift_shift.date_begin IS 'Date Begin';


--
-- Name: COLUMN shift_shift.date_end; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shift_shift.date_end IS 'Date End';


--
-- Name: COLUMN shift_shift.state; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shift_shift.state IS 'State';


--
-- Name: COLUMN shift_shift.active; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shift_shift.active IS 'Active';


--
-- Name: COLUMN shift_shift.create_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shift_shift.create_uid IS 'Created by';


--
-- Name: COLUMN shift_shift.create_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shift_shift.create_date IS 'Created on';


--
-- Name: COLUMN shift_shift.write_uid; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shift_shift.write_uid IS 'Last Updated by';


--
-- Name: COLUMN shift_shift.write_date; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shift_shift.write_date IS 'Last Updated on';


--
-- Name: shift_shift_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.shift_shift_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: shift_shift_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.shift_shift_id_seq OWNED BY public.shift_shift.id;


--
-- Name: stock_location_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.stock_location_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: stock_location_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.stock_location_id_seq OWNED BY public.stock_location.id;


--
-- Name: stock_quant_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.stock_quant_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: stock_quant_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.stock_quant_id_seq OWNED BY public.stock_quant.id;


--
-- Name: uom_uom_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.uom_uom_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: uom_uom_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.uom_uom_id_seq OWNED BY public.uom_uom.id;


--
-- Name: account_tax id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.account_tax ALTER COLUMN id SET DEFAULT nextval('public.account_tax_id_seq'::regclass);


--
-- Name: ir_attachment id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ir_attachment ALTER COLUMN id SET DEFAULT nextval('public.ir_attachment_id_seq'::regclass);


--
-- Name: ir_module_module id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ir_module_module ALTER COLUMN id SET DEFAULT nextval('public.ir_module_module_id_seq'::regclass);


--
-- Name: ir_translation id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ir_translation ALTER COLUMN id SET DEFAULT nextval('public.ir_translation_id_seq'::regclass);


--
-- Name: pos_category id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pos_category ALTER COLUMN id SET DEFAULT nextval('public.pos_category_id_seq'::regclass);


--
-- Name: pos_config id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pos_config ALTER COLUMN id SET DEFAULT nextval('public.pos_config_id_seq'::regclass);


--
-- Name: pos_order id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pos_order ALTER COLUMN id SET DEFAULT nextval('public.pos_order_id_seq'::regclass);


--
-- Name: pos_order_line id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pos_order_line ALTER COLUMN id SET DEFAULT nextval('public.pos_order_line_id_seq'::regclass);


--
-- Name: product_category id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_category ALTER COLUMN id SET DEFAULT nextval('public.product_category_id_seq'::regclass);


--
-- Name: product_label id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_label ALTER COLUMN id SET DEFAULT nextval('public.product_label_id_seq'::regclass);


--
-- Name: product_pricelist_item id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_pricelist_item ALTER COLUMN id SET DEFAULT nextval('public.product_pricelist_item_id_seq'::regclass);


--
-- Name: product_product id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_product ALTER COLUMN id SET DEFAULT nextval('public.product_product_id_seq'::regclass);


--
-- Name: product_template id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_template ALTER COLUMN id SET DEFAULT nextval('public.product_template_id_seq'::regclass);


--
-- Name: res_company id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.res_company ALTER COLUMN id SET DEFAULT nextval('public.res_company_id_seq'::regclass);


--
-- Name: res_currency id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.res_currency ALTER COLUMN id SET DEFAULT nextval('public.res_currency_id_seq'::regclass);


--
-- Name: res_partner id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.res_partner ALTER COLUMN id SET DEFAULT nextval('public.res_partner_id_seq'::regclass);


--
-- Name: res_users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.res_users ALTER COLUMN id SET DEFAULT nextval('public.res_users_id_seq'::regclass);


--
-- Name: shift_registration id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shift_registration ALTER COLUMN id SET DEFAULT nextval('public.shift_registration_id_seq'::regclass);


--
-- Name: shift_shift id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shift_shift ALTER COLUMN id SET DEFAULT nextval('public.shift_shift_id_seq'::regclass);


--
-- Name: stock_location id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_location ALTER COLUMN id SET DEFAULT nextval('public.stock_location_id_seq'::regclass);


--
-- Name: stock_quant id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_quant ALTER COLUMN id SET DEFAULT nextval('public.stock_quant_id_seq'::regclass);


--
-- Name: uom_uom id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uom_uom ALTER COLUMN id SET DEFAULT nextval('public.uom_uom_id_seq'::regclass);


--
-- Data for Name: account_tax; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.account_tax (id, name, type_tax_use, amount_type, active, company_id, sequence, amount, account_id, refund_account_id, description, price_include, include_base_amount, analytic, tax_group_id, tax_exigibility, cash_basis_account_id, cash_basis_base_account_id, create_uid, create_date, write_uid, write_date) FROM stdin;
1	Taxe 15.00%	sale	percent	t	1	1	15.0000	14	14	15.00%	f	f	f	2	on_invoice	\N	\N	1	2026-12-31 07:24:25.594128	1	2026-12-31 07:24:25.594128
2	Taxe 15.00%	purchase	percent	t	1	1	15.0000	8	8	15.00%	f	f	f	2	on_invoice	\N	\N	1	2026-12-31 07:24:25.594128	1	2026-12-31 07:24:25.594128
3	TVA 5,5 % TTC	sale	percent	t	1	1	5.5000	\N	\N	\N	t	f	f	1	on_invoice	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
4	TVA 20 %	sale	percent	t	1	2	20.0000	\N	\N	\N	f	f	f	1	on_invoice	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
5	Consigne	sale	fixed	t	1	1	0.1000	\N	\N	\N	f	t	f	1	on_invoice	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
6	TVA 10 %	sale	percent	t	1	2	10.0000	\N	\N	\N	f	f	f	1	on_invoice	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
7	Éco-contribution	sale	fixed	t	1	3	0.0500	\N	\N	\N	f	f	f	1	on_invoice	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
8	Vin	sale	group	t	1	1	0.0000	\N	\N	\N	f	f	f	1	on_invoice	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
9	Taxe division 10 %	sale	division	t	1	1	10.0000	\N	\N	\N	f	f	f	1	on_invoice	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
10	Ancienne taxe	sale	percent	f	1	1	50.0000	\N	\N	\N	f	f	f	1	on_invoice	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
\.


--
-- Data for Name: account_tax_filiation_rel; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.account_tax_filiation_rel (parent_tax, child_tax) FROM stdin;
8	6
8	7
\.


--
-- Data for Name: fixture_expected_price; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.fixture_expected_price (product_id, price_incl) FROM stdin;
11	3.0
7	0.72
6	2.4
13	1.0
3	4.9
12	1.0
4	1.25
5	8.4
10	6.5
14	1.0
9	3.0
8	8.85
\.


--
-- Data for Name: fixture_meta; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.fixture_meta (generated_at) FROM stdin;
2026-12-31 07:24:33
\.


--
-- Data for Name: ir_attachment; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.ir_attachment (id, name, datas_fname, description, res_name, res_model, res_model_name, res_field, res_id, company_id, type, url, public, access_token, db_datas, store_fname, file_size, checksum, mimetype, index_content, active, create_uid, create_date, write_uid, write_date) FROM stdin;
303	image	\N	\N	[MISC] Miscellaneous	product.template	Product Template	image	2	1	binary	\N	f	\N	\N	78/782e8b495989f74afa46f69322aae008ebfae052	14912	782e8b495989f74afa46f69322aae008ebfae052	image/png	image	t	1	2026-12-31 07:24:29.043585	1	2026-12-31 07:24:29.043585
304	image_medium	\N	\N	[MISC] Miscellaneous	product.template	Product Template	image_medium	2	1	binary	\N	f	\N	\N	0b/0b9bb2fdab29c80681e4f8b7f0d449fc7369155c	4641	0b9bb2fdab29c80681e4f8b7f0d449fc7369155c	image/png	image	t	1	2026-12-31 07:24:29.043585	1	2026-12-31 07:24:29.043585
305	image_small	\N	\N	[MISC] Miscellaneous	product.template	Product Template	image_small	2	1	binary	\N	f	\N	\N	32/3240fe2ff20386aa0a1df9cd14d3c159cf70c69c	1915	3240fe2ff20386aa0a1df9cd14d3c159cf70c69c	image/png	image	t	1	2026-12-31 07:24:29.043585	1	2026-12-31 07:24:29.043585
306	image	\N	\N	Café moulu 250g	product.template	Modèle d'article	image	3	1	binary	\N	f	\N	\\x6956424f5277304b47676f414141414e5355684555674141416c674141414751434149414141443956346e50414141462f456c45515652346e4f33564d5130414d417a41734c49616931455a2f323877657353534165544c7648734149477657437742676b5245436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b515a49514270526768416d6845436b476145414b523939716243564a763254426741414141415355564f524b35435949493d	\N	1589	8fd349cb2888937bce49eeb63b0f2192c51701c0	image/png	image	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
307	image_medium	\N	\N	Café moulu 250g	product.template	Modèle d'article	image_medium	3	1	binary	\N	f	\N	\\x6956424f5277304b47676f414141414e53556845556741414149414141414341434149414141424d58506163414141424f6b6c45515652346e4f3354515132415142414551513554754d414b0a2f6c2b4c6a4870736c344a4a4f6e4e6d356f707a367748624651417241465941724142594162414359415841436f415641437341566743734146674273414a674263414b674255414b7742570a414f783837364d33724e594473414a674263414b674255414b774257414b774157414777416d4146774171414651417241465941724142594162414359415841436f415641437341566743730a4146674273414a674263414b674255414b774257414b774157414777416d4146774171414651417241465941724142594162414359415841436f415641437341566743734146674273414a670a4263414b674255414b774257414b774157414777416d4146774171414651417241465941724142594162414359415841436f415641437341566743734146674273414a674263414b674255410a4b774257414b774157414777416d4146774171416e5a6e52473162724156674273414a674263414b674255414b774257414b774157414777416d4146774171414651417241465941724142590a4162414359415841436f443935436f483741577756576b41414141415355564f524b35435949493d0a	\N	371	975e618bad5afb3defd183c03e11ba3e75e9f7aa	image/png	image	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
308	image_small	\N	\N	Café moulu 250g	product.template	Modèle d'article	image_small	3	1	binary	\N	f	\N	\\x6956424f5277304b47676f414141414e53556845556741414145414141414241434149414141416c432b614a41414141636b6c45515652346e4f33617351324151417745515a366d36494a570a36443936697668675a476d6e676c73353964703758355064657343704172514374414b304172547841657437483733687950674c464b41566f425767466141566f425767466141566f4257670a466141566f425767466141566f425767466141566f425767466141566f4b32652f72414374414b3041725143745045425078775542327871595451434141414141456c46546b5375516d43430a	\N	171	a6138d9e211bb4683d5e3baa5d02fc74e6543ec4	image/png	image	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
309	image	\N	\N	Lait demi-écrémé 1L	product.template	Modèle d'article	image	4	1	binary	\N	f	\N	\\x6956424f5277304b47676f414141414e5355684555674141414367414141416f43414941414141446e433836414141414c556c45515652346e4f334e4d513041414177446f50705857776b317357515047434239457246594c42614c78574b78574377576938566973666a4f414e2f306c5142535842514a4141414141456c46546b5375516d4343	\N	102	55446b24829bbb19a0557e683ab3e0b1b807bbcb	image/png	image	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
310	image_medium	\N	\N	Lait demi-écrémé 1L	product.template	Modèle d'article	image_medium	4	1	binary	\N	f	\N	\\x6956424f5277304b47676f414141414e53556845556741414149414141414341434149414141424d585061634141414251306c45515652346e4f3364735132414d4177415159506f732f2b590a6d5343306248414666777659307375317233504f784c6e31416e3958414b774157414777416d4146774171414651417241465941724142594162414359415841436f415641437341566743730a4146674273414a674263414b674255414b774257414b774157414777416d4146774171414651417241465941724142594162414359415841436f41564143734156674373414e696a4635695a0a32587554755773744d7665724338414b674255414b774257414b774157414777416d4146774171414651417241465941724142594162414359415841436f41564143734156674373414667420a73414a674263414b674255414b774257414b774157414777416d414677417141465141724146594172414259416243726e2f4a574634415641437341566743734146674273414a674263414b0a674255414b774257414b774157414777416d4146774171414651417241465941724142594162414359415841436f415641437341566743734146674273414a674263414b674255414b7742570a414b774157414777416d41467741714146514172415059435351774a2b326d7a2b486b41414141415355564f524b35435949493d0a	\N	380	b0b63272b1d46e1221069eef93344d7a7710323c	image/png	image	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
311	image_small	\N	\N	Lait demi-écrémé 1L	product.template	Modèle d'article	image_small	4	1	binary	\N	f	\N	\\x6956424f5277304b47676f414141414e53556845556741414145414141414241434149414141416c432b614a41414141656b6c45515652346e4f33615151714551417741775858785076392f0a357278672f494367494649495865636330755361626133312b374b2f587543704172514374414b30417251437450334f304a7a7a3754314f6a5445755a7a352f67514b304172514374414b300a4172514374414b304172514374414b304172514374414b304172514374414b304172514374414b30725a383572414374414b304172514374414f30413245414a6579547861677341414141410a5355564f524b35435949493d0a	\N	179	7b2540329bb43a1656d854d235e7cb3f781274aa	image/png	image	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
\.


--
-- Data for Name: ir_module_module; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.ir_module_module (id, create_uid, create_date, write_date, write_uid, website, summary, name, author, icon, state, latest_version, shortdesc, category_id, description, application, demo, web, license, sequence, auto_install, to_buy, maintainer, contributors, published_version, url, menus_by_module, reports_by_module, views_by_module) FROM stdin;
176	\N	\N	2026-12-31 07:24:04.15223	1	\N		base	\N	/base/static/description/icon.png	installed	12.0.1.3	Base	16	\N	f	f	f	LGPL-3	100	t	f	\N	\N	\N	\N	\N	\N	\N
\.


--
-- Data for Name: ir_translation; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.ir_translation (id, name, res_id, lang, type, src, value, module, state, comments) FROM stdin;
17853	uom.uom,name	5	fr_FR	model	Day(s)	Jour(s)	uom	translated	
17856	uom.uom,name	2	fr_FR	model	Dozen(s)	Douzaine(s)	uom	translated	
17857	uom.uom,name	6	fr_FR	model	Hour(s)	Heure(s)	uom	translated	
17869	uom.uom,name	11	fr_FR	model	Liter(s)	Litre(s)	uom	translated	
17882	uom.uom,name	18	fr_FR	model	qt	qt	uom	translated	
17885	uom.uom,name	1	fr_FR	model	Unit(s)	Unité(s)	uom	translated	
17895	uom.uom,name	10	fr_FR	model	cm	cm	uom	translated	
17898	uom.uom,name	17	fr_FR	model	fl oz	fl oz	uom	translated	
17899	uom.uom,name	15	fr_FR	model	foot(ft)	pied (ft)	uom	translated	
17900	uom.uom,name	19	fr_FR	model	gal(s)	gal(s)	uom	translated	
17901	uom.uom,name	14	fr_FR	model	inch(es)	pouce(s)	uom	translated	
17902	uom.uom,name	3	fr_FR	model	kg	kg	uom	translated	
17903	uom.uom,name	9	fr_FR	model	km	km	uom	translated	
17904	uom.uom,name	12	fr_FR	model	lb(s)	lb(s)	uom	translated	
17905	uom.uom,name	16	fr_FR	model	mile(s)	mile(s)	uom	translated	
17906	uom.uom,name	13	fr_FR	model	oz(s)	oz(s)	uom	translated	
40538	product.template,name	2	fr_FR	model	Miscellaneous	Divers	point_of_sale	translated	
40862	product.template,name	1	fr_FR	model	Tips	Conseils	point_of_sale	translated	
40943	pos.category,name	1	fr_FR	model	Grocery	Épicerie	\N	translated	\N
40944	pos.category,name	2	fr_FR	model	Fresh	Frais	\N	translated	\N
40946	product.template,name	3	fr_FR	model	Ground coffee 250g	Café moulu 250g	\N	translated	\N
40947	product.template,name	4	fr_FR	model	Milk 1L	Lait demi-écrémé 1L	\N	translated	\N
40948	product.template,name	5	fr_FR	model	Washing liquid 2L	Lessive liquide 2L	\N	translated	\N
40949	product.template,name	6	fr_FR	model	Carrots	Carottes	\N	translated	\N
40950	product.template,name	7	fr_FR	model	Sparkling water 1L	Eau gazeuse 1L	\N	translated	\N
40951	product.template,name	8	fr_FR	model	Red wine 75cl	Vin rouge 75cl	\N	translated	\N
40952	product.template,name	9	fr_FR	model	Soap	Savon	\N	translated	\N
40953	product.template,name	10	fr_FR	model	Honey 500g	Miel 500g	\N	translated	\N
40954	product.template,name	11	fr_FR	model	Old recipe jam	Confiture ancienne recette	\N	translated	\N
40955	product.template,name	12	fr_FR	model	Withdrawn from the till	Retiré de la caisse	\N	translated	\N
40956	product.template,name	13	fr_FR	model	Archived product	Produit archivé	\N	translated	\N
40957	product.template,name	14	fr_FR	model	Not for sale	Pas en vente	\N	translated	\N
\.


--
-- Data for Name: pos_category; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pos_category (id, name, parent_id, sequence, create_uid, create_date, write_uid, write_date) FROM stdin;
1	Épicerie	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
2	Frais	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
\.


--
-- Data for Name: pos_config; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pos_config (id, name, picking_type_id, stock_location_id, journal_id, invoice_journal_id, iface_cashdrawer, iface_payment_terminal, iface_electronic_scale, iface_vkeyboard, iface_customer_facing_display, iface_print_via_proxy, iface_scan_via_proxy, iface_big_scrollbars, iface_print_auto, iface_print_skip_screen, iface_precompute_cash, iface_tax_included, iface_start_categ_id, iface_display_categ_images, restrict_price_control, cash_control, receipt_header, receipt_footer, proxy_ip, active, uuid, sequence_id, sequence_line_id, group_by, pricelist_id, company_id, barcode_nomenclature_id, group_pos_manager_id, group_pos_user_id, iface_tipproduct, tip_product_id, default_fiscal_position_id, customer_facing_display_html, use_pricelist, tax_regime, tax_regime_selection, barcode_scanner, start_category, module_account, module_pos_restaurant, module_pos_discount, module_pos_loyalty, module_pos_mercury, module_pos_reprint, is_posbox, is_header_or_footer, create_uid, create_date, write_uid, write_date, rounding_method, cash_rounding, only_round_cash_method) FROM stdin;
1	Shop	6	13	1	1	f	f	f	f	f	f	f	f	f	t	f	subtotal	\N	f	f	f	\N	\N	\N	t	54073aa7-6873-4496-8eb1-3a4f2ce1d5fd	29	30	t	1	1	1	39	38	f	\N	\N	<div class="pos-customer_facing_display pos-palette_01">\n                <div class="pos-customer_products" name="Products list">\n                    <div class="pos_orderlines">\n                        <div class="pos_orderlines_item pos_orderlines_header">\n                            <div></div>\n                            <div></div>\n                            <div>Quantity</div>\n                            <div>Price</div>\n                        </div>\n                        <div class="pos_orderlines_list">\n                            <div class="pos_orderlines_item">\n                                <div><div style="background-image:url(/point_of_sale/static/img/monitor_stand.png)"></div></div>\n                                <div>Monitor Stand</div>\n                                <div>2</div>\n                                <div>$ 4.40</div>\n                            </div>\n                            <div class="pos_orderlines_item">\n                                <div><div style="background-image:url(/point_of_sale/static/img/led_lamp.png)"></div></div>\n                                <div>Led Lamp</div>\n                                <div>3</div>\n                                <div>$ 3.12</div>\n                            </div>\n                            <div class="pos_orderlines_item">\n                                <div><div style="background-image:url(/point_of_sale/static/img/whiteboard_pen.png)"></div></div>\n                                <div>Whiteboard Pen</div>\n                                <div>3</div>\n                                <div>$ 8.50</div>\n                            </div>\n                            <div class="pos_orderlines_item">\n                                <div><div style="background-image:url(/point_of_sale/static/img/desk_organizer.png)"></div></div>\n                                <div>Desk Organizer</div>\n                                <div>1</div>\n                                <div>$ 4.50</div>\n                            </div>\n                        </div>\n                    </div>\n                </div>\n                \n                <div class="pos-payment_info">\n                    <div class="pos-adv" style="background-image:url(http://placehold.it/300x350?text=ADV);"></div>\n                    <div class="pos-company_logo"></div>\n            \n                    <div class="pos-payment_info_details">\n                        <div class="pos-total">\n                            <div>\n                                <span class="total-amount-formatting">TOTAL</span>\n                            </div>\n                            <div>\n                                <span id="total-amount" class="pos_total-amount">$ 469.14</span>\n                            </div>\n                        </div>\n                        <div class="pos-paymentlines">\n                            <div>\n                                <span>Cash (USD):</span>\n                            </div>\n                            <div>\n                                <span>$ 470.00</span>\n                            </div>\n                            <div>\n                                <span class="pos-change_title">Change</span>\n                            </div>\n                            <div>\n                                <span class="pos-change_amount">$ 0.86</span>\n                            </div>\n                        </div>\n                        <div class="pos-odoo_logo_container">\n                            <img src="/web/static/src/img/logo_inverse_white_206px.png" alt="Odoo Logo">\n                        </div>\n                    </div>\n                </div>\n            </div>\n                            \n    	f	f	f	f	f	f	f	f	f	f	f	f	f	1	2026-12-31 07:24:29.043585	1	2026-12-31 07:24:33.837563	\N	\N	\N
\.


--
-- Data for Name: pos_order; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pos_order (id, name, company_id, date_order, user_id, amount_tax, amount_total, amount_paid, amount_return, pricelist_id, partner_id, sequence_number, session_id, state, invoice_id, account_move, picking_id, location_id, note, nb_print, pos_reference, sale_journal, fiscal_position_id, create_uid, create_date, write_uid, write_date) FROM stdin;
1	Shop/0001	1	2026-12-01 07:24:33	1	0.48000000000000065	9.200000000000001	9.200000000000001	0.0	1	7	1	1	paid	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
2	Shop/0002	1	2026-12-11 07:24:33	1	0.46999999999999975	9.0	9.0	0.0	1	7	1	1	paid	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
3	Shop/0003	1	2026-12-21 07:24:33	1	1.7100000000000009	11.72	11.72	0.0	1	7	1	1	paid	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
4	Shop/0004	1	2026-12-26 07:24:33	1	-0.07000000000000006	-1.25	-1.25	0.0	1	7	1	1	paid	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
5	Shop/0005	1	2026-12-28 07:24:33	1	0.8499999999999996	8.85	8.85	0.0	1	7	1	1	draft	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
6	Shop/0006	1	2026-12-29 07:24:33	1	0.2999999999999998	3.0	3.0	0.0	1	7	1	1	cancel	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
7	Shop/0007	1	2021-07-10 07:24:33	1	0.2600000000000007	4.9	4.9	0.0	1	7	1	1	paid	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
8	Shop/0008	1	2026-12-16 07:24:33	1	2.0	14.4	14.4	0.0	1	8	1	1	paid	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
9	Shop/0009	1	2026-12-27 07:24:33	1	0.8499999999999996	8.85	8.85	0.0	1	8	1	1	done	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
10	Shop/0010	1	2026-12-19 07:24:33	1	0.1499999999999999	2.88	2.88	0.0	1	9	1	1	paid	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
11	Shop/0011	1	2026-12-23 07:24:33	1	0.6799999999999997	13.0	13.0	0.0	1	12	1	1	paid	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
12	Shop/0012	1	2026-12-25 07:24:33	1	0.07000000000000006	1.25	1.25	0.0	1	10	1	1	paid	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
13	Shop/0013	1	2026-11-20 07:24:33	1	1.4000000000000004	8.4	8.4	0.0	1	9	1	1	paid	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
14	Shop/0014	1	2026-11-19 07:24:33	1	1.4000000000000004	8.4	8.4	0.0	1	9	1	1	paid	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
15	Shop/0015	1	2026-11-18 07:24:33	1	1.4000000000000004	8.4	8.4	0.0	1	9	1	1	paid	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
16	Shop/0016	1	2026-11-17 07:24:33	1	1.4000000000000004	8.4	8.4	0.0	1	9	1	1	paid	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
17	Shop/0017	1	2026-11-16 07:24:33	1	1.4000000000000004	8.4	8.4	0.0	1	9	1	1	paid	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
18	Shop/0018	1	2026-11-15 07:24:33	1	1.4000000000000004	8.4	8.4	0.0	1	9	1	1	paid	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
19	Shop/0019	1	2026-11-14 07:24:33	1	1.4000000000000004	8.4	8.4	0.0	1	9	1	1	paid	\N	\N	\N	13	\N	0	\N	1	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
\.


--
-- Data for Name: pos_order_line; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pos_order_line (id, company_id, name, notice, product_id, price_unit, qty, price_subtotal, price_subtotal_incl, discount, order_id, create_uid, create_date, write_uid, write_date) FROM stdin;
1	1	Shop/0001	\N	3	4.9	1.000	4.64	4.9	0.0	1	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
2	1	Shop/0002	\N	4	1.25	2.000	2.37	2.5	0.0	1	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
3	1	Shop/0003	\N	6	2.4	0.750	1.71	1.8	0.0	1	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
4	1	Shop/0004	\N	4	1.25	2.000	2.37	2.5	0.0	2	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
5	1	Shop/0005	\N	10	6.5	1.000	6.16	6.5	0.0	2	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
6	1	Shop/0006	\N	3	4.9	1.000	4.64	4.9	0.0	3	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
7	1	Shop/0007	\N	4	1.25	2.000	2.37	2.5	0.0	3	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
8	1	Shop/0008	\N	7	0.5	6.000	3.0	4.32	0.0	3	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
9	1	Shop/0009	\N	4	1.25	-1.000	-1.18	-1.25	0.0	4	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
10	1	Shop/0010	\N	8	8.0	1.000	8.0	8.85	0.0	5	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
11	1	Shop/0011	\N	9	2.7	1.000	2.7	3.0	0.0	6	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
12	1	Shop/0012	\N	3	4.9	1.000	4.64	4.9	0.0	7	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
13	1	Shop/0013	\N	9	2.7	2.000	5.4	6.0	0.0	8	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
14	1	Shop/0014	\N	5	7.0	1.000	7.0	8.4	0.0	8	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
15	1	Shop/0015	\N	8	8.0	1.000	8.0	8.85	0.0	9	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
16	1	Shop/0016	\N	6	2.4	1.200	2.73	2.88	0.0	10	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
17	1	Shop/0017	\N	10	6.5	2.000	12.32	13.0	0.0	11	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
18	1	Shop/0018	\N	4	1.25	1.000	1.18	1.25	0.0	12	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
19	1	Shop/0019	\N	5	7.0	1.000	7.0	8.4	0.0	13	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
20	1	Shop/0020	\N	5	7.0	1.000	7.0	8.4	0.0	14	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
21	1	Shop/0021	\N	5	7.0	1.000	7.0	8.4	0.0	15	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
22	1	Shop/0022	\N	5	7.0	1.000	7.0	8.4	0.0	16	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
23	1	Shop/0023	\N	5	7.0	1.000	7.0	8.4	0.0	17	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
24	1	Shop/0024	\N	5	7.0	1.000	7.0	8.4	0.0	18	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
25	1	Shop/0025	\N	5	7.0	1.000	7.0	8.4	0.0	19	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
\.


--
-- Data for Name: product_category; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_category (id, parent_path, name, complete_name, parent_id, create_uid, create_date, write_uid, write_date, removal_strategy_id) FROM stdin;
1	1/	All	All	\N	1	2026-12-31 07:24:13.713099	1	2026-12-31 07:24:13.713099	\N
2	1/2/	Saleable	All / Saleable	1	1	2026-12-31 07:24:13.713099	1	2026-12-31 07:24:13.713099	\N
3	1/3/	Expenses	All / Expenses	1	1	2026-12-31 07:24:13.713099	1	2026-12-31 07:24:13.713099	\N
4	1/2/4/	PoS	All / Saleable / PoS	2	1	2026-12-31 07:24:29.043585	1	2026-12-31 07:24:29.043585	\N
5	5/	Household	Household	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563	\N
\.


--
-- Data for Name: product_label; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_label (id, name, code, active, create_uid, create_date, write_uid, write_date) FROM stdin;
1	EuroLogo_small	EuroLogo_small	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
2	EuroLogo	EuroLogo	f	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
3	Local_small	Local_small	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
4	chaudronLogo	chaudronLogo	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
\.


--
-- Data for Name: product_label_product_rel; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_label_product_rel (product_template_id, product_label_id) FROM stdin;
3	1
3	4
4	2
4	3
9	4
10	3
\.


--
-- Data for Name: product_pricelist_item; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_pricelist_item (id, product_tmpl_id, product_id, categ_id, min_quantity, applied_on, base, base_pricelist_id, pricelist_id, price_surcharge, price_discount, price_round, price_min_margin, price_max_margin, company_id, currency_id, date_start, date_end, compute_price, fixed_price, percent_price, create_uid, create_date, write_uid, write_date) FROM stdin;
1	\N	\N	\N	0	3_global	list_price	\N	1	\N	0.00	\N	\N	\N	\N	1	\N	\N	formula	\N	\N	1	2026-12-31 07:24:13.713099	1	2026-12-31 07:24:33.837563
2	10	\N	\N	0	1_product	list_price	\N	1	\N	0.00	\N	\N	\N	\N	1	\N	\N	fixed	6.50	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
\.


--
-- Data for Name: product_product; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_product (id, message_main_attachment_id, default_code, active, product_tmpl_id, barcode, volume, weight, create_uid, create_date, write_uid, write_date) FROM stdin;
1	\N	TIPS	t	1	\N	\N	\N	1	2026-12-31 07:24:29.043585	1	2026-12-31 07:24:29.043585
2	\N	MISC	t	2	\N	\N	\N	1	2026-12-31 07:24:29.043585	1	2026-12-31 07:24:29.043585
5	\N	\N	t	5	3760000000086	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
6	\N	\N	t	6	\N	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
7	\N	\N	t	7	3760000000123	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
8	\N	\N	t	8	3760000000130	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
9	\N	\N	t	9	3760000000147	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
12	\N	\N	t	12	3760000000178	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
13	\N	\N	f	13	3760000000185	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
14	\N	\N	t	14	3760000000192	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
3	\N	\N	t	3	3760000000017	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
4	\N	\N	t	4	3760000000031	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
11	\N	\N	t	11	3760000000161	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
10	\N	\N	t	10	3760000000154	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
\.


--
-- Data for Name: product_taxes_rel; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_taxes_rel (prod_id, tax_id) FROM stdin;
1	1
2	1
3	3
4	3
5	4
6	3
7	4
7	5
8	8
9	9
10	3
11	10
11	3
12	3
13	3
14	3
\.


--
-- Data for Name: product_template; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_template (id, message_main_attachment_id, name, sequence, description, description_purchase, description_sale, type, rental, categ_id, list_price, volume, weight, sale_ok, purchase_ok, uom_id, uom_po_id, company_id, active, color, default_code, create_uid, create_date, write_uid, write_date, responsible_id, sale_delay, tracking, description_picking, description_pickingout, description_pickingin, available_in_pos, to_weight, pos_categ_id, volume_uom_id, weight_uom_id) FROM stdin;
1	\N	Tips	1	\N	\N	\N	consu	f	4	1.00	0	0.00	t	t	1	1	1	t	\N	TIPS	1	2026-12-31 07:24:29.043585	1	2026-12-31 07:24:29.043585	1	0	none	\N	\N	\N	t	f	\N	\N	\N
2	\N	Miscellaneous	1	\N	\N	\N	consu	f	4	18.00	0	0.00	t	t	1	1	1	t	\N	MISC	1	2026-12-31 07:24:29.043585	1	2026-12-31 07:24:29.043585	1	0	none	\N	\N	\N	t	f	\N	\N	\N
5	\N	Lessive liquide 2L	1	\N	\N	\N	consu	f	5	7.00	\N	\N	t	t	1	1	1	t	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563	1	0	none	\N	\N	\N	t	f	\N	\N	\N
6	\N	Carottes	1	\N	\N	\N	consu	f	1	2.40	\N	\N	t	t	3	3	1	t	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563	1	0	none	\N	\N	\N	t	f	2	\N	\N
7	\N	Eau gazeuse 1L	1	\N	\N	\N	consu	f	1	0.50	\N	\N	t	t	1	1	1	t	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563	1	0	none	\N	\N	\N	t	f	\N	\N	\N
8	\N	Vin rouge 75cl	1	\N	\N	\N	consu	f	1	8.00	\N	\N	t	t	1	1	1	t	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563	1	0	none	\N	\N	\N	t	f	\N	\N	\N
9	\N	Savon	1	\N	\N	\N	consu	f	5	2.70	\N	\N	t	t	1	1	1	t	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563	1	0	none	\N	\N	\N	t	f	\N	\N	\N
12	\N	Retiré de la caisse	1	\N	\N	\N	consu	f	1	1.00	\N	\N	t	t	1	1	1	t	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563	1	0	none	\N	\N	\N	f	f	\N	\N	\N
13	\N	Produit archivé	1	\N	\N	\N	consu	f	1	1.00	\N	\N	t	t	1	1	1	t	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563	1	0	none	\N	\N	\N	t	f	\N	\N	\N
14	\N	Pas en vente	1	\N	\N	\N	consu	f	1	1.00	\N	\N	f	t	1	1	1	t	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563	1	0	none	\N	\N	\N	t	f	\N	\N	\N
3	\N	Café moulu 250g	1	\N	\N	\N	consu	f	1	4.90	\N	0.250	t	t	1	1	1	t	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563	1	0	none	\N	\N	\N	t	f	1	\N	3
4	\N	Lait demi-écrémé 1L	1	\N	\N	\N	product	f	1	1.25	1.000	\N	t	t	1	1	1	t	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563	1	0	none	\N	\N	\N	t	f	2	11	\N
11	\N	Confiture ancienne recette	1	\N	\N	\N	product	f	1	3.00	\N	\N	t	t	1	1	1	t	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563	1	0	none	\N	\N	\N	t	f	\N	\N	\N
10	\N	Miel 500g	1	\N	\N	\N	product	f	1	7.00	\N	500.000	t	t	1	1	1	t	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563	1	0	none	\N	\N	\N	t	f	1	\N	4
\.


--
-- Data for Name: res_company; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.res_company (id, name, partner_id, currency_id, sequence, create_date, parent_id, report_header, report_footer, logo_web, account_no, email, phone, company_registry, paperformat_id, external_report_layout_id, base_onboarding_company_state, create_uid, write_uid, write_date, nomenclature_id, partner_gid, snailmail_color, snailmail_duplex, propagation_minimum_delta, internal_transit_location_id, fiscalyear_last_day, fiscalyear_last_month, period_lock_date, fiscalyear_lock_date, transfer_account_id, expects_chart_of_accounts, chart_template_id, bank_account_code_prefix, cash_account_code_prefix, transfer_account_code_prefix, account_sale_tax_id, account_purchase_tax_id, tax_cash_basis_journal_id, tax_calculation_rounding_method, currency_exchange_journal_id, anglo_saxon_accounting, property_stock_account_input_categ_id, property_stock_account_output_categ_id, property_stock_valuation_account_id, overdue_msg, tax_exigibility, account_bank_reconciliation_start, incoterm_id, invoice_reference_type, qr_code, invoice_is_email, invoice_is_print, account_opening_move_id, account_setup_bank_data_state, account_setup_fy_data_state, account_setup_coa_state, account_onboarding_invoice_layout_state, account_onboarding_sample_invoice_state, account_onboarding_sale_tax_state, account_invoice_onboarding_state, account_dashboard_onboarding_state, payment_acquirer_onboarding_state, payment_onboarding_payment_method, invoice_is_snailmail) FROM stdin;
1	Ma Coop (test)	1	1	\N	2026-12-31 07:23:57.324903	\N	\N	\N	\\x6956424f5277304b47676f414141414e5355684555674141414c5141414141774341594141414334374644384141417a346b6c45515652346e4e5639655868555264622b716533653235314f0a4e7845496f434d376778494651734b576c5357516a58314857594d4b5a69556b51434b6a624d4d696842315547455248475653436951594345524645474a585642594d366a6d4945425a49510a73765236742f723951546466514a626250733833332f7a7165664a5075717676715850664f7657655536644f6f646a5957436b344f4667704c437a557745434c6a59326c4145424e4a684d500a444178556a665a3735706c6e325066666630394d4a684d2f634f43416a42446942727168735750487373724b536c7856566157586c356372527670787a6c466959714c6763726b51414b68480a6a7835566a63673464757859556c6c5a795141412f71684f6576667572537865764667333041324668595652693856432f4f6e484f55666a786f316a6c5a57567548506e7a747132626473550a497a4975584c67516e7a687867745857316d4a524642562f644e4c51304542644c6866362f77456e3242386868773464536a6e6e31474b7838506274327873574d6977736a50333838382f450a5a7250786c4a5155513641454142515345734b75584c6c436f714b694e4b4e6742674130646570553975392f2f7876506e7a2f664d4a677a4d6a4b494c4d74555552513465504367595a304d0a47544b456d6b776d4b6f6f695050726f6f3670424d454e555642527430614946616471304b553950547a63384365624e6d3066506e6a314c5772567170572f6475745851324141416e7a74330a6a6a55304e4b4158586e6a424d4a674267414141646276647148763337762b314f4f6e537051757a322b30344f4468595230596542414177624e67776172666271646c73356b382f2f6251790a6650687751792f75774945444e444d7a6b3358733246452f634f434144414347684d7a4e7a57556e5435346b3164585632766e7a357857442f5842475267593966666f303858673836746d7a0a5a77315a7234794d44464a525555456247686f5170565439384d4d5044623377724b77736375624d47525963484d794c696f70554144443034714b696f7069694b43516f4b4969586c5a555a0a316b6c7161696f3766666f30366457726c375a3538325a444f6a6c382b444465736d554c63376c63714c7136576a7435387151686e57526e5a35507a3538387a68424251537456392b2f595a0a30736e2f4255354f6e44684256465656502f76734d7855626564695149554e6f5856306456525146486e726f4964576f6b494d4744614b5a6d5a6b73494342413337392f76324568483333300a5558622b2f486e63713163767732446d6e4b4f45684154322f6666663437466a78786f47633270714b766e6c6c31396f51304d44736c6773687347636b5a46425470382b7a63786d4d30394a0a53564841494a676a49694959516f67474251567866313763797055723658666666596437392b3674626436383257672f76486e7a5a6c5a5255594872367571306b79645047687062635845780a506e5871464a4e6c325338772f312f69354c5050506c4d4e395a737a5a77377033372b2f46424d54493557556c426961414141417061576c74454f484471627738484352633235304a5544720a3171316a43516b4a55706375585151414d4e5350633436366465736d64757255795251574673614d796c6853556f4b6a6f364f6c41514d4753454f48447156472b383265505a7445526b5a4b0a3866487834753764757733725a506a773454516d4a6b61614e577557414143472b36576c70516e743272557a6a52382f33692b644a43596d696a45784d61595249305959486c747061536e750a30366550464255564a633265505a73593766666667704e372f73435149554f6f3357366e6e484e34374c48486c43316274686979517147686f6178703036616b57624e6d2b6c7476766555580a4632726174436e7032624f6e746e627457714d304130325a4d6f56392b756d6e5a4e4f6d545570695971496861354b576c6b624f6e54764845454a6773396e556b704953512f32536b704b6f0a706d6c556c6d58497a6332566b354f5444566d68794d68495a7256616953694b50434d6a51786b34634b41687a7079656e73354f6e446842596d4e6a316457725636734764596b5445684c590a39657658456156552b2b632f2f326c6f745149414d6e72306146705a57596e4377734b5539657658472f596a2f6c7477636c64412b37685159474167623932367462707030795a44517061560a6c64474d6a417a576f554d483352392b6d4a7562793036644f6b57717136753138764a7977357835776f514a374a6466667345424151474b556271516d70704b7a70382f7a776768454241510a59426a4d733266504a6d664f6e47484e6d7a6633697a4e485230657a6d706f6132727031612f334167514d4b4142674363325a6d4a6973744c53556a5234355543776f4b444332706e484f550a6c4a516b494952516658323964767a34386638495a2f357677636b646c346262755a425249554e4451316c475267594c43416a7769396948684953776b7964506b70343965786f477334387a0a583778344559386550646f77397930714b734b2f2f50494c78526a374265617372437a7938636366432f357935736a49534959516f713162742f627851384f572b66505050796668346548610a367457726a664644414a79596d436a344f5050783438662f6f357a357678456e4d48763237442f456866627633302b37642b38752b634f464f4f646f32725270516c4a536b685153457549580a50787730614a445173574e48302b44426777337a777a313739754349694167704e6a62574c3836636d5a6c4a6f714f6a706235392b30714668595747644d493552353037643261787362452b0a7a6d783462424d6e546853366465736d7a5a30376c786e74642f6a7759547836394767784b536c4a3870637a52305245534445784d644b634f584d4d632b622f4833414357566c5a4a4459320a566f714e6a5a58533074494d447934734c497a3137647458476a5a736d4f415073572f57724a6e5172466b7a302b544a6b34304c43594469342b5046446830366d45704c5377322f754f4c690a34707467486a5a736d4f462b47526b5a4a4449795575725470342b305a383865777938754b69714b686f534553416b4a43654c657658754e396b506a783438584f6e546f59426f2f667278660a75687732624a6a59705573585532686f7147476e47414477794a456a78656a6f61436b354f646d775476346f546b4a4451316e333774326c754c69342f7a5763334654306b434644364e6d7a0a5a356e46597545684953464769543161764869784b534167514453627a54772b5074366f30344a7963334e5a3538366453574a696f76624747323859357377544a303455717171716b4d316d0a55354b546b7730376741554642514968424377576931383034347376766d41576934586e354f54495938614d4d65774179724a4d6d7a5a747969644d6d4b414d48547255454d3134386355580a36616c547038696f556150556439353578354354645044675154786e7a687a4a62446254636550473863544552454d795a6d646e6b2f6a34654d4870644b4c773848436c744c54554d4d33340a417a694273724979617266624b615755662f6a686834596477442b456b324844687448593246677049694a434b696f714d6d784e6f4e474538476635614e4769685a43556c43544e6e6a33620a7347586576587333486a3136744267524557463637726e6e6d506435742f2f397271576c705a48426777644c45524552706f30624e374c3766642f5873724b795347686f714d6b666d6746770a59394d6b4a6962476c4a6959364663594b6a303958656a56713564666c726d6f714169336174564b4d43716272785558462b4f6f71436970662f2f2b666c6e6d49554f472f4247635147686f0a4b4f7655715a4f70652f66756674474d503449544642736253776b68564645556d444e6e6a6a7879354568442b515149495a6737642b37444151454243363966762f376468673062566e73660a6571385a684b5a4d6d634c4b79736f49516b693765765771595163774b69704b7742696a327470613764793563345938392b4c695972786a787735323965705666504c6b53526b4d4f6e4b5a0a6d5a6e6b69792b2b594b717167682b57475556455246444747476e6174436b764b696f79354f78777a744554547a7a4276763332572f7a6f6f342f71623733316c6947644844703043452b620a4e6f31475255574a6264753244574f4d45652f767552774f78346c313639626463617946685956347a5a6f3141715555777350444459666d73724b79794664666663553054544f4d453441620a6365594643785a5153696b2f646571553464794d36644f6e732f333739784d413841736e4b445932566d725370416c2f364b4748314a646565736e5134504c793871534f4854764b583337350a35654f4267594666656a796572324a69596e70382b655758614e476952546f417750486a783548543651514141454949484435384748332f2f66644d565656694d706d5558627432475534300a367457726c3142565659566e7a7079703575666e4b3075574c416c7331616f5650582f2b50482f676751635135787759592f62382f507962514338754c735972563634555a466c47515546420a5375664f6e666c44447a316b355a7a44356375586f566d7a5a7152392b2f614f61644f6d75526f2f4c794d6a6735773965355a706d67613575626d476163627734634f70782b4f68626471300a3063654e473663616a544f50487a2b656e5435396d7654733256507a4a785937624e67777361536b524531505433394130375276525646384141444134584263366471316138654d6a4177480a33475a67336e333358627874327a5a6d7439745257466959736e486a52734e672f754b4c4c356a4e5a754d50502f7977595a7a45786358526e333736696256763331377a68326145684951770a372f765264757a5934566443476a575a54483642656554496b58546c79705565414f437a5a382b75716132745654484756534e476a4c6a6c42555a465264314a43413041344e5658583856650a4958334c794e3045787648783861792b76683633623939657161717134674141434b452f6c356558662b42304f6e464451774d49676b41595932656d545a7332614d79594d587a763372316f0a376471316a4445477734594e55786373574b423237647131354f7256713745756c30735642414858316458562f504444443745413843766e4842424350444d7a6b35773563345a5a4c42622b0a31464e504b663577357375584c354f676f43432b64657457646576577259624176484c6c536c7055564553656565595a646637382b657262623739744b44646a7734594e4c44673447414f410a31714a46432b58697859734f6c387656424142413133574872762f2b38544e6e7a69537676665961645467634b447738584e6d7759595068545a4f767676714b326d773233725a7457384f680a75644c535572706b795249574552476876666e6d6d3335785a6c384f7a39476a52355858586e764e6b472f31354a4e505570664c6861672f61597349495251554647544c7a382f2f6d3637720a7a5a314f703644724f6d574d395a7737642b3452713956716c6d58356459525142574e736f63666a6358444f435867746853694b6773666a655750476a426b76487a6877415073636d494d480a44324b7a3251785255564533355367734c4d5276762f303275334c6c43703435633659365a38346339664468773543646e553265662f37354d2b6e7036612f5a624c6263327470613044514e0a54435a546637505a50486e496b43477644786f304b454252464d3171746649464378596f382b624e6d30674947567064585133656e5548516458332b736d584c4c6b326650703067684c516e0a6e33795366504c4a4a304b4c4669333047544e6d4b4750486a6a57614e6363494964527174657237392b3833764b523677557837397579707a5a382f333343636566506d7a61796d70675a310a3774785a766646614f48444f4d53484578326c2f7832324c693474785155454259347942315770562f51467a51304d4431585564486e373459634e67486a526f454d334b796d4c68346548610a7a7030376c5a3037647871327a4c37636a494b43416b4d306f374377454c2f31316c757371716f4b6465376357544f63625a65536b694a38384d4548664f6a516f5547456b484a42454a70350a5042355156525577786b4149415a764e426c565656577334352f397132624c6c316d76587267466a74306152424545416a5048555661745776526b5a47556e533039503169524d6e336749650a7a6a6d4b694967516e45346e707053715a3836636163795a5556465245536f724b784d6b5354716c716d71496f696771593478535369386868454c66654f4d4e2b2b6a526f336c73624b78610a55564668726179732f4570563159646c5756624d5a724d67434d4c2b676f4b43354c53304e4c4a6c79785a743171785a354c7676766d4d4f68774f6566665a5a4f53556c785a4346485446690a42506e747439395979355974395a4b5345723834387a666666454f366465756d37647935307a412f6e4470314b72747734514c524e453339394e4e5056514467533563754461716f71446a480a47487349414543573551746475335a3950437372792b4854316170567177524b4b58547231733177564349374f357563506e3261615a6f47632b664f4e63795a33332f2f665a71546b384f610a4e476d692b384f5a3538795a77303666506b32755862766d312b626137546778354f484778386654483337344163664678656e6e7a70327253556849694b6976727965717172626d6e4a63700a696e4c4b342f464d733976745451494341693470696a4c573458426f7369797271716f5358646342593477343579444c4d714755767061646e543150307a54342f5050504953387637304b720a5671327973724b796672702b2f54714a696f71696272636272567935386b3635475679534a4c5274327a5a33586c35656d697a4c527a524e7778365052354d6b3657466431334f7558372f2b0a5848783876444232374667394c53317467534149725a314f70306f496f516968656b6d533067454134754c696548313950536b764c32634141463237646c584f6e446d4444687734514938630a4f634b4844426d434e6d7a5941466c5a5758704d54457a6a46346f694979507074577658614d654f485648506e6a3331547030363454466a7876432b6666766538754b584c6c314b5a466b470a4149444c6c792f4445303838515536644f6b58363965756e6a526f31536d2f526f6755574241486934754c34774945446463343532726476482f6e3030302b35325779473535392f58674d410a6c4a69594b4e5455314344476d50727070353871594d44727a38374f786c7533627157794c5074794c5052783438625239505230324c64764830394f546b5a486a687a6858722f6e4a6f43530a6b35507046313938516131574b35383463614c6942544e6174476752486a4267414e717759514f6b704b5241556c4b53686844694277386578494d4744554a62746d7968623737354a7533590a73614e366c2b523874476a524974792f66333930384f42422f754f5050364b42417765696f306550346b382b2b51534868595670573764754e517a6d5872313643617171336f4b542b79716c0a744c53555a6d5a6d736c617457756d7a5a7331534a6b326164504f467061576c745259456f634c686342774567487a47324675794c484d41434159414777427751676a4247494f71716741410a6d71377247474f4d524645457a6a6e6f7567364267594567696d4c526b69564c526a2f39394e4f6d547a2f394643524a7574307933394b6566504a4a386f392f2f454e4c533074624c7768430a566e313976556f70785949674f4d316d632b694c4c37373459313565586a65507833504362726454586466313573326255303354306c617658763153536b6f4b3054514e76763736613961790a5a5573654668616d2f2f577666373372382f4c7938736a4b6c537431414f44523064464d5552543632474f5079647533627a646b38587a74386363666c7a7030364b432f39393537387532660a7666373636336a6174476d335730493063654a456f614b6941757536726e372b2b65632b4752486378554a3336644c6c385a7963484f656751594e4570394d4a6d5a6d5a3672466a782f6a6d0a7a5a76764b75754342517649736d584c4e463830417743676264753279757576763636566c70626975795668545a34386d627a35357076333163473865665049716c5772377659393875797a0a7a77714a69596d6559634f4747566f64342b4c696849714b436d7978574e517676766a69356e75377034583263614832376474724277386576456e736a78382f5471396375614b66506e32610a317466582f776f414631565662574b7a326636736152726f7567364d4d63415941774334415544474746736f7063546c636f476d61647a6c63766c6d6f655a304f6a466a72433041674b37720a614e71306163726375585076475a726275584f6e3371396650337a7030715558616d70716b69564a36696a4c737349597377444151674359724f76364773363577446d5841774d44425533540a447139657666716c314e52553876585858794e5656576e4c6c693335354d6d547453656565454c64745773584c6938766a364b5568717171476b774963574b4d66315155356669795a6373750a4151424d6d544a467648547045713675726c614467344e74382b66504478554551636359303643676f4d757a5a382f2b427278677938374f4a6f474267583042514e51306a547164547558690a78597566465259574b712b2b2b71707738654c46337271754335787a704f753663397130615a2f2b3961392f62616f6f796b6843534164643133382b652f627336316576586b576a526f31530a63334e7a37377635675445476a44462b354a4648714d766c51674d48446c54486a782b76416741735737617370617171305a716d646451307a634959713849596636567032764846697863720a36656e70516e6c354f625a61725477344f466a64766e3237746d6650487079636e4b784852555852784d544552466d577533484f4d6566384a347a78523473584c3736385a4d6d537a6f71690a644e51305454575a544f3767344f44505a3836633666484a354a3051326c74767659572f2b6561626d2f7246474c743158612b77322b33484e6d7a59634f486c6c312b475134634f346269340a754c7543327564625862353847572f6174456c4a53456934525364334266542b2f6674705a6d596d61394b6b696434597a414141555646524b674441776f554c6633573733634d6c536649410a51452b487738453154564e46555751496f5a387778737462746d785a6e4a2b6658354f546b2f4e6e54644e534a456e4b6c6d565a38484a76704f7336527767527a726b4f4143444c736e592f0a4d414d4149495234656e6f36336278356333313264765a735173672b575a6178772b48676769434d79737a4d7250643450414d63446f644f4b535541594a636b4b5130416f46577256766a730a32624e454541514944772f586e336a69435455374f337645795a4d6e6e3365355844334d5a6a506346696d6f7a63764c653050547449577256363975794d2f506c316173574b474d486a32360a61304e44773647616d68717757713267716d6f7841497961506e3036656532313139514f4854704958332f3964624567434d30515171416f536d56515546424868424250545531744c7374790a7153694b67597778554658317139545531476e56316456467571363345775142584337584a554c49727043514547647562753474744f426571766e6b6b302f597859735850574668596471530a4a557555646576576d61356375624b6f71716f7152644f305a705253384e4a413848673849456e5375586e7a35713163745772567268343965706a61746d3272624e2b2b585373754c73596a0a5234375563334a792b6744414b3965755865756d367a7077666b4d4d786c68315a6d5a6d2f7055725678344a43416a4973647674554631643761697271337355414334654f584945313954550a51484a79737036646e54336978496b5476394d765167674134507143425176656c4758354c334678635131776c2f304d7a6a6d4b6a49786b54716354493454553238454d634a6473753944510a554c5a7332544c6176486e7a4f784c3734386550597741415256486155456f2f5646583163774234575a5a6c4c6f6f696f35522b54536d4e324c426877367658726c31726d3557564e564a560a566676363965767a52464563626a61626e52686a7a6e3261386234494149447030366362326a52353939313363586c354f556c4d544178597432356471635068324761785749696d616272480a347a467a7a6c4e644c686341414138494343414173476a7030715866465251556947566c5a59515141763337393965574c6c3271354f546b35444c47696c565637614771716d6133327a57500a78774e4f70784f6354716669647275624b49715336664634446d646b5a445258464d5874303747717170787a72716971796a4847436743416a7a5058317459697a726d73615a727665334b620a4e6d3034414d43662f76516e6a6843535656586c486f2b4879374963714b72714c7335354f37766444683650427a6a6e395656565659725236414c4144594138384d4144614f7657726572770a34635056334e78633234554c4677374b736a7a50365851326337766473752f33362b767264592f486f3871792f44676835422f7a35383966657662735756645355684b664f6e557147546c790a4a4d2f4a79656e6d395a4f364e5451306141304e4452366e30386e64626a63346e63356d486f2f6e623749735436697271394f39786b6b57525a454441425155464f44526f3066724f546b350a4f5a54534f2b72583458416f4c706372794f31325a3871792f50487a7a7a2f66334475555737444a4f556668346546435a57556c5872466968644b595a6a527576774e3061576b706257686f0a6f495151506e6e7935447647443330624a7052537a446d3355556f444145444547414e6a54435745704b7862742b3771334c6c7a337747414d357a7a496b727076334a7a63394e58725670560a356e61373135704d4a7177334d6f4d595978304166467a376e6d33333774313432375a7454465656754854706b6c785556495166665044422b5a716d2f5349494174463158586537336271750a3637725a624361717176367a70715a6d2f564e5050535873334c6b5432327732506e546f554733783473584b6b69564c346a4447712b7671366a53333236326154436143454f4b71717634450a414e556d6b346e70756735316458557959797755496253746f4b446770747749495854624e6a77382b4f43444841436773724b53496f5377377a4e642f35387a6e4e36356a444447534e4d300a4149443267694138366e6137675446324151422b34707a58502f4c49493461694337366d615272383655392f55695a4e6d7354486a52756e4f35334f7a594967524e585831387563633234320a6d77574d635130412f4567705663316d4d335735584f7131613963304150684c546b374f7946476a52756d63632f6a37332f2b4f334737335335716d3265783275344951776f474267534c470a324d34352f316c565657434d4153486b49613871626b6b704b43307456645053307549494951583139665761322b31577a57597a51516942706d6b33396373356839726157706c533273506a0a3857774841446879354d6a4e4d58484f3065444267356d717171687432376233504d52784336446a34754c6f63383839523975316136636450587055546b314e7661387945554b71727574630a313356566b695173792f4b5a4e5776576e4d6e4a79556b7a6d557a6a367572714e4a664c706270637267435078374e6834634b4637537757797975636338564c4266787168595746654d654f0a48637a68634b436550587371353836645538724b7974447a7a7a39667978684c6b79524a787867445167675251684168784745796d5a353934343033394173584c6a43627a615933623935630a7a63764c557745414e5451304c505234504b42706d6d59796d536768354b4f676f4b4477746d3362646d76547073336a6b69526c6d38316d4438615931746257716f4967444632795a456c2f0a41414264312b386f2f3441424139436b535a504970557558694e655075462f544353476345504b4c7957524b41494177565656446d7a52704d6d4c4d6d44472b6c336448756e4872496e65440a6972566f3059494441462b3262466d34494169543675727156497778745667737569694b6557617a2b5845413643614b59672b4d63576c415141446c6e4f734f68344f37584b364662372f390a747644474732396f3565586c4d5a7a7a434b66547156464b716356695161496f7272646172592b4c6f6868757456716a4353456e4343454164386a7a3570776a6c387531304f31326736496f0a75736c6b6f686a6a4936496f39764c70567854464c497646636c4f2f757134506d7a6476586d7a2f2f7633317035392b6d727a79796973344e6a5a5775484468416c6d2b664c6c36364e43680a653171386d787a36774945444e434d6a67396c7374743978356e733133367a6b6e415047474552522f4748486a6833346d322b2b4756685856366343414563494d566d573159434141464a620a573974337734594e753262506e6c324c4d5736754b497168357744637947646575336174774269444a6b32617147765872745541414c5a7432365970696b4959592f7479636e4a4b7a57627a0a30496147426f2f566168557070612b73584c6e79334a773563774b2b2f665a6239596b6e6e6c43614e577347662f2f37332f6d795a637336584c3136745a664c35654b4d4d595978766f49780a4876666969792f5765422f704249443136656e7072514d4341724c72362b735654644f4971716f6a414f41777066522f7a724b682f776b593764793555336a2f2f666456372b36706b5241550a554571527275757a4e323361394548333774335a6c31392b715142412f596f564b2b375a6c314b4b4d636133524b742b2b2b3233473936343235324d45414a643137584177454371717571320a64657657765167416b4a4b53516c3535355a5879535a4d6d50646d3061644f764b4b56745843365854696c39374a7476766e6b4d414d364b6f6a68595552547538586a5567494141306550780a464b3564757a596241496a4659714632752f3134666e372b4d4b66542b52586e7649567677665674386d526d5a6e5a7775393239434346634645574b454b70304f427754746d2f6658756b560a3151344147374f797368344f43416a496257686f554852644a36496f446765416a2b664d6d594e6e7a4a69424555496f4d4442514e5a4a64695146753544506e35655778344f42672f6654700a302f634e686e746e4a4d697966484e432b46366f3357352f4943556c525a646c2b534968684f7136726e504f565951514677514269614c343634675249774a31585466374a6f4752566c52550a6442504d4e7076746436637144683036684141416d63336d5331355a4f4143414941692f416742534641564e6e7a35646d54466a686e376b79424545414b4472656a744655515264317a564a0a6b7041674350396374323564545546424155744c53784f6d543538654d4733614e4149414a52365042774341364c714f4f4f66744141425556623146543557566c51674167444747523434630a716256743231613533594c65336e526442306f705552536c6d6e4e2b4d6a55316c586850532f756f7a44336274577658574f504a68424343774d424133304d3736626f4f4343476b367a6f510a516f716e5470314b38764c7970504c796369456c4a535677353836646459496748425a46455444477169694b6842445378767462375856643931454a30445274353434644f2f443036644e4e0a72372f2b75764c6969792b79465374575641714338494567434d674861466d5745514241554642512b795a4e6d6a5457372f48743237645866764c4a4a785141304d614e47396e6b795a4d4a0a516d6976782b4d426842443230724a324141447231362b6e3136356477336c35656572644f50507444542f7a7a444f7361644f6d704750486a6e70326472596879337a343847456649426f760a75646a6a3851436c744f6669785975744a704e7049774255326d7732555a496b32724a6c533459514f7268713161716a4c567130534549494253694b6f6f4f4257506a4d6d54504a53792b390a784652564256455537356a50374a316b6e484e2b7939596b786c6945472f46776564793463546f41674d6c6b416741416c387446764745755834364944414277346349466576546f55584c390a2b6e584e375859444955543241734d584f386341414a52536674757a4b4f6363636336314e39393855336334484f68326565375576444c55586235387566366c6c313753764b6b492f4637760a676e4f4f41594434774e506f2f343170694f2f394947386f56565555425934644f30595a597a776f4b4d6744414569534a4c6c785031335861614e6e3347772b482b437878783554786f775a0a77796d395963386154366a62766e2b37666a30414147765872675541344e392b2b363075797a4a777a6c58765a50424e436749416350333664547835386d5231364e4368686e4b31467935630a69504833333339506446336e37373737726d77776677463939393133444144415a44493164757151706d6b61787268355a57586c38745772562f386f53564a667874684c7a5a7333663438510a736d4456716c554a4d32624d434a496b36515676324f692b6b36656f714169586c35637a70394f4a6a68382f726877386550422b6737766c4e33324f5a2b4d6b2b324844686e4541414645550a4c367171716e484f7163666a41566d57653032614e4d6d305a637357642f667533564876337232567439392b57304d4952556d53424167686c5244434d63612f41674151516c797171756f490a49617870476a67636a6c59494954356f30434146627553754e4d5559327a524e2b39303445554b3341304675327253703833373638445938665068774267446f675163655548526476364d650a4555495663474f5336355253634c7664636274323764494341775031506e333661477657724a4542674c7664376b684e30774168524c7755384a4c334a33377839756341414a545353536b700a4b58704f546f34484148684f546f3779394e4e504238757948432f4c4d736359412b63634245487741666979706d6d333644632f50352b39393935373674436851366b6f6976444f4f2b396f0a434b456f6b386c305537384163426b416f487633377470662f7649585132422b35706c6e79496b544a78674e44673757642b2f65625467624b69636e68396e7464677741494d767937556b310a324f5679365661724e5330724b30764247442b2f66506e794e4e2b4861576c7033536d6c577743676938766c3468686a41766649555334734c4d52627432356c434345776d3832714941682b0a37636f42414343454e49416233722b76396533626c774d41756e6a78347663424151486c6d715939376e4b35564570706832624e6d7232556c7061577532584c6c6d734141506e352b596c4f0a707a505037585a7a3846494f684e422b4141444f2b58584f75556f70465477656a393630616450752b666e35635a4d6d54547230374c5050536b366e387a6e474750502b39693078663466440a67572b336250656a4a7741334e696e57726c307250504c494936696b7045536c6c47714e2b39314750773471696a496641496a4c35654b534a4b553939645254582f7a7462332f626a5244690a4c377a776773336a38537a524e4f30786c38756c69714b49455549584d4d626e41414473647673527a6e6b4f334367487869305779356a35382b657673566773362b3132657930684a4d52750a74362f544e4b326c706d6b61495951304d6c546f71362b2b2b71466475336266456b4a436650703175393076352b626d7a69736f4b4b674241486a757565635348513748546631716d6f59410a34434141674b7171687262426934714b384934644f32356b322f6b44357043514550624a4a352b515a73326133625232586d376d6d3547496334357161327431693855797536367562734c630a75584d2f4677536879755078644a4a6c4f554c586463486c637433592f2f597534593246397356776934754c3865725671775643434953486879743353316a2f6e5a432f582f37754e4461650a6e353950567178596f6332644f2f644653756b2f5a466e6d446f644474316773307767683866506d7a667333357a7a51365852326c32555a564657564c52614c6f4f7636795575584c7530480a4141674f4476367475727136526c58565946335877655078694a716d765a65656e6e3447593978535664552f4e3135434738766d3858686f6f2f4562616f574668666976662f327251436d460a37372f2f2f69616e624f7948634d3742532b57675737647548783836644f676a71395536734b47685158613733525a5a6c742b654d57504763796b704b585731746256744165426868384f680a593478315552537071716f466978637674746655314a4338764c7950424548344f6941676f4b764c355649614768706f514544416e477658726a3246454b7047434c555442414735335737410a6a59536f71717169626471305953556c4a593535382b61744949546331473941514d414d54644d53353832623979506e504e4468634e797533394d417341384130417376764842667872426e0a7a783638617455717762737a72574b6a594d374e7a57584e6d6a556a4e545531576c35656e677741594461626e6436745a51514175715a70334c7638496276647269714b30744c6a385979770a322b315079374c637a2b567943533658532f58744548715859703051676e526456774675784b48486a68314c476a7541527344736331513154514e4e303154664839796c624d434b465375300a447a3734414b39657658715871717176424163484d3049497474767473747674627556774f4b4964446b64337539327579724b7357363157415750386d7941493033627332434576583736630a7061616d4e68424344675147426d4c4f75654c7865465358797857673633714d7275742f566c55564e45327252516970366f30417532713332784541674b496f534e64315664643156644d300a465346307a365631392b37646550763237637a6c637147777344446c2f66666631774275414c6a7865485664563230324777634147445671464a636b36576b412b446b774d464251565655580a525647524a4b6d723257794f64727664447a736344706b5167674d444134577171716f334f3366757648586f304b486b68526465594e7532625a4d6c535a724a474b737a6d38314d313358650a304e44675151685a4d6362744353472b4750704e3262306855314a5255614555467866545661745737584b3558432f35394f74774f475333322f3367586652376d54453262646d795a5736340a2f2b6d6e6d344543515243675a382b657974476a52773356746b4d6849534873314b6c54704766506e747150502f366f784d62473667434177384c434c747073747464744e687377786f676f0a69716a52482f567539344b585077466a444152426f4979786d39396a6a444643694a74532b684941774e6d7a5a386d316139636f4951514341774d4e31346a776573366771717174535a4d6d0a31475179575a6f3061554a3158512b3457352f342b4869656c70596d724636394f6c31563154794c78564a7074566f466e394e4943414772315570744e687357424f45446d383357623832610a4e642b6d704b53517a7a2f2f48442f3434494f434b496f76654479654d7a6162546252594c4653534a4e38347553524a655949672f4c7435382b624d61725653536d6e7a32747061415144410a35584942787269357a57616a4e70754e4d73616169614a34527a6b4c4377767871362b2b797578324f34714a695a45624835734b44417845434b486d545a6f306f5532614e4b454130507a710a31617349414341374f357574586276325a3452516e43524a37775547426d4b7a326378386b313855526242617259496b5364634a4951746a596d4b6d45554b67626475322b4f4f505034594a0a45796149425155466e35764e35675354795854435a724e68713955716d73316d6b43514a4a456c794d6362794a556b364a346f69386d364c36774367774930645772326b704153765837382b0a6a524179393137364655587841383735674c5672313559664f6e5149773333716c36536d70704c743237637a4830353849647837526867343579676c4a595839394e4e506436705563334d470a76666a696933306147687143644633585256454556565752706d6e5561376b31535a4b3065797974474141754c467130364c746e6e6e6d472f5062626237537572673731364e4844384b6d4b0a39505230556c31644c66373636362f7967414544496b56522f484e4451344d5747426849424548345044633339397a783438647834774d45414142392b2f5a6c6d715a5255525435735750480a33432b3838454972414567436748444f6551734163434f457667734d44447738642b37633477414155365a4d4961316274385a486a68776867776350356773584c76546b3565565a544362540a45357a7a766f716957436d6c467852464b56712b66506d6e2b666e357738786d63777446556241737935364b696f70337834775a342f6a737338394d466f746c744b37726f6e6533726661350a353537624137645a70543137396d44666966556550587238626876386c566465455373714b73597778737741414971694e495347687534704b79766a502f373449784e4645523838654e414a0a414442333774772b4a704e70494f653843774359414b4161495853474d62622f2b656566767767414d482f2b664862303646466973566a346878392b4b4d6645784a426a783436704141424c0a6c79364e307a5174564e66317070716d586557634831792b66486c35656e72366a35716d74516341714b75722b395671745437327969757631446243434149416667663965674467583757310a74556332626472304d514441337231373866314f7961656d70704b4c46792f5375726f3646426f616168676e7145574c466b4b4c4669314d30366450393664757868397163584678644d43410a41564b2f6676326b724b7773767771655245524553456c4a53654c3036644d4e3934754b696d4c392b765754706b36644b6851564657467676506c654462337878687634795365664643496a0a4936566e6e333157414c6a3361666633336e767664797467516b494342594f36334c4e6e442b376274363855485230745a575a6d2b724f725369496a49365845784554787a546666784e35510a346a32664f5776574c4e4b31613163574652556c44526f3053495247572f6d4c466933716d5a6d5a65636556627637382b5a485a32646e4b3030382f7261616e702b76547030382f335367560a3447624c79387537702f79636333516e66643365696f754c6358523039463178637264426f746d7a5a374e2f2f6574662b4d795a4d2f71564b31667536546a4f6e6a3262314e6658513674570a72664450502f2f4d616d747263555245684f7079755a5337785367424148776e587336644f34633435785141514a496b777a516a4f546d5a4f70314f4b7373797a4a73335478342b664c69650a6e35395034754c69664e774f7a47617a6672746c37744f6e44394d306a545a74326c5366506e32364d6e373865423367686c4c33376474486a68303778704f546b336c7061536c4b546b35470a4f336675354e753262644f4844782f4f4c6c793451474a6a59322b767a34796d545a7447486e726f4954353438474265566c61475843345872462b2f586c75795a416e372b757576686544670a59427755464b52362b65484e4e46796e30776d4d4d586a3131566468353836644e38646457466949313635644b376a64626851544579506679776f64503336633174585667615a70554646520a51643537377a30554642544567344f44627a6b726d7036655473614f4859744b53307435636e497950336a774944702f2f6a79614e6d32616676723061584c6777414861706b306266667a340a38516f684245615048713076574c43676e6450704c4664563956386d6b326c427332624e5070303362393731676f49435331565656626a623758355a3037524858433658624c5661426266620a7665376c6c312b656b353665546d3750767934724b384f7256362f4736656e70384d45484837426666766d4652455a47717057566c596173624646524553346f4b4241595933656c6f3738500a4358434f706b795a776e3736365366537432396677326537664d6468584334585872703071574930474a36536b6b49755837354d505234504d70764e687348734b793449414e436c537866440a555a42313639617873724979597246592b50547030355568513459596972316e5a5758527658763330706b7a5a3670477a7744753272554c373979356b7a6d6454755279756251544a3034590a327530714c437a45323764765a7736484134574668526c65556e7633376b3056526147694b454a6f614b6869394f427a373936394b574f4d50767a7777397862526b4866745773583968614f0a3334735169766452526f7a784251436f5151674675743375507a5047774f5078714951514c456d5348685155314858526f6b586666765452522f684f4a393833624e694133332f2f66565a640a585932584c56746d4743657071616d6b6f714b43317466586f7a767446507661375942476b7964505a67634f484341416f4656585678734738364242673168316454564743476c4774796e540a30744c494e39393877774141756e667662766a464a53636e302f72366574717357544e6558467873744a6f6e394f37646d386d79544675336271322f2f2f37376873384154706777675a302b0a665a71456834647237377a7a6a694764374e323746322f5a736f566476486752425155467155594c4a3936504d392b74445273323747626852482f4f4150704f4a4858733246482f34494d500a5a4144676b795a4e6f6a7433376c527a636e4b6559497a396f37613246685246555448476e4244434d4d6167367a6f6f697149434149696953473032473869796e4c566d7a5a714e4a53556c0a2b45346e547a6a6e61506a773461793675687137584b372f465a77303569776f4a435345586274324451385a4d6b537271716f79444f61655058734b3164585665506e79355962333345744b0a53764335632b635978686a3849665a7a357377684451304e564e4d30654f71707077794465635349456252703036616b66667632656c5a576c754861302f506d7a61506666666364377457720a6c2f623232323862376c6461576b70644c68645356565537647579596f62483569734177786941734c4d77776d49634f48586f547a50345567526b386550444e45306d4e53397275334c6c540a4177443034494d50487553632f38566b4d6c575954435a71735669594b4970414341487643584a714e70757079575436675241795a6332614e52735048547030567a4433374e6c542b4f57580a582f42662f764b582f7a57632b437a307a586f492f7036364451304e4652774f782b2f4f647432727a5a6f3136325974596e394363304f47444b454f68344d71696749354f546c475878794b0a696f71697676724d5a57566c686961427a7a4a6675484442727a744e754c632b73385068774a716d7155614c6a652f62747739763272534a5862313646636647787436544d7a64756a6538300a53556c4a5555614e476d55497a47765772474646525555304d4442517639397455336c356559474d735567414341474174727175577a48474c6b4c494a5954516c7a55314e556332624e6a670a67427347386f35672f6b2f6942495745684167784d54476d334e7863763671414a69516b694a303664544b566c5a555a726f3957556c4b4359324a6970494544422f7056425854496b4345300a49534642696f2b506c374b7a732f324b5a735447787071536b704c38716a57586d35764c4f6e546f594d724d7a50524c4a346d4a69574a49534967704f6a72616e7971675a4e536f55574a300a644c52663130414d477a614d44687734554f725872352b556d707071754e2b6751594e6f5245534561634b4543534c632b326f4d644c2f6f684b38745862723062742f376a2b49456a5230370a566e4134484c69696f6b4c33787a4a506e446952565664583432765872686e6d51724e6d7a534c6666504d4e7778694431576f31504f4e386c664f4467345035752b2b2b61376879666d526b0a4a464e566c547a7777415063614f56387a6a6d614f336375505872304b50566530474e494a7839393942486574476b5438336738714c362b33764131454b576c706269676f454151424145490a4965722b2f66734e563836767136756a6e484e342f50484844646662384f573952305245474b376d57565a57686b744b536b5246555769544a6b3155535a4a6b68424438384d4d50364c48480a48754d4c466979345939373366786f6e5938654f4a5241624779764e6d54504872344c63346548686674646e397332342f7633372b3131594f796f715375725470343955576c7071754f4c6c0a6942456a36422b6f4167726a78343858327256725a30704c532f4f6e716965654e57755745424d5449773066507478776e486e3337743034506a35656a49794d394d7379447830366c4134590a4d45434b6a6f37327139683457466759363953706b366c627432352b72566274327255546f714f6a7056577256686b7577503666786f6d765a6a554b4377746a5a3836634d58782f6834384c0a74573362317643644a6a4e6e7a69546e7a35396e474f502f4347654f6a49796b486f2b48746d3764576938714b6a4c734f475a6b5a416a6c35655634384f44426d7665496c7545696754374f0a3743304363392b326239382b7648486a52755a774f4a412f30597968513464537539314f72566172587a554a313635647938724b79676a47324b3862576e4e7a63396e35382b6678685173580a39472b2f2f645a76332b6f2f68524f373355346c53654c594b4a67424143556c4a516c4f70784e76334c6a52734a4476762f382b2f765858582b6e64547072635330685656616b763863536f0a3539366e5478397173396c496d7a5a7439505430644d4d583947526b5a41696e547030695862703030593243476277566a61356676343434353462424441426b783434647a466473334369590a45784d54716350686f4661726c62647533646f776d487630364d454b437774703538366439624b794d722b794b302b6550456d36644f6c69474d7a7766344154622f6f4342415947477273680a312b76784333333639504872796f5055314653536c4a516b526b564653554f47445048724873446f36476870394f6a5249767a5071597637746e58723172477773444170495348686673374f0a7a65626c65554b66506e314d47526b5a68716e58337231373861785a7334546f3647685456465355595a32556c7062692f763337532f487838564a5355704a686e657a6676353947526b5a4b0a30644852666a6d415a57566c74464f6e54715970553662345253756e54703071524564486d2f79394c2f492f6a5a4f596d4267704c69354f41714d34345a796a734c4177735675336270492f0a5843677a4d2f506d50527a2b35476234376a547033627533583579355435382b4c4451303142515a47656b585a35347759594c51745774584b5430393354426e4c6977737850487838614b330a6d723168586c6c55565053484f484e3866447a7430614f4871572f6676762f726e4a6c7a6a6a4447517274323761514643786234785a6e2f4c3344696c322f467654653064757a59305251580a462b6633525475526b5a462b58536f7a652f5a73456873624b79556e4a34762b5849305247526e4a596d4e6a7059534542504876662f2b375835613561396575556d3575726d4672736d2f660a506a786f30434378652f66754a6e2b7353585a32396b32645a47526b474e5a4a646e5932366465766e7a52382b4844524831305746425377486a31362b4858624641436742517357734c5a740a32306f5959384e58592f77333465526541714f7859386579697863766b766a346547587834735747517965566c5a584d5a444c78337231376130623778636247557643575651674f446c594b0a4377734e38634f777344426d73566849634843773371564c463956497257746f4e4c614848333559382b5055446b3549534741756c7774313774785a2b3976662f6e626655393365526849530a45716a4c35554c2b6a4d326e4535504a78414d444131562f2b2f6c37764b354c6c7936736566506d324e392b2f3030342b58386d624d74547a5a4169426741414141424a52553545726b4a670a67673d3d0a	\N	info@yourcompany.com		\N	1	195	not_done	\N	1	2026-12-31 07:24:33.837563	1	\N	\N	\N	1	17	31	12	\N	\N	1	t	1	1014	1015	1017	1	2	5	round_per_line	4	t	5	6	4	Dear Sir/Madam,\n\nOur records indicate that some payments on your account are still due. Please find details below.\nIf the amount has already been paid, please disregard this notice. Otherwise, please forward us the total amount stated below.\nIf you have any queries regarding your account, Please contact us.\n\nThank you in advance for your cooperation.\nBest Regards,	\N	\N	\N	invoice_number	\N	t	t	\N	not_done	not_done	not_done	not_done	not_done	not_done	not_done	not_done	not_done	\N	\N
\.


--
-- Data for Name: res_currency; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.res_currency (id, name, symbol, rounding, decimal_places, active, "position", currency_unit_label, currency_subunit_label, create_uid, create_date, write_uid, write_date) FROM stdin;
2	USD	$	0.010000	2	t	before	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:24:25.594128
3	VEF	Bs.F	0.000100	4	f	after	Bolivar	Centimos	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
4	CAD	$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
5	CHF	CHF	0.010000	2	f	after	Franc	Centimes	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
6	BRL	R$	0.010000	2	f	before	Real	Centavos	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
7	CNY	¥	0.010000	2	f	before	Yuan	Fen	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
8	COP	$	0.010000	2	f	before	Peso	Centavos	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
9	CZK	Kč	0.010000	2	f	after	Koruna	Halers	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
10	DKK	kr	0.010000	2	f	before	Krone	Ore	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
11	HUF	Ft	1.000000	0	f	after	Forint	Filler	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
12	IDR	Rp	0.010000	2	f	before	Rupiah	Sen	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
13	LVL	Ls	0.010000	2	f	after	Lats	Santims	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
14	NOK	kr	0.010000	2	f	before	Krone	Ore	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
15	XPF	XPF	1.000000	0	f	after	Franc	Centimes	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
16	PAB	B/.	0.010000	2	f	after	Balboa	Centesimo	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
17	PLN	zł	0.010000	2	f	after	Zloty	Groszy	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
18	SEK	kr	0.010000	2	f	after	Krona	Ore	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
19	ARS	$	0.010000	2	f	before	Peso	Centavos	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
20	INR	₹	0.010000	2	f	after	Rupees	Paise	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
21	AUD	$	0.010000	2	f	before	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
22	UAH	₴	0.010000	2	f	after	Hryvnia	Kopiyka	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
23	VND	₫	1.000000	0	f	after	Dong	Xu	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
24	HKD	$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
25	JPY	¥	1.000000	0	f	before	Yen	Cen	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
26	BGN	лв	0.010000	2	f	after	Lev	Stotinki	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
27	LTL	Lt	0.010000	2	f	after	Litas	Centas	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
28	RON	lei	0.010000	2	f	after	Leu	Bani	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
29	HRK	kn	0.010000	2	f	after	Kuna	Lipa	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
30	RUB	руб	0.010000	2	f	after	Ruble	Kopek	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
31	TRY	₺	0.010000	2	f	after	Lira	Kurus	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
32	KRW	₩	0.010000	2	f	after	Won	Chon	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
33	MXN	$	0.010000	2	f	before	Pesos	Centavos	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
34	MYR	RM	0.010000	2	f	after	Ringgit	Sen	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
35	NZD	$	0.010000	2	f	before	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
36	PHP	Php	0.010000	2	f	after	Peso	Centavos	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
37	SGD	$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
38	ZAR	R	0.010000	2	f	before	Rand	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
39	CRC	₡	0.010000	2	f	before	Colon	Centimos	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
40	MUR	Rs	0.010000	2	f	after	Rupee	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
41	XOF	CFA	1.000000	0	f	after	Franc	Centimes	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
42	XAF	FCFA	1.000000	0	f	after	Franc	Centimes	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
43	UGX	USh	1.000000	0	f	after	Shilling	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
44	HNL	L	0.010000	2	f	after	Lempira	Centavos	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
45	CLP	$	0.010000	2	f	after	Peso	Centavos	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
46	UYU	$	0.010000	2	f	after	Peso	Centesimos	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
47	AFN	Afs	0.010000	2	f	after	Afghani	Puls	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
48	AOA	Kz	0.010000	2	f	after	Kwanza	Centimos	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
49	XCD	$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
50	AMD	դր.	0.010000	2	f	after	Dram	Luma	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
51	AWG	Afl.	0.010000	2	f	after	Guilder	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
52	AZN	m	0.010000	2	f	after	Manat	Qapik	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
53	BSD	B$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
54	BHD	BD	0.001000	3	f	after	Dinar	Fils	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
55	BDT	৳	0.010000	2	f	after	Taka	Paisa	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
56	BBD	Bds$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
57	BYR	BR	0.010000	2	f	after	Ruble BYR	Kapeyka	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
58	BYN	Br	0.010000	2	f	after	Rubles	Kopeks	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
59	BZD	BZ$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
60	BMD	BD$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
61	BTN	Nu.	0.010000	2	f	after	Ngultrum	Chhertum	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
62	BOB	Bs.	0.010000	2	f	after	Boliviano	Centavos	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
63	BAM	KM	0.010000	2	f	after	Mark	Fening	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
64	BWP	P	0.010000	2	f	after	Pula	Thebe	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
65	BIF	FBu	0.010000	2	f	after	Franc	Centime	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
66	KHR	៛	0.010000	2	f	after	Riel	Sen	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
67	KYD	$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
68	KMF	CF	0.010000	2	f	after	Franc	Centime	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
69	CDF	Fr	0.010000	2	f	after	Franc	Centime	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
70	CUP	$	0.010000	2	f	after	Peso	Centavos	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
71	ANG	ƒ	0.010000	2	f	after	Guilder	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
72	CYP	£	0.010000	2	f	after	Euros	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
73	DJF	Fdj	0.010000	2	f	after	Franc	Centime	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
74	DOP	RD$	0.010000	2	f	before	Pesos	Centavos	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
75	ECS	S/.	0.010000	2	f	after	Sucre	Centavos	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
76	EGP	E£	0.010000	2	f	after	Pound	Piastres	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
77	SVC	¢	0.010000	2	f	after	Colones	Centavo	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
78	ERN	Nfk	0.010000	2	f	after	Nakfa	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
79	ETB	Br	0.010000	2	f	after	Birr	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
80	FKP	£	0.010000	2	f	after	Pound	Penny	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
81	FJD	FJ$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
82	GEL	ლ	0.010000	2	f	after	Lari	Tetri	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
83	GIP	£	0.010000	2	f	after	Pound	Penny	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
84	QTQ	Q	0.010000	2	f	after	Quetzales	Centavo	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
85	GNF	FG	0.010000	2	f	after	Franc	Centime	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
86	GYD	$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
87	HTG	G	0.010000	2	f	after	Gourde	Centime	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
88	ISK	kr	0.010000	2	f	after	Krona	Aurar	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
89	IRR	﷼	0.010000	2	f	after	Dinar	Fils	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
90	IQD	 ع.د	0.001000	3	f	after	Dinar	Fils	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
91	ILS	₪	0.010000	2	f	after	Shekel	Agorot	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
92	JMD	$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
93	JOD	 د.ا 	0.001000	3	f	after	Dinar	Fils	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
94	KZT	лв	0.010000	2	f	after	Tenge	Tiin	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
95	KES	KSh	0.010000	2	f	after	Shilling	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
96	KWD	 د.ك 	0.001000	3	f	after	Dinar	Fils	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
97	KGS	лв	0.010000	2	f	after	Som	Tyiyn	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
98	LAK	₭	0.010000	2	f	after	Kip	Att	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
99	LBP	ل.ل	0.010000	2	f	after	Pound	Piastres	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
100	LSL	M	0.010000	2	f	after	Loti	Sente	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
101	LRD	L$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
102	LYD	 ل.د 	0.001000	3	f	after	Dinar	Dirham	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
103	MOP	MOP$	0.010000	2	f	after	Pataca	Sin	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
104	MKD	ден	0.010000	2	f	after	Denar	Deni	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
105	MGA	Ar	0.010000	2	f	after	Ariary	Iraimbilanja	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
106	MWK	MK	0.010000	2	f	after	Kwacha	Tambala	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
107	MVR	.ރ	0.010000	2	f	after	Rufiyaa	Laari	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
108	MRO	UM	0.010000	2	f	after	Ouguiya	Khoums	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
109	MRU	UM	0.010000	2	f	after	Ouguiya	Khoums	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
110	MDL	L	0.010000	2	f	after	Leu	Ban	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
111	MNT	₮	0.010000	2	f	after	Tugrik	Mongo	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
112	MAD	DH	0.010000	2	f	after	Dirham	Centimes	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
113	BND	$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
114	DZD	DA	0.010000	2	f	after	Dinar	Centimes	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
115	GHS	GH¢	0.010000	2	f	after	Cedi	Pesewas	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
116	GMD	D	0.010000	2	f	after	Dalasi	Butut	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
117	ZRZ	Ƶ	0.010000	2	f	after	Zaire	Likuta	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
118	MZN	MT	0.010000	2	f	after	Metical	Centavo	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
119	MMK	K	0.010000	2	f	after	Kyat	Pya	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
120	NAD	$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
121	NPR	₨	0.010000	2	f	after	Rupee	Paisa	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
122	ALL	L	0.010000	2	f	after	Lek	Qindarke	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
123	NIO	C$	0.010000	2	f	after	Cordoba	Centavos	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
124	NGN	₦	0.010000	2	f	after	Naira	Kobo	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
125	KPW	₩	0.010000	2	f	after	Won	Chon	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
126	ZWD	Z$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
127	ZMK	ZK	0.010000	2	f	after	Kwacha	Ngwee	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
128	YER	﷼	0.010000	2	f	after	Rial	Fils	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
129	VUV	VT	0.010000	2	f	after	Vatu	\N	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
130	UZS	лв	0.010000	2	f	after	Som	Tiyin	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
131	AED	د.إ	0.010000	2	f	after	Dirham	Fils	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
132	UAG	₴	0.010000	2	f	after	Hryvnia	Kopiyka	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
133	TMM	m	0.010000	2	f	after	Manat	Tenge	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
134	TND	DT	0.001000	3	f	after	Dinar	Millimes	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
135	TTD	$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
136	TOP	T$	0.010000	2	f	after	Paanga	Seniti	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
137	THB	฿	0.010000	2	f	after	Baht	Satang	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
138	TZS	TSh	0.010000	2	f	after	Shilling	Senti	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
139	TJS	TJS	0.010000	2	f	after	Somoni	Diram	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
140	TWD	NT$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
141	SYP	£	0.010000	2	f	after	Pound	Piastrp	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
142	SZL	E	0.010000	2	f	after	Lilangeni	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
143	SRG	$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
144	SDD	£Sd	0.010000	2	f	after	Dinar	Fils	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
145	SDG	ج.س.	0.010000	2	f	after	\N	\N	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
146	LKR	Rs	0.010000	2	f	after	Rupee	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
147	SSP	£	0.010000	2	f	after	Pounds	Piasters	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
148	GBP	£	0.010000	2	f	before	Sterling	Penny	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
149	SOD	Sh.	0.010000	2	f	after	Shillings	Senti	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
150	SBD	SI$	0.010000	2	f	after	Dollars	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
151	SLL	Le	0.010000	2	f	after	Leone	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
152	SCR	SR	0.010000	2	f	after	Rupee	Cents	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
153	RSD	din.	0.010000	2	f	after	Dinar	Para	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
154	SAR	SR	0.010000	2	f	after	Riyal	Halala	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
155	STD	Db	0.010000	2	f	after	Dobra	Centimo	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
156	ITL	₤	0.010000	2	f	after	Lira	Centesimo	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
1	EUR	€	0.010000	2	t	after	Euros	Cents	\N	\N	1	2026-12-31 07:24:33.837563
157	WST	WS$	0.010000	2	f	after	Tala	Sene	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
158	SHP	£	0.010000	2	f	after	Pound	Penny	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
159	RWF	RF	0.010000	2	f	after	Franc	Santime	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
160	RUR	R	0.010000	2	f	after	Ruble	Kopek	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
161	QAR	QR	0.010000	2	f	after	Rial	Dirham	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
162	PLZ	zł	0.010000	2	f	after	Zloty	Grosz	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
163	PEN	S/	0.010000	2	f	before	Inti	Centimes	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
164	PYG	₲	0.010000	2	f	after	Guarani	Centimos	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
165	PGK	K	0.010000	2	f	after	Kina	Toea	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
166	PKR	Rs.	0.010000	2	f	after	Rupee	Paisa	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
167	OMR	ر.ع.	0.001000	3	f	after	Rial	Baisa	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
168	CVE	$	0.010000	2	f	after	Escudo	Centavo	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
169	SKK	Sk	0.010000	2	f	after	Koruna	Halier	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
170	YUM	дин.	0.010000	2	f	after	Dinar	Para	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
171	GTQ	Q	0.010000	2	f	after	Quetzal	Centavo	1	2026-12-31 07:23:57.324903	1	2026-12-31 07:23:57.324903
\.


--
-- Data for Name: res_partner; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.res_partner (id, name, company_id, create_date, display_name, date, title, parent_id, ref, lang, tz, user_id, vat, website, comment, credit_limit, barcode, active, customer, supplier, employee, function, type, street, street2, zip, city, state_id, country_id, email, phone, mobile, is_company, industry_id, color, partner_share, commercial_partner_id, commercial_company_name, company_name, create_uid, write_uid, write_date, message_main_attachment_id, message_bounce, signup_token, signup_type, signup_expiration, partner_gid, additional_info, picking_warn, picking_warn_msg, debit_limit, last_time_entries_checked, invoice_warn, invoice_warn_msg, is_member, is_associated_people, barcode_base, cooperative_state, shift_type, final_standard_point, final_ftop_point, date_alert_stop, date_delay_stop) FROM stdin;
2	OdooBot	1	2026-12-31 07:23:57.324903	OdooBot	\N	\N	\N	\N	fr_FR	\N	\N	\N	\N	\N	\N	\N	f	f	f	f	\N	contact	\N	\N	\N	\N	\N	\N	odoobot@example.com	\N	\N	f	\N	0	t	2	\N	\N	1	1	2026-12-31 07:24:29.043585	\N	0	\N	\N	\N	\N	\N	no-message	\N	\N	\N	no-message	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
1	Ma Coop (test)	1	2026-12-31 07:23:57.324903	Ma Coop (test)	\N	\N	\N	\N	fr_FR	\N	\N	\N	http://www.yourcompany.com	\N	\N	\N	t	f	\N	\N	\N	contact		\N			\N	\N	info@yourcompany.com		\N	t	\N	0	t	1	Ma Coop (test)	\N	\N	1	2026-12-31 07:24:33.837563	\N	0	\N	\N	\N	\N	\N	no-message	\N	\N	\N	no-message	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
8	Arthur	1	2026-12-31 07:24:33.837563	Alice, Arthur	\N	\N	7	\N	fr_FR	\N	\N	\N	\N	\N	0	\N	t	f	f	f	\N	contact	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	\N	0	t	7	\N	\N	1	1	2026-12-31 07:24:33.837563	\N	0	\N	\N	\N	\N	\N	no-message	\N	0.00	\N	no-message	\N	f	t	1002	\N	\N	\N	\N	\N	\N
4	Public user	1	2026-12-31 07:23:57.324903	Public user	\N	\N	\N	\N	fr_FR	\N	\N	\N	\N	\N	\N	\N	f	t	f	f	\N	contact	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	\N	0	t	4	\N	\N	1	1	2026-12-31 07:23:57.324903	\N	0	\N	\N	\N	\N	\N	no-message	\N	\N	\N	no-message	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
6	Portal User Template	1	2026-12-31 07:23:57.324903	Portal User Template	\N	\N	\N	\N	fr_FR	\N	\N	\N	\N	\N	\N	\N	f	f	f	f	\N	contact	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	\N	0	t	6	\N	\N	1	1	2026-12-31 07:23:57.324903	\N	0	\N	\N	\N	\N	\N	no-message	\N	\N	\N	no-message	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
3	Administrator	1	2026-12-31 07:23:57.324903	Administrator	\N	\N	\N	\N	fr_FR	\N	\N	\N	\N	\N	\N	\N	t	f	f	f	\N	contact	\N	\N	\N	\N	\N	\N	admin@example.com	\N	\N	f	\N	0	f	3	\N	\N	1	1	2026-12-31 07:24:29.043585	\N	0	\N	\N	\N	\N	\N	no-message	\N	\N	\N	no-message	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
5	Default User Template	1	2026-12-31 07:23:57.324903	Default User Template	\N	\N	\N	\N	fr_FR	\N	\N	\N	\N	\N	\N	\N	f	f	f	f	\N	contact	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	\N	0	t	5	\N	\N	1	1	2026-12-31 07:24:29.043585	\N	0	\N	\N	\N	\N	\N	no-message	\N	\N	\N	no-message	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
10	Dan	1	2026-12-31 07:24:33.837563	Dan	\N	\N	\N	\N	fr_FR	\N	\N	\N	\N	\N	\N	\N	t	f	f	f	\N	contact	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	\N	0	t	10	\N	\N	1	1	2026-12-31 07:24:33.837563	\N	0	\N	\N	\N	\N	\N	no-message	\N	\N	\N	no-message	\N	f	f	1004	\N	\N	\N	\N	\N	\N
11	Eve	1	2026-12-31 07:24:33.837563	Eve	\N	\N	\N	\N	fr_FR	\N	\N	\N	\N	\N	\N	\N	t	f	f	f	\N	contact	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	\N	0	t	11	\N	\N	1	1	2026-12-31 07:24:33.837563	\N	0	\N	\N	\N	\N	\N	no-message	\N	\N	\N	no-message	\N	t	f	1005	\N	\N	\N	\N	\N	\N
12	Zoé	1	2026-12-31 07:24:33.837563	Bob, Zoé	\N	\N	9	\N	fr_FR	\N	\N	\N	\N	\N	0	\N	t	t	f	f	\N	contact	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	\N	0	t	9	\N	\N	1	1	2026-12-31 07:24:33.837563	\N	0	\N	\N	\N	\N	\N	no-message	\N	0.00	\N	no-message	\N	f	t	1006	\N	\N	\N	\N	\N	\N
7	Alice	1	2026-12-31 07:24:33.837563	Alice	\N	\N	\N	\N	fr_FR	\N	\N	\N	\N	\N	\N	\N	t	f	f	f	\N	contact	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	\N	0	t	7	\N	\N	1	1	2026-12-31 07:24:33.837563	\N	0	\N	\N	\N	\N	\N	no-message	\N	\N	\N	no-message	\N	t	f	1001	alert	standard	-1	2	2027-01-20	\N
9	Bob	1	2026-12-31 07:24:33.837563	Bob	\N	\N	\N	\N	fr_FR	\N	\N	\N	\N	\N	\N	\N	t	f	f	f	\N	contact	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	\N	0	t	9	\N	\N	1	1	2026-12-31 07:24:33.837563	\N	0	\N	\N	\N	\N	\N	no-message	\N	\N	\N	no-message	\N	t	f	1003	vacation	ftop	\N	3	\N	\N
\.


--
-- Data for Name: res_users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.res_users (id, active, login, password, company_id, partner_id, create_date, signature, action_id, share, create_uid, write_uid, write_date, alias_id, notification_type, odoobot_state, pos_security_pin) FROM stdin;
10	f	eve@example.org	$pbkdf2-sha512$25000$4ZyzNgZACME4Z.yd01rrPQ$nu7W9iFeUR3WJJ.EuFUBbCS8.NW86U45aIb8NsQXeuDsiKd9ey8Ba45Jbx8JC07pp6vBFjPVu6ZAt6MoChKxDA	1	11	2026-12-31 07:24:33.837563	\N	\N	t	1	1	2026-12-31 07:24:33.837563	\N	email	not_initialized	\N
2	t	admin	$pbkdf2-sha512$25000$EcKYE.J8z1kLgRBizLnXWg$ep/hSoOChg/JwUHamWVh1C.boMq6qPzE0O7pBOWadc2a1pAM6uAsZEiZO32mFkQLLtMRGAbEugbLPKTxZA2nZA	1	3	2026-12-31 07:23:57.324903	<span data-o-mail-quote="1">-- <br data-o-mail-quote="1">\nAdministrator</span>	\N	f	1	1	2026-12-31 07:24:29.043585	\N	email	not_initialized	\N
1	f	__system__	\N	1	2	2026-12-31 07:23:57.324903	<span data-o-mail-quote="1">-- <br data-o-mail-quote="1">\nSystem</span>	\N	f	\N	1	2026-12-31 07:24:29.043585	\N	inbox	not_initialized	\N
3	f	default	\N	1	5	2026-12-31 07:23:57.324903	\N	\N	f	1	1	2026-12-31 07:24:29.043585	\N	email	not_initialized	\N
6	t	alice@example.org	$pbkdf2-sha512$25000$.X8PIURIKWWMUcoZw5izNg$1bXACbPx7FnvnALZgAeX1BMaVYk4h4GB5JrHN1QFdK2ClvXgear2FukvdPsZ2yqNWts1Vqji667hlid12MB1eQ	1	7	2026-12-31 07:24:33.837563	\N	\N	t	1	1	2026-12-31 07:24:33.837563	\N	email	not_initialized	\N
7	t	arthur@example.org	$pbkdf2-sha512$25000$H4Nwbg1hjLE2hhDC.D.nNA$KLZoK47qnbxN3ks9DLB4hfychn/N2jfEOp5QCAeIguAhjlLIsdPyqlw8sHdB7qGHXr9COgxT7/09hKoTvV9tkQ	1	8	2026-12-31 07:24:33.837563	\N	\N	t	1	1	2026-12-31 07:24:33.837563	\N	email	not_initialized	\N
8	t	bob@example.org	$pbkdf2-sha512$25000$BQCg9P4f4xzjfK.1FsLYGw$rW4Ag2uJ8ueN4Qzf86Od0pvq4Cx3HTxzdscA6.BzqRdlMgAKIWffrn5kFZiD1erKWURDhH31aCzKoH2dWbnr4w	1	9	2026-12-31 07:24:33.837563	\N	\N	t	1	1	2026-12-31 07:24:33.837563	\N	email	not_initialized	\N
9	t	dan@example.org	$pbkdf2-sha512$25000$Y0wppZSytlYKwRjDOCdEaA$rV2Ueqa/vLgG1.t7aI1GPfslKHbTuJGVkPNUH47iwWfUqbO3hENlMvegotrGFIMZkKBeSSh/yq28IUsS1ChQEQ	1	10	2026-12-31 07:24:33.837563	\N	\N	t	1	1	2026-12-31 07:24:33.837563	\N	email	not_initialized	\N
4	f	public	$pbkdf2-sha512$25000$oRQiZCxFaA3BeM.5d67VOg$zj//.kT0GFqNrV28cEx8tQj0b6ugoV87vIsM0rp6vvjV960eLwC5i8pAWmFUQec3NembKkxpCe1jle4mlH8kwA	1	4	2026-12-31 07:23:57.324903	\N	\N	t	1	1	2026-12-31 07:23:57.324903	\N	email	not_initialized	\N
5	f	portaltemplate	\N	1	6	2026-12-31 07:23:57.324903	\N	\N	t	1	1	2026-12-31 07:23:57.324903	\N	email	not_initialized	\N
\.


--
-- Data for Name: shift_registration; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.shift_registration (id, partner_id, shift_id, state, exchange_state, is_technical, create_uid, create_date, write_uid, write_date) FROM stdin;
1	7	1	done	draft	f	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
2	7	2	open	draft	f	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
3	7	3	open	draft	f	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
4	7	4	waiting	in_progress	f	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
5	7	5	waiting	draft	f	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
6	7	6	cancel	draft	f	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
7	7	7	replaced	replaced	f	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
8	7	8	open	draft	f	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
9	9	9	open	draft	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
10	9	10	draft	draft	f	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
\.


--
-- Data for Name: shift_shift; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.shift_shift (id, name, date_begin, date_end, state, active, create_uid, create_date, write_uid, write_date) FROM stdin;
1	ALun-past	2026-12-03 07:24:33	2026-12-03 10:24:33	done	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
2	BLun-now	2026-12-31 06:12:33	2026-12-31 09:12:33	confirm	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
3	DLun-next	2027-02-25 07:24:33	2027-02-25 10:24:33	draft	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
4	CLun-offered	2027-01-28 07:24:33	2027-01-28 10:24:33	draft	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
5	AMar-leave	2027-02-04 07:24:33	2027-02-04 10:24:33	draft	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
6	AMer-cancelled	2027-02-05 07:24:33	2027-02-05 10:24:33	draft	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
7	AJeu-replaced	2027-02-06 07:24:33	2027-02-06 10:24:33	draft	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
8	AVen-closed	2027-02-07 07:24:33	2027-02-07 10:24:33	cancel	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
9	Flying team	2027-01-14 07:24:33	2027-01-14 10:24:33	draft	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
10	BSam-extra	2027-01-07 07:24:33	2027-01-07 10:24:33	draft	t	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
\.


--
-- Data for Name: stock_location; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.stock_location (id, parent_path, name, complete_name, active, usage, location_id, partner_id, comment, posx, posy, posz, company_id, scrap_location, return_location, removal_strategy_id, putaway_strategy_id, barcode, create_uid, create_date, write_uid, write_date, valuation_in_account_id, valuation_out_account_id) FROM stdin;
1	1/	Physical Locations	Physical Locations	t	view	\N	\N	\N	0	0	0	\N	f	f	\N	\N	\N	1	2026-12-31 07:24:16.142557	1	2026-12-31 07:24:16.142557	\N	\N
2	2/	Partner Locations	Partner Locations	t	view	\N	\N	\N	0	0	1	\N	f	f	\N	\N	\N	1	2026-12-31 07:24:16.142557	1	2026-12-31 07:24:16.142557	\N	\N
3	3/	Virtual Locations	Virtual Locations	t	view	\N	\N	\N	0	0	1	\N	f	f	\N	\N	\N	1	2026-12-31 07:24:16.142557	1	2026-12-31 07:24:16.142557	\N	\N
4	3/4/	Scrapped	Virtual Locations/Scrapped	t	inventory	3	\N	\N	0	0	0	\N	t	f	\N	\N	\N	1	2026-12-31 07:24:16.142557	1	2026-12-31 07:24:16.142557	\N	\N
5	3/5/	Inventory adjustment	Virtual Locations/Inventory adjustment	t	inventory	3	\N	\N	0	0	0	\N	f	f	\N	\N	\N	1	2026-12-31 07:24:16.142557	1	2026-12-31 07:24:16.142557	\N	\N
6	3/6/	Procurements	Virtual Locations/Procurements	t	procurement	3	\N	\N	0	0	0	\N	f	f	\N	\N	\N	1	2026-12-31 07:24:16.142557	1	2026-12-31 07:24:16.142557	\N	\N
7	3/7/	Production	Virtual Locations/Production	t	production	3	\N	\N	0	0	0	\N	f	f	\N	\N	\N	1	2026-12-31 07:24:16.142557	1	2026-12-31 07:24:16.142557	\N	\N
8	2/8/	Vendors	Partner Locations/Vendors	t	supplier	2	\N	\N	0	0	0	\N	f	f	\N	\N	\N	1	2026-12-31 07:24:16.142557	1	2026-12-31 07:24:16.142557	\N	\N
9	2/9/	Customers	Partner Locations/Customers	t	customer	2	\N	\N	0	0	0	\N	f	f	\N	\N	\N	1	2026-12-31 07:24:16.142557	1	2026-12-31 07:24:16.142557	\N	\N
10	3/10/	Inter Company Transit	Virtual Locations/Inter Company Transit	t	transit	3	\N	\N	0	0	0	\N	f	f	\N	\N	\N	1	2026-12-31 07:24:16.142557	1	2026-12-31 07:24:16.142557	\N	\N
11	1/11/	WH	Physical Locations/WH	t	view	1	\N	\N	0	0	0	1	f	f	\N	\N	\N	1	2026-12-31 07:24:16.142557	1	2026-12-31 07:24:16.142557	\N	\N
12	1/11/12/	Output	Physical Locations/WH/Output	f	internal	11	\N	\N	0	0	0	1	f	f	\N	\N	WH-OUTPUT	1	2026-12-31 07:24:16.142557	1	2026-12-31 07:24:16.142557	\N	\N
13	1/11/13/	Stock	Physical Locations/WH/Stock	t	internal	11	\N	\N	0	0	0	1	f	f	\N	\N	WH-STOCK	1	2026-12-31 07:24:16.142557	1	2026-12-31 07:24:16.142557	\N	\N
14	1/11/14/	Packing Zone	Physical Locations/WH/Packing Zone	f	internal	11	\N	\N	0	0	0	1	f	f	\N	\N	WH-PACKING	1	2026-12-31 07:24:16.142557	1	2026-12-31 07:24:16.142557	\N	\N
15	1/11/15/	Quality Control	Physical Locations/WH/Quality Control	f	internal	11	\N	\N	0	0	0	1	f	f	\N	\N	WH-QUALITY	1	2026-12-31 07:24:16.142557	1	2026-12-31 07:24:16.142557	\N	\N
16	1/11/16/	Input	Physical Locations/WH/Input	f	internal	11	\N	\N	0	0	0	1	f	f	\N	\N	WH-INPUT	1	2026-12-31 07:24:16.142557	1	2026-12-31 07:24:16.142557	\N	\N
17	1/17/	My Company: Transit Location	Physical Locations/My Company: Transit Location	t	transit	1	\N	\N	0	0	0	1	f	f	\N	\N	\N	1	2026-12-31 07:24:16.142557	1	2026-12-31 07:24:16.142557	\N	\N
18	1/11/13/18/	Backroom	Physical Locations/WH/Stock/Backroom	t	internal	13	\N	\N	0	0	0	1	f	f	\N	\N	\N	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563	\N	\N
\.


--
-- Data for Name: stock_quant; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.stock_quant (id, product_id, company_id, location_id, lot_id, package_id, owner_id, quantity, reserved_quantity, in_date, create_uid, create_date, write_uid, write_date) FROM stdin;
1	4	1	13	\N	\N	\N	10	0	2026-12-31 07:24:34	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
2	4	1	18	\N	\N	\N	2.5	0	2026-12-31 07:24:34	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
3	4	\N	9	\N	\N	\N	40	0	2026-12-31 07:24:34	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
4	11	1	13	\N	\N	\N	-3	0	2026-12-31 07:24:34	1	2026-12-31 07:24:33.837563	1	2026-12-31 07:24:33.837563
\.


--
-- Data for Name: uom_uom; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.uom_uom (id, name, category_id, factor, rounding, active, uom_type, measure_type, create_uid, create_date, write_uid, write_date) FROM stdin;
1	Unit(s)	1	1.0	0.001	t	reference	unit	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
2	Dozen(s)	1	0.08333333333333333	0.01	t	bigger	unit	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
3	kg	2	1.0	0.001	t	reference	weight	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
4	g	2	1000.0	0.01	t	smaller	weight	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
5	Day(s)	3	1.0	0.01	t	reference	time	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
6	Hour(s)	3	8.0	0.01	t	smaller	time	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
7	t	2	0.001	0.01	t	bigger	weight	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
8	m	4	1.0	0.01	t	reference	length	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
9	km	4	0.001	0.01	t	bigger	length	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
10	cm	4	100.0	0.01	t	smaller	length	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
11	Liter(s)	5	1.0	0.01	t	reference	volume	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
12	lb(s)	2	2.20462	0.01	t	smaller	weight	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
13	oz(s)	2	35.274	0.01	t	smaller	weight	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
14	inch(es)	4	39.3701	0.01	t	smaller	length	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
15	foot(ft)	4	3.28084	0.01	t	smaller	length	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
16	mile(s)	4	0.0006213727366498068	0.01	t	bigger	length	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
17	fl oz	5	33.814	0.01	t	smaller	volume	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
18	qt	5	1.05669	0.01	t	smaller	volume	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
19	gal(s)	5	0.26417217685798894	0.01	t	bigger	volume	1	2026-12-31 07:24:05.247428	1	2026-12-31 07:24:05.247428
\.


--
-- Name: account_tax_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.account_tax_id_seq', 10, true);


--
-- Name: ir_attachment_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.ir_attachment_id_seq', 329, true);


--
-- Name: ir_module_module_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.ir_module_module_id_seq', 374, true);


--
-- Name: ir_translation_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.ir_translation_id_seq', 40957, true);


--
-- Name: pos_category_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pos_category_id_seq', 2, true);


--
-- Name: pos_config_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pos_config_id_seq', 1, true);


--
-- Name: pos_order_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pos_order_id_seq', 19, true);


--
-- Name: pos_order_line_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pos_order_line_id_seq', 25, true);


--
-- Name: product_category_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_category_id_seq', 5, true);


--
-- Name: product_label_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_label_id_seq', 4, true);


--
-- Name: product_pricelist_item_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_pricelist_item_id_seq', 2, true);


--
-- Name: product_product_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_product_id_seq', 14, true);


--
-- Name: product_template_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_template_id_seq', 14, true);


--
-- Name: res_company_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.res_company_id_seq', 1, true);


--
-- Name: res_currency_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.res_currency_id_seq', 171, true);


--
-- Name: res_partner_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.res_partner_id_seq', 12, true);


--
-- Name: res_users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.res_users_id_seq', 10, true);


--
-- Name: shift_registration_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.shift_registration_id_seq', 10, true);


--
-- Name: shift_shift_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.shift_shift_id_seq', 10, true);


--
-- Name: stock_location_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.stock_location_id_seq', 18, true);


--
-- Name: stock_quant_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.stock_quant_id_seq', 4, true);


--
-- Name: uom_uom_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.uom_uom_id_seq', 19, true);


--
-- Name: account_tax_filiation_rel account_tax_filiation_rel_parent_tax_child_tax_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.account_tax_filiation_rel
    ADD CONSTRAINT account_tax_filiation_rel_parent_tax_child_tax_key UNIQUE (parent_tax, child_tax);


--
-- Name: account_tax account_tax_name_company_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.account_tax
    ADD CONSTRAINT account_tax_name_company_uniq UNIQUE (name, company_id, type_tax_use);


--
-- Name: CONSTRAINT account_tax_name_company_uniq ON account_tax; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON CONSTRAINT account_tax_name_company_uniq ON public.account_tax IS 'unique(name, company_id, type_tax_use)';


--
-- Name: account_tax account_tax_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.account_tax
    ADD CONSTRAINT account_tax_pkey PRIMARY KEY (id);


--
-- Name: fixture_expected_price fixture_expected_price_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fixture_expected_price
    ADD CONSTRAINT fixture_expected_price_pkey PRIMARY KEY (product_id);


--
-- Name: ir_attachment ir_attachment_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ir_attachment
    ADD CONSTRAINT ir_attachment_pkey PRIMARY KEY (id);


--
-- Name: ir_module_module ir_module_module_name_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ir_module_module
    ADD CONSTRAINT ir_module_module_name_uniq UNIQUE (name);


--
-- Name: CONSTRAINT ir_module_module_name_uniq ON ir_module_module; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON CONSTRAINT ir_module_module_name_uniq ON public.ir_module_module IS 'UNIQUE (name)';


--
-- Name: ir_module_module ir_module_module_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ir_module_module
    ADD CONSTRAINT ir_module_module_pkey PRIMARY KEY (id);


--
-- Name: ir_translation ir_translation_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ir_translation
    ADD CONSTRAINT ir_translation_pkey PRIMARY KEY (id);


--
-- Name: ir_module_module name_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ir_module_module
    ADD CONSTRAINT name_uniq UNIQUE (name);


--
-- Name: pos_category pos_category_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pos_category
    ADD CONSTRAINT pos_category_pkey PRIMARY KEY (id);


--
-- Name: pos_config pos_config_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pos_config
    ADD CONSTRAINT pos_config_pkey PRIMARY KEY (id);


--
-- Name: pos_order_line pos_order_line_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pos_order_line
    ADD CONSTRAINT pos_order_line_pkey PRIMARY KEY (id);


--
-- Name: pos_order pos_order_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pos_order
    ADD CONSTRAINT pos_order_pkey PRIMARY KEY (id);


--
-- Name: product_category product_category_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_category
    ADD CONSTRAINT product_category_pkey PRIMARY KEY (id);


--
-- Name: product_label product_label_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_label
    ADD CONSTRAINT product_label_pkey PRIMARY KEY (id);


--
-- Name: product_label_product_rel product_label_product_rel_product_template_id_product_label_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_label_product_rel
    ADD CONSTRAINT product_label_product_rel_product_template_id_product_label_key UNIQUE (product_template_id, product_label_id);


--
-- Name: product_pricelist_item product_pricelist_item_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_pricelist_item
    ADD CONSTRAINT product_pricelist_item_pkey PRIMARY KEY (id);


--
-- Name: product_product product_product_barcode_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_product
    ADD CONSTRAINT product_product_barcode_uniq UNIQUE (barcode);


--
-- Name: CONSTRAINT product_product_barcode_uniq ON product_product; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON CONSTRAINT product_product_barcode_uniq ON public.product_product IS 'unique(barcode)';


--
-- Name: product_product product_product_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_product
    ADD CONSTRAINT product_product_pkey PRIMARY KEY (id);


--
-- Name: product_taxes_rel product_taxes_rel_prod_id_tax_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_taxes_rel
    ADD CONSTRAINT product_taxes_rel_prod_id_tax_id_key UNIQUE (prod_id, tax_id);


--
-- Name: product_template product_template_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_template
    ADD CONSTRAINT product_template_pkey PRIMARY KEY (id);


--
-- Name: res_company res_company_name_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.res_company
    ADD CONSTRAINT res_company_name_uniq UNIQUE (name);


--
-- Name: CONSTRAINT res_company_name_uniq ON res_company; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON CONSTRAINT res_company_name_uniq ON public.res_company IS 'unique (name)';


--
-- Name: res_company res_company_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.res_company
    ADD CONSTRAINT res_company_pkey PRIMARY KEY (id);


--
-- Name: res_currency res_currency_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.res_currency
    ADD CONSTRAINT res_currency_pkey PRIMARY KEY (id);


--
-- Name: res_currency res_currency_unique_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.res_currency
    ADD CONSTRAINT res_currency_unique_name UNIQUE (name);


--
-- Name: CONSTRAINT res_currency_unique_name ON res_currency; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON CONSTRAINT res_currency_unique_name ON public.res_currency IS 'unique (name)';


--
-- Name: res_partner res_partner_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.res_partner
    ADD CONSTRAINT res_partner_pkey PRIMARY KEY (id);


--
-- Name: res_users res_users_login_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.res_users
    ADD CONSTRAINT res_users_login_key UNIQUE (login);


--
-- Name: res_users res_users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.res_users
    ADD CONSTRAINT res_users_pkey PRIMARY KEY (id);


--
-- Name: shift_registration shift_registration_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shift_registration
    ADD CONSTRAINT shift_registration_pkey PRIMARY KEY (id);


--
-- Name: shift_shift shift_shift_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shift_shift
    ADD CONSTRAINT shift_shift_pkey PRIMARY KEY (id);


--
-- Name: stock_location stock_location_barcode_company_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_location
    ADD CONSTRAINT stock_location_barcode_company_uniq UNIQUE (barcode, company_id);


--
-- Name: CONSTRAINT stock_location_barcode_company_uniq ON stock_location; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON CONSTRAINT stock_location_barcode_company_uniq ON public.stock_location IS 'unique (barcode,company_id)';


--
-- Name: stock_location stock_location_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_location
    ADD CONSTRAINT stock_location_pkey PRIMARY KEY (id);


--
-- Name: stock_quant stock_quant_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_quant
    ADD CONSTRAINT stock_quant_pkey PRIMARY KEY (id);


--
-- Name: uom_uom uom_uom_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uom_uom
    ADD CONSTRAINT uom_uom_pkey PRIMARY KEY (id);


--
-- Name: account_tax_filiation_rel_child_tax_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX account_tax_filiation_rel_child_tax_idx ON public.account_tax_filiation_rel USING btree (child_tax);


--
-- Name: account_tax_filiation_rel_parent_tax_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX account_tax_filiation_rel_parent_tax_idx ON public.account_tax_filiation_rel USING btree (parent_tax);


--
-- Name: ir_attachment_checksum_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ir_attachment_checksum_index ON public.ir_attachment USING btree (checksum);


--
-- Name: ir_attachment_res_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ir_attachment_res_idx ON public.ir_attachment USING btree (res_model, res_id);


--
-- Name: ir_attachment_res_model_name_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ir_attachment_res_model_name_index ON public.ir_attachment USING btree (res_model_name);


--
-- Name: ir_attachment_url_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ir_attachment_url_index ON public.ir_attachment USING btree (url);


--
-- Name: ir_module_module_category_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ir_module_module_category_id_index ON public.ir_module_module USING btree (category_id);


--
-- Name: ir_module_module_name_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ir_module_module_name_index ON public.ir_module_module USING btree (name);


--
-- Name: ir_module_module_state_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ir_module_module_state_index ON public.ir_module_module USING btree (state);


--
-- Name: ir_translation_code_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ir_translation_code_unique ON public.ir_translation USING btree (type, lang, md5(src)) WHERE ((type)::text = 'code'::text);


--
-- Name: ir_translation_comments_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ir_translation_comments_index ON public.ir_translation USING btree (comments);


--
-- Name: ir_translation_model_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ir_translation_model_unique ON public.ir_translation USING btree (type, lang, name, res_id) WHERE ((type)::text = 'model'::text);


--
-- Name: ir_translation_module_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ir_translation_module_index ON public.ir_translation USING btree (module);


--
-- Name: ir_translation_res_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ir_translation_res_id_index ON public.ir_translation USING btree (res_id);


--
-- Name: ir_translation_selection_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ir_translation_selection_unique ON public.ir_translation USING btree (type, lang, name, md5(src)) WHERE ((type)::text = ANY ((ARRAY['selection'::character varying, 'constraint'::character varying, 'sql_constraint'::character varying])::text[]));


--
-- Name: ir_translation_src_md5; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ir_translation_src_md5 ON public.ir_translation USING btree (md5(src));


--
-- Name: ir_translation_type_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ir_translation_type_index ON public.ir_translation USING btree (type);


--
-- Name: ir_translation_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ir_translation_unique ON public.ir_translation USING btree (type, name, lang, res_id, md5(src));


--
-- Name: pos_category_parent_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pos_category_parent_id_index ON public.pos_category USING btree (parent_id);


--
-- Name: pos_config_name_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pos_config_name_index ON public.pos_config USING btree (name);


--
-- Name: pos_order_date_order_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pos_order_date_order_index ON public.pos_order USING btree (date_order);


--
-- Name: pos_order_partner_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pos_order_partner_id_index ON public.pos_order USING btree (partner_id);


--
-- Name: pos_order_session_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pos_order_session_id_index ON public.pos_order USING btree (session_id);


--
-- Name: product_category_name_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_category_name_index ON public.product_category USING btree (name);


--
-- Name: product_category_parent_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_category_parent_id_index ON public.product_category USING btree (parent_id);


--
-- Name: product_category_parent_path_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_category_parent_path_index ON public.product_category USING btree (parent_path);


--
-- Name: product_label_product_rel_product_label_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_label_product_rel_product_label_id_idx ON public.product_label_product_rel USING btree (product_label_id);


--
-- Name: product_label_product_rel_product_template_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_label_product_rel_product_template_id_idx ON public.product_label_product_rel USING btree (product_template_id);


--
-- Name: product_pricelist_item_compute_price_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_pricelist_item_compute_price_index ON public.product_pricelist_item USING btree (compute_price);


--
-- Name: product_pricelist_item_pricelist_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_pricelist_item_pricelist_id_index ON public.product_pricelist_item USING btree (pricelist_id);


--
-- Name: product_product_default_code_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_product_default_code_index ON public.product_product USING btree (default_code);


--
-- Name: product_product_message_main_attachment_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_product_message_main_attachment_id_index ON public.product_product USING btree (message_main_attachment_id);


--
-- Name: product_product_product_tmpl_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_product_product_tmpl_id_index ON public.product_product USING btree (product_tmpl_id);


--
-- Name: product_taxes_rel_prod_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_taxes_rel_prod_id_idx ON public.product_taxes_rel USING btree (prod_id);


--
-- Name: product_taxes_rel_tax_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_taxes_rel_tax_id_idx ON public.product_taxes_rel USING btree (tax_id);


--
-- Name: product_template_company_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_template_company_id_index ON public.product_template USING btree (company_id);


--
-- Name: product_template_message_main_attachment_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_template_message_main_attachment_id_index ON public.product_template USING btree (message_main_attachment_id);


--
-- Name: product_template_name_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_template_name_index ON public.product_template USING btree (name);


--
-- Name: res_company_parent_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX res_company_parent_id_index ON public.res_company USING btree (parent_id);


--
-- Name: res_partner_commercial_partner_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX res_partner_commercial_partner_id_index ON public.res_partner USING btree (commercial_partner_id);


--
-- Name: res_partner_company_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX res_partner_company_id_index ON public.res_partner USING btree (company_id);


--
-- Name: res_partner_date_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX res_partner_date_index ON public.res_partner USING btree (date);


--
-- Name: res_partner_display_name_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX res_partner_display_name_index ON public.res_partner USING btree (display_name);


--
-- Name: res_partner_message_main_attachment_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX res_partner_message_main_attachment_id_index ON public.res_partner USING btree (message_main_attachment_id);


--
-- Name: res_partner_name_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX res_partner_name_index ON public.res_partner USING btree (name);


--
-- Name: res_partner_parent_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX res_partner_parent_id_index ON public.res_partner USING btree (parent_id);


--
-- Name: res_partner_ref_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX res_partner_ref_index ON public.res_partner USING btree (ref);


--
-- Name: res_partner_vat_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX res_partner_vat_index ON public.res_partner USING btree (vat);


--
-- Name: stock_location_company_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX stock_location_company_id_index ON public.stock_location USING btree (company_id);


--
-- Name: stock_location_location_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX stock_location_location_id_index ON public.stock_location USING btree (location_id);


--
-- Name: stock_location_parent_path_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX stock_location_parent_path_index ON public.stock_location USING btree (parent_path);


--
-- Name: stock_location_usage_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX stock_location_usage_index ON public.stock_location USING btree (usage);


--
-- Name: stock_quant_location_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX stock_quant_location_id_index ON public.stock_quant USING btree (location_id);


--
-- Name: stock_quant_lot_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX stock_quant_lot_id_index ON public.stock_quant USING btree (lot_id);


--
-- Name: stock_quant_product_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX stock_quant_product_id_index ON public.stock_quant USING btree (product_id);


--
-- PostgreSQL database dump complete
--

