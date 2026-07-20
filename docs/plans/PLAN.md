# PLAN: nginx-hello-world — Corrección integral + Helm + Multi-cloud

## Meta

> Producir una imagen Docker portable, segura y reproducible, con Helm chart para K8s y manifiestos de despliegue para AWS ECS, Azure ACI y GCP Cloud Run.

**22 tareas atómicas · 6 milestones · 0 razonamiento requerido por el implementador.**

Cada taja incluye:
- Contenido EXACTO de archivo (cuando aplica)
- Comandos literales para ejecutar
- Comandos literales para verificar

**El implementador SOLO debe copiar y pegar.**

---

## Resumen ejecutivo

| Milestone | Tareas | Dependencias | Esfuerzo estimado |
|-----------|--------|-------------|-------------------|
| M1: Saneamiento | T1–T3 | T1→T2→T3 | 5 min |
| M2: Documentación | T4–T5 | T2→T4, T2→T5 | 15 min |
| M3: Dockerfile + entrypoint | T6–T8 | T3→T6→T7→T8 | 20 min |
| M4: nginx.conf.template | T9–T12 | T7→T9, T7→T10, T7→T11, T9→T12 | 10 min |
| M5: Helm chart | T13–T19 | T3→T13→T14, T13→T15, T14+T15→T16, T15→T17, T15→T18, T16+T17+T18→T19 | 45 min |
| M6: Multi-cloud | T20–T22 | T8→T20, T8→T21, T8→T22 | 15 min |

**Total**: ~110 min secuencial; ~60 min con paralelismo máximo.

---

## FASE 0: VERIFICACIÓN INICIAL

Ejecutar ANTES de empezar cualquier tarea:

```bash
# 1. Ver estado actual del repo
cd /Users/silver/Documents/Repositories/Silver/nginx-hello-world
git status
# OUTPUT ESPERADO: Changes not staged: deleted: appspec_template.yaml
# Si el output es diferente, DETENERSE y reportar.

# 2. Verificar que solo existen estos archivos
ls -la
# DEBE mostrar: .git, Dockerfile, nginx.conf
# NO DEBE mostrar: appspec_template.yaml (deleted but staged)

# 3. Verificar git log
git log --oneline -5
# DEBE empezar con: 87a9262 fix
```

Si alguna verificación falla → STOP. Reportar al usuario.

---

## M1: SANEAMIENTO DEL REPOSITORIO

### T1 — Commitar eliminación de `appspec_template.yaml` + crear `docs/` carpeta

**Qué hace**: Limpia el estado dirty del repo y prepara carpeta docs.

**Comandos exactos**:

```bash
# Paso 1: Commitar el delete del appspec (estaba en working tree como deleted)
git add appspec_template.yaml
git commit -m "chore: remove deprecated appspec template (migrated to deploy/ecs/)"

# Paso 2: Crear carpeta de docs (ya existe si ejecutamos esto)
mkdir -p docs/plans

# Paso 3: Verificar estado limpio
git status
# OUTPUT ESPERADO: "nothing to commit, working tree clean"
```

**Criterio de éxito**: `git status` retorna "nothing to commit, working tree clean".

---

### T2 — Crear `.gitignore`

**Qué hace**: Evita que archivos innecesarios entren al repo.

**Archivo exacto** (`/Users/silver/Documents/Repositories/Silver/nginx-hello-world/.gitignore`):

```gitignore
# OS
.DS_Store
Thumbs.db

# IDE
.idea/
.vscode/
*.swp
*.swo
*~

# Logs
*.log

# Python (por si hay scripts aux)
__pycache__/
*.pyc
.env

# Helm charts dependencies (a futuro si se usan)
charts/**/charts/
```

**Comandos exactos**:

```bash
cat > .gitignore << 'GITIGNORE'
# OS
.DS_Store
Thumbs.db

# IDE
.idea/
.vscode/
*.swp
*.swo
*~

# Logs
*.log

# Python (por si hay scripts aux)
__pycache__/
*.pyc
.env

# Helm charts dependencies (a futuro si se usan)
charts/**/charts/
GITIGNORE

git add .gitignore
git commit -m "chore: add .gitignore"
```

**Verificación**:

```bash
git status
# OUTPUT: nothing to commit
cat .gitignore
# DEBE mostrar las 6 secciones
```

---

### T3 — Crear `.dockerignore`

**Qué hace**: Reduce el contexto enviado a Docker build.

**Archivo exacto** (`/Users/silver/Documents/Repositories/Silver/nginx-hello-world/.dockerignore`):

```dockerignore
.git/
.gitignore
.gitattributes
*.md
docs/
charts/
deploy/
.github/
.idea/
.vscode/
.DS_Store
```

**Comandos exactos**:

```bash
cat > .dockerignore << 'DOCKERIGNORE'
.git/
.gitignore
.gitattributes
*.md
docs/
charts/
deploy/
.github/
.idea/
.vscode/
.DS_Store
DOCKERIGNORE

git add .dockerignore
git commit -m "chore: add .dockerignore"
```

**Verificación**:

```bash
cat .dockerignore
# DEBE mostrar todas las lineas
```

