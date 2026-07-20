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
- `nginx.conf` converted to `nginx.conf.template` with `${PORT}` placeholder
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
