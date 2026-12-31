from odoo import models

from ..api import API_KEY_SCOPE


class ResUsers(models.Model):
    _inherit = "res.users"

    def _set_password(self):
        """Changing the password revokes the app's tokens, for a member whose device or password was stolen.

        Odoo calls this for real changes only, not when it hashes the same password again at login.
        """
        super()._set_password()
        # Explicit sudo: whoever may change the password may not see the user's keys. Only
        # the app's keys of these very users are deleted.
        self.env["res.users.apikeys"].sudo().search(
            [("user_id", "in", self.ids), ("scope", "=", API_KEY_SCOPE)]
        ).unlink()

    def _coop_app_purchase_partners(self):
        """Partners whose point-of-sale purchases belong to this user.

        Extension point: a cooperative whose household members shop under several
        partner records overrides this in a glue module.
        """
        self.ensure_one()
        return self.partner_id

    def _coop_app_member_number(self):
        """Member number shown in the app. Extension point, like the above."""
        self.ensure_one()
        return self.partner_id.ref or None