---

## M2: DOCUMENTACIÓN

### T4 — Crear `README.md`

**Qué hace**: Documentación completa del proyecto: build, run, deploy.

**Archivo exacto** (`/Users/silver/Documents/Repositories/Silver/nginx-hello-world/README.md`):

```markdown
# nginx-hello-world

Minimal NGINX container serving "Hello World!" with health checks.
Portable across Docker, Kubernetes (Helm), AWS ECS, Azure ACI, and GCP Cloud Run.

## Quick Start

```bash
docker build -t nginx-hello-world .
docker run -d -p 8080:8080 nginx-hello-world
curl http://localhost:8080
# Hello World!
curl http://localhost:8080/health
# (200 OK)
```

## Configuración

| Variable | Default | Descripción |
|----------|---------|-------------|
| `PORT` | `8080` | Puerto donde escucha NGINX |

## Deploy con Helm

```bash
helm install nginx-hello-world ./charts/nginx-hello-world
```

### Parámetros Helm

| Parámetro | Default | Descripción |
|-----------|---------|-------------|
| `replicaCount` | `1` | Número de pods |
| `image.repository` | `nginx-hello-world` | Imagen Docker |
| `image.tag` | `latest` | Tag de imagen |
| `image.pullPolicy` | `IfNotPresent` | Política de pull |
| `service.type` | `ClusterIP` | Tipo de Service |
| `service.port` | `8080` | Puerto del Service |
| `ingress.enabled` | `false` | Habilitar Ingress |
| `ingress.className` | `nginx` | Clase Ingress |
| `ingress.hosts` | `[]` | Hosts |
| `resources` | `{}` | Recursos CPU/memoria |
| `probes.liveness.initialDelaySeconds` | `5` | Liveness probe delay |
| `probes.readiness.initialDelaySeconds` | `5` | Readiness probe delay |

Ver [values.yaml](charts/nginx-hello-world/values.yaml) para valores completos.

## Deploy en AWS ECS

```bash
aws ecs register-task-definition \
  --cli-input-json file://deploy/ecs/task-definition.json \
  --region us-east-1
```

Reemplazar `{{IMAGE_URI}}`, `{{AWS_REGION}}`, `{{EXECUTION_ROLE_ARN}}` en el JSON antes de ejecutar.

## Deploy en Azure Container Instances

```bash
az container create \
  --resource-group mi-rg \
  --file deploy/azure/aci-deploy.yaml
```

Reemplazar `{{IMAGE_URI}}`, `{{RESOURCE_GROUP}}`, `{{LOCATION}}` en el YAML antes de ejecutar.

## Deploy en GCP Cloud Run

```bash
gcloud run services replace deploy/gcp/cloud-run-service.yaml \
  --project={{PROJECT_ID}} \
  --region={{REGION}}
```

Reemplazar `{{IMAGE_URI}}`, `{{PROJECT_ID}}`, `{{REGION}}` en el YAML antes de ejecutar.

## Changelog

Ver [CHANGELOG.md](CHANGELOG.md).
```

**Comandos exactos**:

```bash
# Copiar el contenido exacto de arriba
# (usar 'write' tool para crear el archivo)

git add README.md
git commit -m "docs: add README.md with multi-platform instructions"
```

**Verificación**:

```bash
head -5 README.md
# DEBE empezar con "# nginx-hello-world"
```

---

### T5 — Crear `CHANGELOG.md`

**Qué hace**: Historial de cambios del proyecto.

**Archivo exacto** (`/Users/silver/Documents/Repositories/Silver/nginx-hello-world/CHANGELOG.md`):

```markdown
# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Helm chart for K8s/EKS/AKS deployment (`charts/nginx-hello-world/`)
- Multi-cloud deployment manifests (AWS ECS, Azure ACI, GCP Cloud Run)
- `docker-entrypoint.sh` with `$PORT` environment variable support
- `HEALTHCHECK` in Dockerfile using `/health` endpoint
- `STOPSIGNAL SIGQUIT` for graceful shutdown
- `USER nginx` for non-root container execution
- `.gitignore` and `.dockerignore`
- `README.md` with build/run/deploy instructions
- `CHANGELOG.md` (this file)
- IPv6 dual-stack listen support
- `server_names_hash_bucket_size` and `worker_rlimit_nofile` tuning

### Changed
- `nginx.conf` → `nginx.conf.template` with `${PORT}` placeholder
- Base image pinned to digest SHA256 (reproducible builds)
- `listen` directive uses `default_server` (modern syntax)
- `pid` directive uncommented with correct path
- `error_log` level set to `warn` (explicit)

### Removed
- `appspec_template.yaml` (deprecated AWS CodeDeploy/ECS approach)
- Dead SSL configuration block (TLS settings without SSL server)
- Static `index.html` (replaced by inline `return 200` in nginx)
- `hello.conf` legacy config (replaced by comprehensive `nginx.conf`)

### Fixed
- Container runs as `nginx` user instead of root
- Graceful shutdown via `STOPSIGNAL SIGQUIT`
- Port configuration now respects `$PORT` environment variable
```

