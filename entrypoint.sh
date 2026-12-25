#!/bin/sh
# Svix Railway entrypoint.
#
# 1. Map Railway's injected $PORT onto SVIX_LISTEN_ADDRESS (the
#    server's own listen knob; default 0.0.0.0:8071).
# 2. Build the Postgres and Redis DSNs from the auto-wired
#    companion references (PG_HOST / PG_PASSWORD / REDIS_HOST).
#    The companions are private-network only, so Redis needs no
#    password.
# 3. WAIT_FOR=true makes upstream's launch script pass
#    --wait-for, so first boot waits for the companions instead
#    of crash-looping while Postgres initializes. Migrations run
#    automatically on boot (upstream default).
set -u

export SVIX_LISTEN_ADDRESS="0.0.0.0:${PORT:-8071}"
export SVIX_DB_DSN="postgresql://svix:${PG_PASSWORD}@${PG_HOST:-postgres}:5432/svix"
export SVIX_REDIS_DSN="redis://${REDIS_HOST:-redis}:6379"
export WAIT_FOR=true

exec /usr/local/bin/launch-svix-server
