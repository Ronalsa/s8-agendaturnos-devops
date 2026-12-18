# =====================================================================
# Imagen del portal AgendaTurnos
# =====================================================================
# Base: imagen oficial de Nginx, rama estable 1.30 sobre Alpine.
# Se usa una versión fija y no latest, para obtener builds reproducibles.
FROM nginx:1.30-alpine

LABEL org.opencontainers.image.title="AgendaTurnos" \
      org.opencontainers.image.version="1.0.0"

# Mejora 4: un solo proceso de trabajo, acorde al límite de 0,5 CPU de compose.yaml.
RUN sed -i 's/^worker_processes.*/worker_processes  1;/' /etc/nginx/nginx.conf

# Configuración propia del servidor (versión oculta, cabeceras y registro de accesos).
COPY nginx/default.conf /etc/nginx/conf.d/default.conf

# Contenido estático del sitio.
COPY site/ /usr/share/nginx/html/

# Puerto interno del contenedor; compose.yaml lo publica solo en 127.0.0.1.
EXPOSE 80