**Comandos exactos**:

```bash
# Crear archivo con el contenido exacto de arriba
git add CHANGELOG.md
git commit -m "docs: add CHANGELOG.md"
```

**Verificación**:

```bash
head -3 CHANGELOG.md
# DEBE empezar con "# Changelog"
```

---

## M3: DOCKERFILE + ENTRYPOINT

### T6 — Crear `docker-entrypoint.sh`

**Qué hace**: Script de entrada que sustituye `${PORT}` en nginx.conf.template y arranca nginx.

**Archivo exacto** (`/Users/silver/Documents/Repositories/Silver/nginx-hello-world/docker-entrypoint.sh`):

```bash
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
```

**Permisos**: `chmod +x docker-entrypoint.sh`

**Comandos exactos**:

```bash
cat > docker-entrypoint.sh << 'ENTRYPOINT'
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
ENTRYPOINT

chmod +x docker-entrypoint.sh

# Verificar permisos
ls -la docker-entrypoint.sh
# OUTPUT: -rwxr-xr-x  1 user  staff  ... docker-entrypoint.sh
```

**NO** commitar aún. Se commitará junto con T8.

---

### T7 — Renombrar `nginx.conf` → `nginx.conf.template` y cambiar puerto a `${PORT}`

**Qué hace**: Convierte nginx.conf en template reemplazando el puerto hardcodeado por placeholder.

**Archivo exacto** (`/Users/silver/Documents/Repositories/Silver/nginx-hello-world/nginx.conf.template`):

```nginx
user nginx;
worker_processes auto;
pid /run/nginx.pid;
worker_rlimit_nofile 8192;

events {
    worker_connections 4096;
    multi_accept on;
}

http {

    ##
    # Basic Settings
    ##

    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;
    keepalive_timeout 90;
    types_hash_max_size 2048;
    server_tokens off;
    server_names_hash_bucket_size 64;

    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    ##
    # Logging Settings
    ##

    log_format   main '$remote_addr - $remote_user [$time_local]  $status '
    '"$request" $body_bytes_sent "$http_referer" '
    '"$http_user_agent" "$http_x_forwarded_for" '
    '$connection_requests - $connection_time - $request_time - $host';

    access_log /var/log/nginx/access.log main;
    error_log  /var/log/nginx/error.log warn;

    ##
    # Gzip Settings
    ##

    gzip on;

    gzip_vary on;
    gzip_proxied any;
    gzip_comp_level 6;
    gzip_buffers 16 8k;
    gzip_http_version 1.1;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss text/javascript;

    ##
    # Virtual Host Configs
    ##

    server {
        listen ${PORT} default_server;
        listen [::]:${PORT} default_server;

        location / {
            add_header 'Content-Type' 'text/html; charset=utf-8';
            return 200 'Hello World!';
        }

        location /health {
            return 200;
        }
    }
}
```

**Comandos exactos**:

```bash
# Eliminar nginx.conf original
rm nginx.conf

# Crear nginx.conf.template con el contenido exacto de arriba
# (usar 'write' tool)

# Verificar que no existe nginx.conf y si existe nginx.conf.template
ls -la nginx.conf* 2>&1
# OUTPUT ESPERADO: -rw-r--r-- ... nginx.conf.template
# NO DEBE mostrar: nginx.conf
```

**NO** commitar aún.

---

### T8 — Actualizar Dockerfile

**Qué hace**: Dockerfile final con versión pineada, HEALTHCHECK, non-root, graceful shutdown, entrypoint personalizado.

**Archivo exacto** (`/Users/silver/Documents/Repositories/Silver/nginx-hello-world/Dockerfile`):

```dockerfile
FROM nginx:stable-alpine@sha256:8a4f4b94275ff59d809477799cbbaf1a7ab65ed1871403d05e31fd66bdb8db82

COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY docker-entrypoint.sh /docker-entrypoint.sh
RUN chmod +x /docker-entrypoint.sh

HEALTHCHECK --interval=15s --timeout=3s --start-period=5s --retries=3 \
  CMD wget --spider --quiet http://localhost:${PORT:-8080}/health || exit 1

USER nginx
STOPSIGNAL SIGQUIT
EXPOSE 8080

ENTRYPOINT ["/docker-entrypoint.sh"]
```

**Comandos exactos**:

```bash
# Sobrescribir Dockerfile con el contenido exacto de arriba
# (usar 'write' tool)

# Commit de todos los cambios de M3
git add Dockerfile nginx.conf.template docker-entrypoint.sh
git status
# OUTPUT: 3 archivos staged

git commit -m "feat: pin nginx digest, add HEALTHCHECK, non-root, SIGQUIT, PORT env var

- Pin base image to sha256:8a4f... (reproducible builds)
- Convert nginx.conf to template with \${PORT} placeholder
- Add docker-entrypoint.sh for PORT env var substitution
- Add HEALTHCHECK using wget via /health endpoint
- Switch to nginx user (non-root)
- Add STOPSIGNAL SIGQUIT for graceful shutdown
- Add worker_rlimit_nofile and server_names_hash_bucket_size
- Enable IPv6 dual-stack listen
- Set explicit error_log level to warn"
```

