# Deploy and Host

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/svix-1?utm_campaign=svix)

![Svix API docs](https://raw.githubusercontent.com/INAPP-Mobile/svix/main/assets/docs.png)

Svix is the open-source webhooks service (MIT) — your app makes one API call and Svix delivers signed webhooks to your customers' endpoints with automatic retries, delivery attempts, and replay. One click deploys the server with PostgreSQL and Redis companions, generated secrets, and nothing to type on the deploy form.

## About Hosting

This template wraps the official upstream images, pinned by digest: `svix/svix-server` v1.107.1 (a single Rust binary), PostgreSQL 16, and Redis 7, wired over Railway private networking. Migrations run automatically on first boot.

What gets deployed:

- **svix** — API server + delivery worker, public domain, healthcheck `GET /api/v1/health`, built-in API reference at `/docs`
- **postgres** — applications, endpoints, messages, and delivery attempts, with its own volume; private networking only, no public domain
- **redis** — delivery queue + cache with AOF persistence and its own volume; private networking only, no public domain
- **Zero-field deploy form** — `SVIX_JWT_SECRET` and `SVIX_MAIN_SECRET` are generated 48-character secrets; companion wiring is automatic

Svix is API-first: there is no login page and no setup wizard. After deploying, read `SVIX_JWT_SECRET` from the svix service's Variables tab and mint a Bearer token with the short Python snippet in the repo README ("Get your API token"), then point any official Svix client library at your Railway domain. Keep the token secret — it is full admin access.

## Why Deploy

- **Deliverability handled** — signed payloads, exponential retries, endpoint auto-disable after sustained failure, attempt history with replay.
- **Own your event data** — payloads and customer endpoints stay in your Postgres volume, not a SaaS account.
- **Official client libraries** — Python, JS, Go, Rust, Java, Ruby, PHP, and C# SDKs work unchanged against your domain.
- **Pinned and verified** — digest-pinned images, e2e-tested on the real one-click path (mint token, create application + endpoint, send message, read back the delivery attempt).

## Common Use Cases

- **SaaS webhooks** — send `user.created`, `invoice.paid`, and friends without building retry logic.
- **Internal event fan-out** — one publish, many subscribers, with attempt history when something breaks.
- **SaaS exit** — replace hosted Svix or a home-grown sender with the same API on infrastructure you control.

## Dependencies for

| Setting | Value |
| --- | --- |
| Runtime | Single Rust binary (svix-server) + PostgreSQL 16 + Redis 7 |
| Plan | Hobby or above; three small services, two volumes |
| Port | Railway's injected `$PORT`, mapped to `SVIX_LISTEN_ADDRESS` by the entrypoint |
| Persistence | postgres volume (all webhook data); redis volume (queue + cache, AOF) |
| Healthcheck | `GET /api/v1/health` (unauthenticated; checks database, queue, cache) |
| Upstream | `svix/svix-webhooks` server v1.107.1, MIT |

| Variable | Value | Notes |
| --- | --- | --- |
| `SVIX_JWT_SECRET` | `${{secret(48)}}` | Signs API tokens. Generated once — read it from the svix Variables tab and mint a token per the README. Rotating it invalidates all tokens. |
| `SVIX_MAIN_SECRET` | `${{secret(48)}}` | Encryption secret for endpoint secrets. Generated once; do not change after first deploy. |
| `PG_HOST` | `${{postgres.RAILWAY_PRIVATE_DOMAIN}}` | PostgreSQL companion host, auto-wired over private networking. |
| `PG_PASSWORD` | `${{postgres.POSTGRES_PASSWORD}}` | PostgreSQL password, auto-wired from the companion service. |
| `REDIS_HOST` | `${{redis.RAILWAY_PRIVATE_DOMAIN}}` | Redis companion host, auto-wired over private networking. |
| `SVIX_ENDPOINT_HTTPS_ONLY` | optional | Set `true` to only allow https endpoints. |
| `SVIX_WHITELIST_SUBNETS` | optional | CIDR list allowed as dispatch targets despite private IPs (SSRF risk). |
| `SVIX_LOG_LEVEL` | optional | `info` (default), `debug`, or `trace`. |

Baked into the image/entrypoint: `SVIX_QUEUE_TYPE=redis`, `SVIX_CACHE_TYPE=redis`, `SVIX_ENVIRONMENT=prod`, database name/user `svix`. Derived at boot: `SVIX_LISTEN_ADDRESS` from `$PORT`, `SVIX_DB_DSN` / `SVIX_REDIS_DSN` from the companion references.

### Deployment Dependencies

- Three Railway services (svix + postgres + redis); postgres and redis each carry a volume.
- A public domain for svix (Railway provides one) — your app and the SDKs call the API over HTTPS.
- The postgres and redis services must stay private-only: never attach a public domain or TCP proxy to them.
