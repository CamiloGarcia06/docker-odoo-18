# Usar la imagen oficial de Odoo 18
FROM odoo:18.0

# Cambiar a usuario root temporalmente
USER root

# Crear directorios necesarios
RUN mkdir -p /var/log/odoo \
    && mkdir -p /etc/odoo \
    && mkdir -p /mnt/extra-addons \
    && chown -R odoo:odoo /var/log/odoo \
    && chown -R odoo:odoo /etc/odoo \
    && chown -R odoo:odoo /mnt/extra-addons

# Opcional: Instalar dependencias adicionales solo si es necesario
# Descomenta las siguientes líneas solo si necesitas paquetes específicos
# RUN apt-get update && apt-get install -y \
#     curl \
#     vim \
#     && rm -rf /var/lib/apt/lists/*

# Opcional: Instalar paquetes de Python adicionales
# RUN pip3 install --no-cache-dir \
#     requests \
#     pandas

# Volver al usuario odoo
USER odoo

# Exponer el puerto 8069
EXPOSE 8069

# Punto de entrada predeterminado
ENTRYPOINT ["/entrypoint.sh"]
CMD ["odoo"]