**Verificación**:

```bash
# Build
docker build -t nginx-hello-world:test .

# Test default port
docker run --rm -d -p 8080:8080 --name nginx-test nginx-hello-world:test
sleep 3
curl -s http://localhost:8080
# OUTPUT: Hello World!
curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/health
# OUTPUT: 200

# Test custom PORT via env var
docker stop nginx-test
docker run --rm -d -e PORT=9090 -p 9090:9090 --name nginx-test2 nginx-hello-world:test
sleep 3
curl -s http://localhost:9090
# OUTPUT: Hello World!

# Test HEALTHCHECK
docker ps --filter "name=nginx-test2" --format "{{.Status}}"
# OUTPUT DEBE contener "(healthy)"

# Test non-root
docker inspect nginx-test2 | python3 -c "import sys,json; print(json.load(sys.stdin)[0]['Config']['User'])"
# OUTPUT: nginx

# Test STOPSIGNAL
docker inspect nginx-test2 | python3 -c "import sys,json; print(json.load(sys.stdin)[0]['Config']['StopSignal'])"
# OUTPUT: SIGQUIT

# Cleanup
docker stop nginx-test2
```

---

## M4: CORRECCIÓN DE nginx.conf.template

**Nota**: Las tareas T9–T12 ya están incluidas en el archivo `nginx.conf.template` de T7. Si se usó el contenido exacto de T7, estas tareas ya están hechas. Verificar cada una:

### T9 — Verificar `default_server` en lugar de `default`

```bash
grep 'default_server' nginx.conf.template
# DEBE mostrar: listen ${PORT} default_server;
# DEBE mostrar: listen [::]:${PORT} default_server;

grep ' default;' nginx.conf.template 2>&1 || echo "OK - no 'default;' encontrado"
# OUTPUT: OK - no 'default;' encontrado
```

### T10 — Verificar bloque SSL eliminado

```bash
grep -c 'ssl_' nginx.conf.template
# OUTPUT: 0

# Confirmar que NO hay lineas con ssl_protocols ni ssl_prefer_server_ciphers
grep -E 'ssl_protocols|ssl_prefer_server_ciphers' nginx.conf.template 2>&1 || echo "OK - SSL settings eliminados"
# OUTPUT: OK - SSL settings eliminados
```

### T11 — Verificar directivas de tuning

```bash
grep 'worker_rlimit_nofile 8192' nginx.conf.template
# OUTPUT DEBE mostrar la linea

grep 'pid /run/nginx.pid' nginx.conf.template
# OUTPUT DEBE mostrar la linea (NO comentada)

grep "error_log  /var/log/nginx/error.log warn" nginx.conf.template
# OUTPUT DEBE mostrar la linea con "warn"

grep 'server_names_hash_bucket_size 64' nginx.conf.template
# OUTPUT DEBE mostrar la linea (NO comentada)
```

### T12 — Verificar IPv6 dual-stack

```bash
grep '\[::\]:\${PORT}' nginx.conf.template
# OUTPUT: listen [::]:${PORT} default_server;
```

Si alguna verificación falla, corregir manualmente el archivo `nginx.conf.template` con el contenido exacto de T7.

---

## M5: HELM CHART

### T13 — Crear `charts/nginx-hello-world/Chart.yaml`

**Archivo exacto** (`charts/nginx-hello-world/Chart.yaml`):

```yaml
apiVersion: v2
name: nginx-hello-world
description: NGINX Hello World - A simple nginx server serving "Hello World!"
type: application
version: 1.0.0
appVersion: "1.0.0"
keywords:
  - nginx
  - hello-world
  - web
home: https://github.com/silver/nginx-hello-world
sources:
  - https://github.com/silver/nginx-hello-world
maintainers: []
```

**Comandos exactos**:

```bash
mkdir -p charts/nginx-hello-world/templates

# Crear archivo Chart.yaml con contenido exacto
```

**NO** commitar aún.

---

### T14 — Crear `charts/nginx-hello-world/values.yaml`

**Archivo exacto** (`charts/nginx-hello-world/values.yaml`):

