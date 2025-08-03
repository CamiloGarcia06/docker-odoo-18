# Odoo 18 con Docker

Este proyecto contiene la configuración necesaria para ejecutar Odoo 18 usando Docker y Docker Compose.

## Estructura del proyecto

```
docker-odoo-18/
├── docker-compose.yml    # Configuración de servicios Docker
├── Dockerfile           # Imagen personalizada de Odoo
├── README.md           # Este archivo
├── config/
│   └── odoo.conf       # Archivo de configuración de Odoo
├── addons/             # Carpeta para módulos personalizados
└── logs/               # Carpeta para logs de Odoo
```

## Servicios incluidos

- **Odoo 18**: Servidor principal de Odoo
- **PostgreSQL 15**: Base de datos
- **pgAdmin 4**: Interfaz web para administrar PostgreSQL (opcional)

## Puertos

- **8069**: Odoo (http://localhost:8069)
- **8080**: pgAdmin (http://localhost:8080)
- **5432**: PostgreSQL (acceso directo a la base de datos)

## Credenciales por defecto

### Odoo
- Usuario administrador: Se configura en el primer acceso
- Master Password: `admin_master_password_change_this` (cambiar en `config/odoo.conf`)

### PostgreSQL
- Usuario: `odoo`
- Contraseña: `odoo_password`
- Base de datos: `postgres`

### pgAdmin
- Email: `admin@admin.com`
- Contraseña: `admin`

## Uso

### Opción 1: Usando Makefile (Recomendado para principiantes)

El proyecto incluye un **Makefile** que simplifica enormemente el uso de Docker. Solo necesitas ejecutar comandos make:

```bash
# Ver todos los comandos disponibles
make help

# Iniciar todos los servicios
make start

# Ver logs en tiempo real
make logs

# Detener los servicios
make stop

# Abrir terminal en Odoo
make bash

# Crear un módulo nuevo
make scaffold

# Hacer backup de la base de datos
make backup
```

### Opción 2: Usando Docker Compose directamente

```bash
# Construir e iniciar todos los servicios
docker-compose up -d

# Ver los logs
docker-compose logs -f

# Ver logs solo de Odoo
docker-compose logs -f web
```

### 2. Acceder a Odoo

1. Abrir el navegador en http://localhost:8069
2. Crear una nueva base de datos o usar una existente
3. Configurar el usuario administrador

### 3. Detener los servicios

```bash
# Detener los servicios
docker-compose stop

# Detener y eliminar contenedores
docker-compose down

# Detener y eliminar contenedores + volúmenes (¡CUIDADO: se pierden los datos!)
docker-compose down -v
```

## Personalización

### Módulos personalizados

Colocar los módulos personalizados en la carpeta `addons/`. Se cargarán automáticamente en Odoo.

### Configuración de Odoo

Editar el archivo `config/odoo.conf` para personalizar la configuración de Odoo.

### Imagen personalizada

El `Dockerfile` permite instalar dependencias adicionales o realizar customizaciones. Para usar la imagen oficial directamente:

1. Comentar la línea `build: .` en `docker-compose.yml`
2. Descomentar la línea `image: odoo:18.0`

## Comandos del Makefile

### Comandos básicos
```bash
make help              # Mostrar ayuda con todos los comandos
make start             # Iniciar todos los servicios
make stop              # Detener todos los servicios
make restart           # Reiniciar todos los servicios
make status            # Ver estado de los contenedores
```

### Logs y monitoreo
```bash
make logs              # Ver logs de todos los servicios
make logs-odoo         # Ver solo logs de Odoo
make logs-db           # Ver solo logs de PostgreSQL
make stats             # Ver uso de recursos de contenedores
make health            # Verificar estado de salud de servicios
```

### Desarrollo
```bash
make bash              # Abrir terminal en contenedor Odoo
make bash-root         # Abrir terminal como root
make shell             # Abrir shell de Python con entorno Odoo
make psql              # Conectar a PostgreSQL
make scaffold          # Crear un nuevo módulo
```

### Gestión de módulos
```bash
make install-modules   # Instalar módulos específicos
make update-modules    # Actualizar módulos específicos
make update-all        # Actualizar todos los módulos
```

### Base de datos
```bash
make backup            # Crear backup de la base de datos
make restore           # Restaurar desde backup
make reset-admin       # Resetear contraseña del admin
```

### Limpieza
```bash
make rm                # Remover contenedores rápidamente (mantiene datos)
make clean             # Limpiar contenedores e imágenes no usadas
make clean-containers  # Remover contenedores con confirmación (mantiene datos)
make clean-all         # Remover TODO (¡DESTRUYE DATOS!)
```

## Comandos útiles con Docker Compose

```bash
# Reiniciar solo Odoo
docker-compose restart web

# Ejecutar comandos en el contenedor de Odoo
docker-compose exec web bash

# Hacer backup de la base de datos
docker-compose exec db pg_dump -U odoo postgres > backup.sql

# Restaurar backup
cat backup.sql | docker-compose exec -T db psql -U odoo postgres

# Ver el estado de los contenedores
docker-compose ps

# Limpiar recursos de Docker
docker system prune -a
```

## Troubleshooting

### Error de permisos
Si hay errores de permisos, verificar que las carpetas tengan los permisos correctos:

```bash
sudo chown -R 101:101 logs/
sudo chown -R 999:999 config/
```

### Odoo no se conecta a la base de datos
1. Verificar que el servicio de PostgreSQL esté corriendo: `docker-compose ps`
2. Revisar los logs: `docker-compose logs db`

### Puerto ya en uso
Si el puerto 8069 está en uso, cambiar el puerto en `docker-compose.yml`:

```yaml
ports:
  - "8070:8069"  # Usar puerto 8070 en lugar de 8069
```

## Actualización de versiones

Para actualizar a una nueva versión de Odoo:

1. Cambiar la versión en `Dockerfile` y `docker-compose.yml`
2. Reconstruir las imágenes: `docker-compose build --no-cache`
3. Reiniciar los servicios: `docker-compose up -d`

## Seguridad

**¡IMPORTANTE!** Cambiar las credenciales por defecto antes de usar en producción:

- Cambiar la master password en `config/odoo.conf`
- Cambiar las credenciales de PostgreSQL en `docker-compose.yml`
- Cambiar las credenciales de pgAdmin en `docker-compose.yml`