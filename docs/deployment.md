# Deployment with Docker

The Compose stack runs six services: **db** (PostgreSQL 16), **redis** (job queue and shared
rate limits, append-only so queued jobs survive restarts), **migrate** (applies migrations
once and exits), **api** (FastAPI, two workers), **worker** (Celery) and **web** (nginx serving
the built frontend and proxying `/api`). The API and worker start only after migrations
succeed. The containers run as unprivileged users.

## First start

```bash
cp .env.example .env
```

In `.env`, set real values for:

| Variable | How to generate |
|----------|-----------------|
| `JWT_SECRET_KEY` | `python -c "import secrets; print(secrets.token_urlsafe(64))"` |
| `ENCRYPTION_KEYS` | `python -c "import os,base64; print('k1:' + base64.b64encode(os.urandom(32)).decode())"` |
| `POSTGRES_PASSWORD` | `python -c "import secrets; print(secrets.token_hex(24))"` (letters and digits only) |

Compose sets `ENVIRONMENT=production`, `COOKIE_SECURE=true`, the database URL, Redis URLs and
the storage path itself; the SQLite values in `.env` are ignored by the containers.

```bash
docker compose up -d --build
docker compose exec api python -m app.cli create-admin --email admin@your-institution.edu --name "System Admin"
```

Open <http://localhost:8080> (change with `HTTP_PORT`). Browsers accept secure cookies on
`localhost`, so sign-in works there without HTTPS.

## HTTPS and real deployments

Serve the app over HTTPS before real use: put a TLS-terminating reverse proxy or load balancer
(Caddy, Traefik, a cloud load balancer) in front of the `web` service. Then:

- Let the proxy send HSTS for the app pages (the API already sends it).
- The `web` container overwrites `X-Forwarded-For` with the address it sees. Behind another
  proxy that address is the proxy's, so all users would share one rate limit. Enable nginx's
  realip module in `frontend/docker/nginx.conf` with your proxy's address:
  `set_real_ip_from 10.0.0.0/8; real_ip_header X-Forwarded-For;`
- Keep the `api` service unpublished; only `web` should be reachable.

## Operations

- **Upgrades**: `git pull && docker compose up -d --build`. The `migrate` job applies new
  migrations before the new API starts.
- **Scaling**: raise `API_WORKERS` and `WORKER_CONCURRENCY`, or run more worker containers
  (`docker compose up -d --scale worker=3`). Rate limits stay correct because they live in Redis.
- **Backups**: the database (`docker compose exec db pg_dump -U gradepilot gradepilot > backup.sql`)
  and the `storage` volume (answer scripts and question papers) must be backed up together.
  Keep `ENCRYPTION_KEYS` safe as well: without it, stored provider keys cannot be decrypted.
- **Key rotation**: for `ENCRYPTION_KEYS`, put a new key first and keep the old ones after it
  (`k2:...,k1:...`). Changing `JWT_SECRET_KEY` signs everyone out.
- **Logs**: `docker compose logs -f api worker`. Logs never contain passwords, API keys or
  student answers.
- **Similarity model**: the worker downloads all-MiniLM-L6-v2 (~90 MB) on first use into the
  `model-cache` volume. Set `SIMILARITY_ENABLED=false` on servers without internet access.