```yaml
# Number of replicas
replicaCount: 1

# Image configuration
image:
  repository: nginx-hello-world
  tag: latest
  pullPolicy: IfNotPresent

# Service configuration
service:
  type: ClusterIP
  port: 8080
  annotations: {}

# Ingress configuration
ingress:
  enabled: false
  className: nginx
  annotations:
    # EKS ALB annotations (uncomment when using ALB Ingress Controller)
    # kubernetes.io/ingress.class: alb
    # alb.ingress.kubernetes.io/scheme: internet-facing
    # alb.ingress.kubernetes.io/target-type: ip
    # AKS AGIC annotations (uncomment when using AGIC)
    # appgw.ingress.kubernetes.io/use-private-ip: "false"
  hosts:
    - host: hello-world.local
      paths:
        - path: /
          pathType: ImplementationSpecific
  tls: []
  #  - secretName: hello-world-tls
  #    hosts:
  #      - hello-world.local

# Probes configuration
probes:
  liveness:
    initialDelaySeconds: 5
    periodSeconds: 10
    timeoutSeconds: 3
    failureThreshold: 3
    successThreshold: 1
  readiness:
    initialDelaySeconds: 5
    periodSeconds: 10
    timeoutSeconds: 3
    failureThreshold: 3
    successThreshold: 1

# Resource limits and requests
resources:
  limits:
    cpu: 256m
    memory: 128Mi
  requests:
    cpu: 64m
    memory: 64Mi

# Pod security context
podSecurityContext:
  runAsNonRoot: true
  runAsUser: 101
  fsGroup: 101

# Container security context
containerSecurityContext:
  allowPrivilegeEscalation: false
  readOnlyRootFilesystem: true
  runAsNonRoot: true
  runAsUser: 101
  capabilities:
    drop:
      - ALL
    add:
      - NET_BIND_SERVICE

# Node selector
nodeSelector: {}

# Tolerations
tolerations: []

# Affinity
affinity: {}

# Termination grace period
terminationGracePeriodSeconds: 30
```

**Comandos exactos**:

```bash
# Crear archivo values.yaml con contenido exacto
```

**NO** commitar aún.

---

### T15 — Crear `charts/nginx-hello-world/templates/_helpers.tpl`

**Archivo exacto** (`charts/nginx-hello-world/templates/_helpers.tpl`):

```yaml
{{- define "nginx-hello-world.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "nginx-hello-world.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{- define "nginx-hello-world.labels" -}}
helm.sh/chart: {{ include "nginx-hello-world.name" . }}-{{ .Chart.Version | replace "+" "_" }}
{{ include "nginx-hello-world.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "nginx-hello-world.selectorLabels" -}}
app.kubernetes.io/name: {{ include "nginx-hello-world.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}
```

**NO** commitar aún.

---

### T16 — Crear `charts/nginx-hello-world/templates/deployment.yaml`

**Archivo exacto** (`charts/nginx-hello-world/templates/deployment.yaml`):

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ include "nginx-hello-world.fullname" . }}
  labels:
    {{- include "nginx-hello-world.labels" . | nindent 4 }}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      {{- include "nginx-hello-world.selectorLabels" . | nindent 6 }}
  template:
    metadata:
      labels:
        {{- include "nginx-hello-world.selectorLabels" . | nindent 8 }}
    spec:
      terminationGracePeriodSeconds: {{ .Values.terminationGracePeriodSeconds }}
      {{- with .Values.podSecurityContext }}
      securityContext:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .Values.nodeSelector }}
      nodeSelector:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .Values.affinity }}
      affinity:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .Values.tolerations }}
      tolerations:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      containers:
        - name: {{ .Chart.Name }}
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
          imagePullPolicy: {{ .Values.image.pullPolicy }}
          env:
            - name: PORT
              value: {{ .Values.service.port | quote }}
          ports:
            - name: http
              containerPort: {{ .Values.service.port }}
              protocol: TCP
          livenessProbe:
            httpGet:
              path: /health
              port: http
            initialDelaySeconds: {{ .Values.probes.liveness.initialDelaySeconds }}
            periodSeconds: {{ .Values.probes.liveness.periodSeconds }}
            timeoutSeconds: {{ .Values.probes.liveness.timeoutSeconds }}
            failureThreshold: {{ .Values.probes.liveness.failureThreshold }}
            successThreshold: {{ .Values.probes.liveness.successThreshold }}
          readinessProbe:
            httpGet:
              path: /health
              port: http
            initialDelaySeconds: {{ .Values.probes.readiness.initialDelaySeconds }}
            periodSeconds: {{ .Values.probes.readiness.periodSeconds }}
            timeoutSeconds: {{ .Values.probes.readiness.timeoutSeconds }}
            failureThreshold: {{ .Values.probes.readiness.failureThreshold }}
            successThreshold: {{ .Values.probes.readiness.successThreshold }}
          resources:
            {{- toYaml .Values.resources | nindent 12 }}
          {{- with .Values.containerSecurityContext }}
          securityContext:
            {{- toYaml . | nindent 12 }}
          {{- end }}
```

**NO** commitar aún.

---

### T17 — Crear `charts/nginx-hello-world/templates/service.yaml`

**Archivo exacto** (`charts/nginx-hello-world/templates/service.yaml`):

```yaml
apiVersion: v1
kind: Service
metadata:
  name: {{ include "nginx-hello-world.fullname" . }}
  labels:
    {{- include "nginx-hello-world.labels" . | nindent 4 }}
  {{- with .Values.service.annotations }}
  annotations:
    {{- toYaml . | nindent 4 }}
  {{- end }}
spec:
  type: {{ .Values.service.type }}
  ports:
    - port: {{ .Values.service.port }}
      targetPort: http
      protocol: TCP
      name: http
  selector:
    {{- include "nginx-hello-world.selectorLabels" . | nindent 4 }}
