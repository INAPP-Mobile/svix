# Svix — Railway wrapper
#
# Upstream: svix/svix-webhooks (MIT), 3.5k+ GitHub stars.
# Webhooks-as-a-service you run yourself: applications, endpoints,
# signed deliveries with automatic retries, delivery attempts and
# replay — one API call from your app, Svix handles deliverability.
#
# Pin: digest of upstream's official `svix/svix-server:v1.107.1`
# image. Digest-only FROM (no tag): Railpack fails to detect a
# Dockerfile whose FROM carries both a tag and a digest, so the
# digest-only form is required for redeploys to keep building
# (proven 2026-11-05, TimeTagger).
#
# Why this wrapper exists:
# - The server listens on 0.0.0.0:8071 by default
#   (SVIX_LISTEN_ADDRESS). The entrypoint maps Railway's injected
#   $PORT onto it — never hardcode PORT.
# - State lives in the companions: PostgreSQL (applications,
#   endpoints, messages, attempts) and Redis (delivery queue +
#   cache, AOF persistence). The svix service itself is stateless
#   and needs no volume.
# - Migrations run automatically on boot (upstream launch script,
#   --run-migrations) and WAIT_FOR makes first boot wait for the
#   companions instead of crash-looping.
# - Auth is a JWT signed with SVIX_JWT_SECRET (generated at
#   deploy). There is no login UI and no setup wizard: read the
#   secret from this service's Variables tab and mint a token —
#   see "Get your API token" in the README.
#
# Healthcheck is "/api/v1/health" — unauthenticated, checks
# database, queue, and cache. The root path redirects to the
# built-in API docs at /docs. No Docker HEALTHCHECK: Railway's
# external healthcheckPath is the probe.
#
# Memory: a single Rust binary plus small Postgres/Redis
# companions. Hobby plan or above.

# svix/svix-server:v1.107.1
FROM svix/svix-server@sha256:3152449cb69c5dd184b3e2f4fd7ac8e03f74ad39fc6f1e8bd4983563a5d56070

LABEL org.opencontainers.image.source="https://github.com/INAPP-Mobile/svix"

# Baked defaults (literals would land on the deploy form as
# required fields; only ${{...}} expressions carry into template
# defaults). Queue and cache both on the Redis companion.
ENV SVIX_QUEUE_TYPE=redis \
    SVIX_CACHE_TYPE=redis \
    SVIX_ENVIRONMENT=prod

COPY --chmod=755 entrypoint.sh /railway-entrypoint.sh

EXPOSE 8071

ENTRYPOINT ["/railway-entrypoint.sh"]
