from odoo.tests.common import TransactionCase


class TestProducts(TransactionCase):
    def test_create_product(self):
        product = self.env["technical_test.product"].create({
            "name": "Test Product",
            "price": 10.5,
            "description": "desc",
        })
        self.assertTrue(product.id)
        self.assertEqual(product.price, 10.5)