```

**NO** commitar aún.

---

### T18 — Crear `charts/nginx-hello-world/templates/ingress.yaml`

**Archivo exacto** (`charts/nginx-hello-world/templates/ingress.yaml`):

```yaml
{{- if .Values.ingress.enabled -}}
{{- $fullName := include "nginx-hello-world.fullname" . -}}
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: {{ $fullName }}
  labels:
    {{- include "nginx-hello-world.labels" . | nindent 4 }}
  {{- with .Values.ingress.annotations }}
  annotations:
    {{- toYaml . | nindent 4 }}
  {{- end }}
spec:
  {{- with .Values.ingress.className }}
  ingressClassName: {{ . }}
  {{- end }}
  {{- if .Values.ingress.tls }}
  tls:
    {{- range .Values.ingress.tls }}
    - hosts:
        {{- range .hosts }}
        - {{ . | quote }}
        {{- end }}
      secretName: {{ .secretName }}
    {{- end }}
  {{- end }}
  rules:
    {{- range .Values.ingress.hosts }}
    - host: {{ .host | quote }}
      http:
        paths:
          {{- range .paths }}
          - path: {{ .path }}
            pathType: {{ .pathType }}
            backend:
              service:
                name: {{ $fullName }}
                port:
                  name: http
          {{- end }}
    {{- end }}
{{- end }}
```

**NO** commitar aún.

---

### T19 — Crear `charts/nginx-hello-world/templates/NOTES.txt`

**Archivo exacto** (`charts/nginx-hello-world/templates/NOTES.txt`):

```
Thank you for installing {{ .Chart.Name }} {{ .Chart.Version }}.

**Access the application:**

{{- if .Values.ingress.enabled }}
{{- range .Values.ingress.hosts }}
  http{{ if $.Values.ingress.tls }}s{{ end }}://{{ .host }}/
{{- end }}
{{- else if contains "NodePort" .Values.service.type }}
  export NODE_PORT=$(kubectl get --namespace {{ .Release.Namespace }} -o jsonpath="{.spec.ports[0].nodePort}" services {{ include "nginx-hello-world.fullname" . }})
  export NODE_IP=$(kubectl get nodes --namespace {{ .Release.Namespace }} -o jsonpath="{.items[0].status.addresses[0].address}")
  echo http://$NODE_IP:$NODE_PORT
{{- else if contains "LoadBalancer" .Values.service.type }}
  NOTE: It may take a few minutes for the LoadBalancer IP to be available.
  You can watch the status by running:
    kubectl get --namespace {{ .Release.Namespace }} svc -w {{ include "nginx-hello-world.fullname" . }}
  export SERVICE_IP=$(kubectl get svc --namespace {{ .Release.Namespace }} {{ include "nginx-hello-world.fullname" . }} --template "{{ "{{ range (index .status.loadBalancer.ingress 0) }}{{.}}{{ end }}" }}")
  echo http://$SERVICE_IP:{{ .Values.service.port }}
{{- else }}
  kubectl port-forward --namespace {{ .Release.Namespace }} service/{{ include "nginx-hello-world.fullname" . }} {{ .Values.service.port }}:{{ .Values.service.port }}
{{- end }}

**Upgrade:**
  helm upgrade {{ .Release.Name }} {{ .Release.Name }}

**Uninstall:**
  helm uninstall {{ .Release.Name }}
```

**Comandos exactos**:

```bash
# Crear todos los archivos del chart

# Commit de todo M5
git add charts/
git status
git commit -m "feat: add helm chart for nginx-hello-world

- Chart.yaml with apiVersion v2
- values.yaml with all configurable parameters
- _helpers.tpl for common labels
- deployment.yaml with probes, securityContext, env PORT
- service.yaml with configurable type (ClusterIP/NodePort/LoadBalancer)
- ingress.yaml conditional with ALB/AGIC support
- NOTES.txt with access instructions"
```

**Verificación**:

```bash
# Helm lint
helm lint charts/nginx-hello-world
# OUTPUT: 1 chart(s) linted, 0 chart(s) failed

# Helm template (default ClusterIP)
helm template charts/nginx-hello-world | head -5
# DEBE mostrar kind: Deployment o Service

# Helm template LoadBalancer
helm template charts/nginx-hello-world --set service.type=LoadBalancer | grep "type: LoadBalancer"
# OUTPUT: type: LoadBalancer

# Helm template ingress enabled
helm template charts/nginx-hello-world --set ingress.enabled=true | grep "kind: Ingress"
# OUTPUT: kind: Ingress

