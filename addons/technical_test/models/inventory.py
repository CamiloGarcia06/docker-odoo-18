from odoo import models, fields, api, _
from odoo.exceptions import ValidationError


class TechnicalTestInventory(models.Model):
    _name = "technical.test.inventory"
    _description = "Inventory"
    _rec_name = "product_id"

    product_id = fields.Many2one("technical.test.product", required=True, ondelete="cascade")
    quantity = fields.Integer(default=0)

    _sql_constraints = [
        ("product_unique", "unique(product_id)", "Product must be unique in inventory."),
        ("quantity_non_negative", "CHECK(quantity >= 0)", "Quantity must be non-negative."),
    ]

    def set_quantity(self, new_quantity: int):
        self.ensure_one()
        if new_quantity < 0:
            raise ValidationError(_("Quantity cannot be negative"))
        self.quantity = new_quantity
        return self.quantity

    # Purchase flow is handled via Purchase History create or API; no wizard actions.


class TechnicalTestPurchaseHistory(models.Model):
    _name = "technical.test.purchase.history"
    _description = "Purchase History"

    product_id = fields.Many2one("technical.test.product", required=True, ondelete="cascade")
    quantity = fields.Integer(required=True)
    note = fields.Char()
    timestamp = fields.Datetime(default=fields.Datetime.now)

    @api.constrains("quantity")
    def _check_quantity_positive(self):
        for record in self:
            if record.quantity is None or record.quantity <= 0:
                raise ValidationError(_("Purchase quantity must be positive."))

    @api.model_create_multi
    def create(self, vals_list):
        Inventory = self.env["technical.test.inventory"].sudo()

        # Validate and deduct inventory for each creation payload
        for vals in vals_list:
            product_id = vals.get("product_id")
            qty = int(vals.get("quantity") or 0)

            if not product_id:
                raise ValidationError(_("Product is required for a purchase."))
            if qty <= 0:
                raise ValidationError(_("Purchase quantity must be positive."))

            inv = Inventory.search([("product_id", "=", product_id)], limit=1)
            available = inv.quantity if inv else 0
            if available < qty:
                raise ValidationError(_("Insufficient stock. Available: %s, Requested: %s") % (available, qty))

            # Deduct stock
            if inv:
                inv.quantity -= qty

        records = super().create(vals_list)
        return records
