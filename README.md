# Svix

Svix is the open-source webhooks service: your app makes one API
call, and Svix delivers signed webhooks to your customers'
endpoints with automatic retries, delivery attempts, and replay —
self-hosted, so event payloads never leave your infrastructure.

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/svix-1?utm_campaign=svix)

![Svix API docs](assets/docs.png)

*Built-in API reference served by your deployment at `/docs`
(captured from a template install).*

## Deploy and Host

Three services, zero fields to fill in. Secrets are generated at
deploy and migrations run automatically on first boot. Svix is
API-first — there is no login page and no setup wizard. After the
deploy is green, mint your API token (below) and start sending.

What gets deployed:

- **svix** — official upstream image v1.107.1, pinned by digest;
  public domain, healthcheck `GET /api/v1/health`, API docs at
  `/docs`
- **postgres** — PostgreSQL 16 companion with its own volume;
  applications, endpoints, messages, and delivery attempts live
  here; private networking only, no public domain
- **redis** — Redis 7 companion with AOF persistence and its own
  volume; delivery queue + cache; private networking only, never
  attach a public domain or TCP proxy to it

## Get your API token

Svix authenticates with a JWT signed by `SVIX_JWT_SECRET`. The
template generates that secret at deploy — read it from the
**svix** service's **Variables** tab in Railway, then mint a
token locally (Python 3, standard library only):

```python
import base64, hashlib, hmac, json, time

secret = "PASTE_SVIX_JWT_SECRET_HERE"
b64 = lambda b: base64.urlsafe_b64encode(b).rstrip(b"=").decode()
now = int(time.time())
header = b64(json.dumps({"alg": "HS256", "typ": "JWT"}).encode())
payload = b64(json.dumps({
    "iat": now, "nbf": now, "exp": now + 10 * 365 * 24 * 3600,
    "iss": "svix-server", "sub": "org_23rb8YdGqMT0qIzpgGwdXfHirMu",
}).encode())
sig = b64(hmac.new(secret.encode(), f"{header}.{payload}".encode(),
                   hashlib.sha256).digest())
print(f"{header}.{payload}.{sig}")
```

Use the printed token as a Bearer token:

```bash
export SVIX_URL="https://YOUR-DOMAIN.up.railway.app"
export SVIX_TOKEN="the-token-you-minted"

# Create an application
curl -X POST "$SVIX_URL/api/v1/app" \
  -H "Authorization: Bearer $SVIX_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"name": "My App"}'

# Add an endpoint, then send a message — see /docs on your
# deployment for the full API reference, or use an official
# Svix client library (Python, JS, Go, Rust, Java, Ruby, PHP, C#)
# pointed at $SVIX_URL with $SVIX_TOKEN.
```

Keep the token secret: it is full admin access to your Svix
instance. Rotating `SVIX_JWT_SECRET` invalidates all tokens.

## Why Deploy

- **Deliverability handled** — signed payloads, exponential
  retry schedule, endpoint auto-disable after sustained failure,
  and full delivery-attempt history with replay.
- **Own your event data** — payloads and customer endpoints stay
  in your Postgres volume, not a SaaS account.
- **Customer-facing portal ready** — app-portal magic links let
  your customers manage their own endpoints.
- **Official client libraries** — point any Svix SDK at your
  Railway domain with your token; no code changes vs the hosted
  service.
- **Pinned and verified** — digest-pinned images, e2e-tested on
  the real one-click path (token mint, create application +
  endpoint, send message, read back the delivery attempt).

## Common Use Cases

- **SaaS webhooks** — send `user.created`, `invoice.paid`, and
  friends to customer endpoints without building retry logic.
- **Internal event fan-out** — one publish, many internal
  subscribers, with attempt history when something breaks.
- **SaaS exit** — replace hosted Svix (or a home-grown webhook
  sender) with the same API on infrastructure you control.

## Configuration

The deploy form asks for nothing. Everything below is generated
or auto-wired; optional variables can be added on the svix
service after deploy.

| Variable | Value | Notes |
| --- | --- | --- |
| `SVIX_JWT_SECRET` | `${{secret(48)}}` | Signs API tokens. Generated once — read it from the svix Variables tab and mint a token (above). Rotating it invalidates all tokens. |
| `SVIX_MAIN_SECRET` | `${{secret(48)}}` | Encryption secret for sensitive data (endpoint secrets). Generated once; do not change after first deploy. |
| `PG_HOST` | `${{postgres.RAILWAY_PRIVATE_DOMAIN}}` | PostgreSQL companion host, auto-wired over private networking. |
| `PG_PASSWORD` | `${{postgres.POSTGRES_PASSWORD}}` | PostgreSQL password, auto-wired from the companion service. |
| `REDIS_HOST` | `${{redis.RAILWAY_PRIVATE_DOMAIN}}` | Redis companion host, auto-wired over private networking. |
| `SVIX_ENDPOINT_HTTPS_ONLY` | optional | Set `true` to only allow https endpoints. Default allows http too. |
| `SVIX_WHITELIST_SUBNETS` | optional | CIDR list allowed as dispatch targets despite private IPs (SSRF risk; internal use only). |
| `SVIX_LOG_LEVEL` | optional | `info` (default), `debug`, or `trace`. |

Baked into the image/entrypoint: `SVIX_QUEUE_TYPE=redis`,
`SVIX_CACHE_TYPE=redis`, `SVIX_ENVIRONMENT=prod`, database
name/user `svix`. Derived at boot: `SVIX_LISTEN_ADDRESS` from
`$PORT`, `SVIX_DB_DSN` / `SVIX_REDIS_DSN` from the companion
references.

Upstream: [svix/svix-webhooks](https://github.com/svix/svix-webhooks)
(MIT), server v1.107.1.