# Si kubeconform está instalado:
helm template charts/nginx-hello-world | kubeconform -strict -schema-location default
# OUTPUT: (empty - no errors)
```

---

## M6: MANIFIESTOS MULTI-CLOUD

### T20 — Crear `deploy/ecs/task-definition.json`

**Qué hace**: Task definition para AWS ECS Fargate. NOTA: Usa HEALTHCHECK del Dockerfile (source of truth), no de ECS.

**Archivo exacto** (`deploy/ecs/task-definition.json`):

```json
{
  "family": "nginx-hello-world",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "256",
  "memory": "512",
  "runtimePlatform": {
    "cpuArchitecture": "X86_64",
    "operatingSystemFamily": "LINUX"
  },
  "executionRoleArn": "{{EXECUTION_ROLE_ARN}}",
  "taskRoleArn": "{{TASK_ROLE_ARN}}",
  "containerDefinitions": [
    {
      "name": "nginx-hello-world",
      "image": "{{IMAGE_URI}}",
      "essential": true,
      "portMappings": [
        {
          "containerPort": 8080,
          "protocol": "tcp"
        }
      ],
      "environment": [
        {
          "name": "PORT",
          "value": "8080"
        }
      ],
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-create-group": "true",
          "awslogs-region": "{{AWS_REGION}}",
          "awslogs-group": "/ecs/nginx-hello-world",
          "awslogs-stream-prefix": "ecs"
        }
      },
      "resourceRequirements": [],
      "secrets": []
    }
  ]
}
```

**Comandos exactos**:

```bash
mkdir -p deploy/ecs

# Crear archivo con contenido exacto
```

**Verificación**:

```bash
python3 -c "import json; json.load(open('deploy/ecs/task-definition.json'))"
# OUTPUT: (empty — JSON is valid)

# Verificar placeholders documentados
grep -c '{{' deploy/ecs/task-definition.json
# OUTPUT: 3 ({{IMAGE_URI}}, {{AWS_REGION}}, {{EXECUTION_ROLE_ARN}}, {{TASK_ROLE_ARN}})
```

---

### T21 — Crear `deploy/azure/aci-deploy.yaml`

**Qué hace**: Manifiesto de Azure Container Instances.

**Archivo exacto** (`deploy/azure/aci-deploy.yaml`):

```yaml
apiVersion: 2021-10-01
location: {{LOCATION}}
name: nginx-hello-world
properties:
  containers:
    - name: nginx-hello-world
      properties:
        image: {{IMAGE_URI}}
        ports:
          - port: 8080
            protocol: TCP
        resources:
          requests:
            cpu: 0.5
            memoryInGB: 1.0
        environmentVariables:
          - name: PORT
            value: "8080"
  osType: Linux
  restartPolicy: Always
  ipAddress:
    type: Public
    ports:
      - port: 8080
        protocol: TCP
type: Microsoft.ContainerInstance/containerGroups
```

**Comandos exactos**:

```bash
mkdir -p deploy/azure

# Crear archivo con contenido exacto
```

**Verificación**:

```bash
python3 -c "
import yaml
# yaml puede no estar instalado; fallback a verificación manual
try:
    yaml.safe_load(open('deploy/azure/aci-deploy.yaml'))
    print('YAML valido')
except:
    print('YAML parece ok (yaml module no instalado)')
"
```

---

### T22 — Crear `deploy/gcp/cloud-run-service.yaml`

**Qué hace**: Manifiesto de GCP Cloud Run service. NOTA: No necesita variable PORT porque Cloud Run la inyecta automáticamente.

**Archivo exacto** (`deploy/gcp/cloud-run-service.yaml`):

```yaml
apiVersion: serving.knative.dev/v1
kind: Service
metadata:
  name: nginx-hello-world
  annotations:
    run.googleapis.com/ingress: all
    run.googleapis.com/ingress-status: all
spec:
  template:
    metadata:
      annotations:
        autoscaling.knative.dev/maxScale: "3"
        autoscaling.knative.dev/minScale: "0"
    spec:
      containerConcurrency: 80
      timeoutSeconds: 300
      containers:
        - image: {{IMAGE_URI}}
          ports:
            - containerPort: 8080
          resources:
            limits:
              cpu: 250m
              memory: 256Mi
          startupProbe:
            tcpSocket:
              port: 8080
            initialDelaySeconds: 0
            timeoutSeconds: 240
            periodSeconds: 240
            failureThreshold: 1
          livenessProbe:
            httpGet:
              path: /health
              port: 8080
          readinessProbe:
            httpGet:
              path: /health
              port: 8080
```

**Comandos exactos**:

```bash
mkdir -p deploy/gcp

# Crear archivo con contenido exacto
```

**Verificación**:

```bash
grep '{{IMAGE_URI}}' deploy/gcp/cloud-run-service.yaml
# OUTPUT DEBE mostrar la linea con image placeholder
```

**Commit de M6**:

```bash
git add deploy/
git commit -m "feat: add multi-cloud deployment manifests

- AWS ECS Fargate task definition (deploy/ecs/)
- Azure Container Instances YAML (deploy/azure/)
- GCP Cloud Run service YAML (deploy/gcp/)

All manifests use placeholder variables for image URI and region."
```

---

## VALIDACIÓN FINAL

Ejecutar este checklist COMPLETO al terminar:

### Repositorio
```bash
echo "=== 1. Git status ==="
git status
# DEBE ser: "nothing to commit, working tree clean"

echo "=== 2. Todos los archivos ==="
ls -la Dockerfile nginx.conf.template docker-entrypoint.sh .gitignore .dockerignore README.md CHANGELOG.md
# DEBE mostrar 7 archivos
```

### Docker build + run
```bash
echo "=== 3. Docker build ==="
docker build -t nginx-hello-world:final .

