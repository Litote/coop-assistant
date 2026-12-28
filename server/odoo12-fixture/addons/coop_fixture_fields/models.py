from odoo import fields, models


class ResPartner(models.Model):
    _inherit = "res.partner"

    # Computed and stored by coop_membership in production; plain fields here.
    is_member = fields.Boolean()
    is_associated_people = fields.Boolean()
    barcode_base = fields.Integer()
    cooperative_state = fields.Char()
    shift_type = fields.Char()
    final_standard_point = fields.Float()
    final_ftop_point = fields.Float()
    date_alert_stop = fields.Date()
    date_delay_stop = fields.Date()


class ShiftShift(models.Model):
    """coop_shift's shift: the columns the server reads."""

    _name = "shift.shift"
    _description = "Shift"

    name = fields.Char()
    date_begin = fields.Datetime()
    date_end = fields.Datetime()
    state = fields.Char()
    active = fields.Boolean(default=True)


class ShiftRegistration(models.Model):
    """coop_shift's registration of a member to a shift: the columns the server reads."""

    _name = "shift.registration"
    _description = "Shift registration"

    partner_id = fields.Many2one("res.partner")
    shift_id = fields.Many2one("shift.shift")
    state = fields.Char()
    exchange_state = fields.Char()
    is_technical = fields.Boolean()


class ProductLabel(models.Model):
    """As in coop_default_pricetag."""

    _name = "product.label"
    _description = "Product label"

    name = fields.Char(required=True)
    code = fields.Char(required=True)
    active = fields.Boolean(default=True)


class ProductTemplate(models.Model):
    _inherit = "product.template"

    label_ids = fields.Many2many("product.label", "product_label_product_rel", "product_template_id", "product_label_id")
    # Added by product_logistics_uom, which also makes ``volume`` a decimal.
    volume = fields.Float(digits=(16, 3), compute=False, inverse=False, store=True)
    weight = fields.Float(digits=(16, 3), compute=False, inverse=False, store=True)
    volume_uom_id = fields.Many2one("uom.uom")
    weight_uom_id = fields.Many2one("uom.uom", compute=False, store=True)
