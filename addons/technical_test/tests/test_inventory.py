from odoo.tests.common import TransactionCase


class TestInventory(TransactionCase):
    def test_inventory_set_and_get(self):
        Product = self.env["technical_test.product"]
        Inventory = self.env["technical_test.inventory"]

        product = Product.create({"name": "P1", "price": 5})
        inv = Inventory.create({"product_id": product.id, "quantity": 3})
        self.assertEqual(inv.quantity, 3)
        inv.set_quantity(7)
        self.assertEqual(inv.quantity, 7)
