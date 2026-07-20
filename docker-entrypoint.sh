#!/bin/sh
set -e

# Configurable PORT env var (default 8080)
# This enables compatibility with GCP Cloud Run ($PORT), ECS, ACI, and K8s
export PORT="${PORT:-8080}"

# Substituir placeholder en el template de config
# Usamos sed (disponible en Alpine) en vez de envsubst (requiere gettext)
sed -i "s/\${PORT}/$PORT/g" /etc/nginx/nginx.conf

# Arrancar nginx en foreground
exec nginx -g "daemon off;"
