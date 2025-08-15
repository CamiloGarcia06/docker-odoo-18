from odoo import http
from odoo.http import request


class ProductController(http.Controller):

    @http.route("/api/products", type="json", auth="public", methods=["POST"], csrf=False)
    def create_product(self, **payload):
        vals = {
            "name": payload.get("name"),
            "price": payload.get("price"),
            "description": payload.get("description"),
        }
        product = request.env["technical.test.product"].sudo().create(vals)
        return {
            "id": product.id,
            "name": product.name,
            "price": product.price,
            "description": product.description,
        }

    @http.route("/api/products/<int:product_id>", type="json", auth="public", methods=["GET"], csrf=False)
    def get_product(self, product_id):
        product = request.env["technical.test.product"].sudo().browse(product_id).exists()
        if not product:
            return {"error": "not_found"}
        return {
            "id": product.id,
            "name": product.name,
            "price": product.price,
            "description": product.description,
        }

    @http.route("/api/products", type="json", auth="public", methods=["GET"], csrf=False)
    def list_products(self):
        products = request.env["technical.test.product"].sudo().search([])
        return [
            {
                "id": p.id,
                "name": p.name,
                "price": p.price,
                "description": p.description,
            }
            for p in products
        ]
