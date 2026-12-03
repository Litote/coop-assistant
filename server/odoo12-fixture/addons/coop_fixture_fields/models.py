from odoo import fields, models


class ResPartner(models.Model):
    _inherit = "res.partner"

    # Computed and stored by coop_membership in production; plain fields here.
    is_member = fields.Boolean()
    is_associated_people = fields.Boolean()
    barcode_base = fields.Integer()
