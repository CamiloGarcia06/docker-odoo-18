from odoo import models, fields


class TechnicalTestProduct(models.Model):
    _name = "technical.test.product"
    _description = "Product"

    name = fields.Char(required=True)
    price = fields.Float(required=True)
    description = fields.Text()

    _sql_constraints = [
        ("name_unique", "unique(name)", "Product name must be unique."),
        ("price_non_negative", "CHECK(price >= 0)", "Price must be non-negative."),
    ]

    # Purchase flow is handled via Purchase History create or API; no wizard actions.
