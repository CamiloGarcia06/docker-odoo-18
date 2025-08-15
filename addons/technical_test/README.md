# Technical Test – Productos e Inventario (Odoo 18)

Este módulo implementa Productos, Inventario y un flujo de Compras. Expone endpoints JSON y permite operar desde la interfaz de Odoo (sin wizard de compra).

## Estructura y modelos
- `technical.test.product`: Producto (nombre, precio, descripción)
- `technical.test.inventory`: Inventario por producto (cantidad)
- `technical.test.purchase.history`: Historial de compras
  

## Menús y vistas en Odoo
- App “Technical Test” (icono en `static/description/icon.png`)
  - `Products`: lista y formulario para gestión de productos
  - `Inventory`: lista y formulario para gestión de stock por producto
  - `Purchases`: lista y formulario del historial de compras; al crear aquí se descuenta stock

### Flujo de compra (UI)
1) Crear un `Product` con `name`, `price` y opcionalmente `description`.
2) Crear un registro en `Inventory` para ese producto y asignar `quantity`.
3) Crear una `Purchase` en `Purchases` con `product` y `quantity` (y `note` opcional):
   - Si hay stock suficiente, descuenta del inventario y registra la compra.
   - Si no hay suficiente, se bloquea con una alerta.

Reglas:
- Cantidad debe ser positiva.
- La compra descuenta stock de `technical.test.inventory` y registra `technical.test.purchase.history`.
- Si no hay inventario suficiente, se bloquea la operación con error.

## Controladores (API JSON)
Rutas tipo JSON (Content-Type: application/json). Autenticación `auth="public"` para demo.

- Productos (`addons/technical_test/controllers/product_controller.py`)
  - POST `/api/products` → crear producto
    ```http
    POST /api/products
    {"name":"Lapiz HB","price":1.99,"description":"Grado HB"}
    ```
  - GET `/api/products/<id>` → obtener producto
  - GET `/api/products` → listar productos

- Inventario (`addons/technical_test/controllers/inventory_controller.py`)
  - GET `/api/inventory/<product_id>` → leer inventario (incluye info del producto)
  - PUT `/api/inventory/<product_id>` → establecer cantidad
    ```http
    PUT /api/inventory/1
    {"quantity": 25}
    ```
  - POST `/api/purchases` → registrar compra (descuenta stock y guarda historial)
    ```http
    POST /api/purchases
    {"product_id":1, "quantity":3, "note":"Pedido interno"}
    ```

Respuestas de error típicas: `{ "error": "product_not_found" }`, `{ "error": "invalid_quantity" }`, `{ "error": "insufficient_stock" }`.

## Detalles técnicos
- Odoo 18 usa vistas `<list>` en lugar de `<tree>` y `view_mode` como `list,form`.
- Nombres de modelo con puntos (p. ej. `technical.test.product`).
- Descuento de stock garantizado en backend:
  - En el endpoint `/api/purchases`.
  - En `technical.test.purchase.history.create(...)`, que valida y descuenta stock antes de crear el historial.
 

## Instalación
1) Montar `./addons` en `/mnt/extra-addons` (ya configurado en `docker-compose.yml`).
2) Iniciar servicios (Odoo y Postgres).
3) En Odoo: activar modo desarrollador → Apps → Actualizar lista de apps → instalar/actualizar “Technical Test – Products & Inventory”.

## Traducciones
- Español (Colombia) en `i18n/es_CO.po`. Activar idioma en Ajustes → Idiomas.

## Pruebas
- Ejemplos en `tests/`. Ejecutar con Odoo en modo test según tu entorno.

