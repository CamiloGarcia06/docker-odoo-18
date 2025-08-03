# 🚀 Guía de Inicio Rápido - Odoo 18 con Docker

Esta guía está diseñada para usuarios que **NO** conocen Docker pero quieren usar Odoo 18 fácilmente.

## 📋 Requisitos previos

Antes de empezar, necesitas tener instalado:

### 1. Docker
```bash
# En Ubuntu/Debian
sudo apt update
sudo apt install docker.io docker-compose

# Verificar instalación
docker --version
docker-compose --version
```

### 2. Make (normalmente ya viene instalado)
```bash
# En Ubuntu/Debian
sudo apt install make

# Verificar instalación
make --version
```

## 🎯 Inicio en 3 pasos

### Paso 1: Preparar el entorno
```bash
# Navegar al directorio del proyecto
cd docker-odoo-18

# Configurar permisos (solo la primera vez)
make setup
```

### Paso 2: Iniciar Odoo
```bash
# Iniciar todos los servicios
make start
```

### Paso 3: Acceder a Odoo
1. Abrir navegador en: http://localhost:8069
2. Crear una nueva base de datos cuando se solicite
3. ¡Listo! Ya tienes Odoo funcionando

## 🎮 Comandos básicos que debes conocer

### Ver ayuda (siempre útil)
```bash
make help
```

### Comandos de control
```bash
make start    # Iniciar Odoo
make stop     # Detener Odoo
make restart  # Reiniciar Odoo
```

### Ver qué está pasando
```bash
make status   # Ver si está funcionando
make logs     # Ver mensajes del sistema
```

### Cuando algo sale mal
```bash
make health           # Verificar si todo está bien
make restart          # Reiniciar si hay problemas
make rm && make start # Reinicio completo (mantiene datos)
```

## 🔧 Tareas comunes

### Crear un módulo personalizado
```bash
make scaffold
# Te preguntará el nombre del módulo
# Se creará en la carpeta 'addons/'
```

### Hacer backup de tus datos
```bash
make backup
# Se guarda en la carpeta 'tmp/'
```

### Restaurar backup
```bash
make restore
# Te mostrará los backups disponibles
```

### Entrar al "interior" de Odoo (para desarrolladores)
```bash
make bash    # Terminal dentro de Odoo
make shell   # Python con entorno Odoo
```

## 🏠 Direcciones importantes

| Servicio | URL | Usuario | Contraseña |
|----------|-----|---------|------------|
| **Odoo** | http://localhost:8069 | admin | (la que configures) |
| **pgAdmin** | http://localhost:8080 | admin@admin.com | admin |

## 🆘 Cuando algo no funciona

### Problema: "No se puede conectar"
```bash
make health    # Ver qué servicio falla
make restart   # Reiniciar todo
```

### Problema: "Puerto ocupado"
1. Cambiar puertos en `docker-compose.yml`
2. O detener el proceso que usa el puerto

### Problema: "Sin espacio en disco"
```bash
make clean     # Limpiar archivos temporales
```

### Problema: "Todo está roto"
```bash
make clean-containers  # Resetear sin perder datos
make start            # Volver a empezar
```

### ¿Perdiste todo?
```bash
make restore   # Restaurar desde backup
```

## 💡 Tips útiles

1. **Siempre haz backup antes de cambios importantes**
   ```bash
   make backup
   ```

2. **Si cambias configuración, reinicia**
   ```bash
   make restart
   ```

3. **Para ver errores en tiempo real**
   ```bash
   make logs
   ```

4. **Para desarrollo, usa el shell de Odoo**
   ```bash
   make shell
   ```

## 🎓 Próximos pasos

Una vez que tengas Odoo funcionando:

1. **Aprende Odoo**: Explora los módulos base
2. **Personaliza**: Crea tus propios módulos con `make scaffold`
3. **Desarrolla**: Usa `make shell` para código Python
4. **Respalda**: Usa `make backup` regularmente

## 🚨 Comandos PELIGROSOS (¡Ten cuidado!)

```bash
# ¡Estos comandos BORRAN datos!
make clean-all        # Borra TODO (incluye base de datos)
```

**Nunca uses estos comandos a menos que quieras empezar desde cero.**

## 📞 ¿Necesitas ayuda?

1. Primero: `make help`
2. Segundo: Revisar logs con `make logs`
3. Tercero: Consultar el `README.md` completo

¡Ya estás listo para usar Odoo 18 con Docker! 🎉