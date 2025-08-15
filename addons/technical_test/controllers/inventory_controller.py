from odoo import http
from odoo.http import request


class InventoryController(http.Controller):

    @http.route("/api/inventory/<int:product_id>", type="json", auth="public", methods=["GET"], csrf=False)
    def get_inventory(self, product_id):
        Product = request.env["technical.test.product"].sudo()
        Inventory = request.env["technical.test.inventory"].sudo()

        product = Product.browse(product_id).exists()
        if not product:
            return {"error": "product_not_found"}

        inv = Inventory.search([("product_id", "=", product.id)], limit=1)
        quantity = inv.quantity if inv else 0

        return {
            "product": {
                "id": product.id,
                "name": product.name,
                "price": product.price,
                "description": product.description,
            },
            "quantity": quantity,
        }

    @http.route("/api/inventory/<int:product_id>", type="json", auth="public", methods=["PUT"], csrf=False)
    def set_inventory(self, product_id, **payload):
        Product = request.env["technical.test.product"].sudo()
        Inventory = request.env["technical.test.inventory"].sudo()

        product = Product.browse(product_id).exists()
        if not product:
            return {"error": "product_not_found"}

        quantity = int(payload.get("quantity", 0))
        if quantity < 0:
            return {"error": "invalid_quantity"}

        inv = Inventory.search([("product_id", "=", product.id)], limit=1)
        if inv:
            inv.set_quantity(quantity)
        else:
            inv = Inventory.create({"product_id": product.id, "quantity": quantity})

        # Optional event emission (placeholder via logs)
        request.env.cr.commit()
        request.env["ir.logging"].sudo().create({
            "name": "inventory_change",
            "type": "server",
            "dbname": request.env.cr.dbname,
            "level": "INFO",
            "message": f"Inventory updated for product {product.id} to {quantity}",
            "path": __name__,
            "func": "set_inventory",
            "line": 0,
        })

        return {"ok": True, "product_id": product.id, "quantity": inv.quantity}

    @http.route("/api/purchases", type="json", auth="public", methods=["POST"], csrf=False)
    def register_purchase(self, **payload):
        Product = request.env["technical.test.product"].sudo()
        Inventory = request.env["technical.test.inventory"].sudo()
        History = request.env["technical.test.purchase.history"].sudo()

        product_id = int(payload.get("product_id"))
        qty = int(payload.get("quantity", 0))
        if qty <= 0:
            return {"error": "invalid_quantity"}

        product = Product.browse(product_id).exists()
        if not product:
            return {"error": "product_not_found"}

        inv = Inventory.search([("product_id", "=", product.id)], limit=1)
        if not inv or inv.quantity < qty:
            return {"error": "insufficient_stock"}

        inv.quantity -= qty
        History.create({
            "product_id": product.id,
            "quantity": qty,
            "note": payload.get("note"),
        })

        return {"ok": True, "product_id": product.id, "quantity": inv.quantity}
