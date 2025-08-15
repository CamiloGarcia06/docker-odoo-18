{
    "name": "Technical Test - Products & Inventory",
    "summary": "Microservicios de Productos e Inventario (demo en un módulo Odoo)",
    "version": "1.0.0",
    "author": "Candidate",
    "license": "LGPL-3",
    "category": "Tools",
    "depends": ["base"],
    "data": [
        "security/ir.model.access.csv",
        "views/product_views.xml",
        "views/inventory_views.xml",
        "views/purchase_views.xml",
        "views/menu.xml",
    ],
    "installable": True,
    "application": True,
}