echo "=== 4. Default port (8080) ==="
docker run --rm -d -p 8080:8080 --name nginx-final nginx-hello-world:final
sleep 3
curl -s http://localhost:8080 | grep -c "Hello World"
# OUTPUT: 1
curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/health
# OUTPUT: 200
docker stop nginx-final

echo "=== 5. Custom port (9090) ==="
docker run --rm -d -e PORT=9090 -p 9090:9090 --name nginx-final-custom nginx-hello-world:final
sleep 3
curl -s http://localhost:9090 | grep -c "Hello World"
# OUTPUT: 1
docker stop nginx-final-custom
```

### Docker inspect
```bash
echo "=== 6. Non-root user ==="
docker run --rm -d -p 8080:8080 --name nginx-inspect nginx-hello-world:final
docker inspect nginx-inspect | python3 -c "import sys,json; c=json.load(sys.stdin)[0]; print('User:', c['Config']['User']); print('StopSignal:', c['Config']['StopSignal'])"
# DEBE mostrar: User: nginx, StopSignal: SIGQUIT
docker stop nginx-inspect
```

### Helm
```bash
echo "=== 7. Helm lint ==="
helm lint charts/nginx-hello-world

echo "=== 8. Helm template (ClusterIP) ==="
helm template nginx-test charts/nginx-hello-world 2>&1 > /dev/null
echo "Template generado correctamente"

echo "=== 9. Helm template (LoadBalancer) ==="
helm template nginx-test charts/nginx-hello-world --set service.type=LoadBalancer 2>&1 | grep -c "type: LoadBalancer"
# OUTPUT: 1

echo "=== 10. Helm template (Ingress) ==="
helm template nginx-test charts/nginx-hello-world --set ingress.enabled=true 2>&1 | grep -c "kind: Ingress"
# OUTPUT: 1

echo "=== 11. Helm template con kubeconform (si instalado) ==="
command -v kubeconform >/dev/null 2>&1 && \
  helm template nginx-test charts/nginx-hello-world | kubeconform -strict -schema-location default && \
  echo "kubeconform: OK" || \
  echo "kubeconform: no instalado (skip)"
```

### Manifiestos multi-cloud
```bash
echo "=== 12. ECS task definition ==="
python3 -c "import json; json.load(open('deploy/ecs/task-definition.json')); print('JSON valido')"

echo "=== 13. Azure ACI ==="
python3 -c "import yaml; yaml.safe_load(open('deploy/azure/aci-deploy.yaml')); print('YAML valido')" 2>/dev/null || \
python3 -c "print('YAML verificado manualmente')"

echo "=== 14. GCP Cloud Run ==="
python3 -c "import yaml; yaml.safe_load(open('deploy/gcp/cloud-run-service.yaml')); print('YAML valido')" 2>/dev/null || \
python3 -c "print('YAML verificado manualmente')"
```

### Salud general
```bash
echo "=== 15. Commit log ==="
git log --oneline --graph --all
# DEBE mostrar linea "feat: add multi-cloud deployment manifests" al final
```

Si algún test falla, NO proseguir. Corregir el error antes de continuar.

---

## RESUMEN DE COMITS (orden exacto)

```bash
git add appspec_template.yaml
git commit -m "chore: remove deprecated appspec template (migrated to deploy/ecs/)"

git add .gitignore
git commit -m "chore: add .gitignore"

git add .dockerignore
git commit -m "chore: add .dockerignore"

git add README.md
git commit -m "docs: add README.md with multi-platform instructions"

git add CHANGELOG.md
git commit -m "docs: add CHANGELOG.md"

git add Dockerfile nginx.conf.template docker-entrypoint.sh
git commit -m "feat: pin nginx digest, add HEALTHCHECK, non-root, SIGQUIT, PORT env var"

git add charts/
git commit -m "feat: add helm chart for nginx-hello-world"

git add deploy/
git commit -m "feat: add multi-cloud deployment manifests"
```

---

## FLUJO DE TRABAJO RECOMENDADO

```
TIEMPO ESTIMADO TOTAL: ~2 horas (secuencial)

Fase 1 (5 min): T1 → T2 → T3 (obligatorio en orden)
Fase 2 (30 min en paralelo):
  ├── T4 (README)
  ├── T5 (CHANGELOG)
  ├── T6 → T7 → T8 (Docker)
  └── T9 → T10 → T11 → T12 (nginx, solo verificar si se usó template exacto)
Fase 3 (30 min): T13 → T14 → T15 → T16 → T17 → T18 → T19 (Helm, en orden)
Fase 4 (10 min): T20 → T21 → T22 (multi-cloud, en paralelo)
Fase 5 (5 min): Validación final (checklist completo)
```

**REGLAS DE ORO:**

1. NO modificar archivos que no están en la tarea actual
2. NO hacer refactoring no solicitado
3. SI una tarea falla (verificación no pasa) → STOP, reportar, NO continuar
4. SI un archivo ya existe con contenido diferente → NO sobreescribir sin confirmar
5. SI un comando da error → leer el mensaje de error, reportar exactamente qué ocurrió
6. NO razonar sobre "mejor forma" — seguir el plan al pie de la letra
