# =====================================================================
# Imagen del portal AgendaTurnos
# =====================================================================
# Base: imagen oficial de Nginx, rama estable 1.30 sobre Alpine.
# Se usa una versión fija y no latest, para obtener builds reproducibles.
FROM nginx:1.30-alpine

LABEL org.opencontainers.image.title="AgendaTurnos" \
      org.opencontainers.image.version="1.0.0"

# Configuración propia del servidor (oculta la versión y agrega cabeceras).
COPY nginx/default.conf /etc/nginx/conf.d/default.conf

# Contenido estático del sitio.
COPY site/ /usr/share/nginx/html/

# Puerto interno del contenedor; compose.yaml lo publica solo en 127.0.0.1.
EXPOSE 80