#!/bin/sh
set -e

# Configurable PORT env var (default 8080)
# This enables compatibility with GCP Cloud Run ($PORT), ECS, ACI, and K8s
export PORT="${PORT:-8080}"

# Substituir placeholder en el template de config
# Usamos sed a stdout + cat en vez de sed -i para evitar necesidad
# de escribir en el directorio /etc/nginx/ como user no-root
sed "s/\${PORT}/$PORT/g" /etc/nginx/nginx.conf.template >/tmp/nginx.conf
cat /tmp/nginx.conf >/etc/nginx/nginx.conf

# Arrancar nginx en foreground
exec nginx -g "daemon off;"
