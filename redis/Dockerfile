# Redis 7 companion for the Svix Railway template.
#
# Redis holds Svix's delivery queue and cache — queued webhook
# deliveries are state, not cache, so AOF persistence is on
# (upstream compose shape: --save 60 500 --appendonly yes) and
# /data is a Railway volume. Eviction stays at the default
# noeviction, as upstream requires.
#
# No password, matching upstream compose: this service gets no
# public domain and is reachable only over the project's private
# network. Never attach a public domain or TCP proxy to it.
#
# Pin: digest of `redis:7-alpine`, digest-only FROM for the
# Railpack reason in the root Dockerfile. The stock entrypoint
# starts as root, chowns the data dir, and drops to the redis
# user via gosu, so Railway's root-owned volume works.
FROM docker.io/library/redis@sha256:7f7d30b7fdd09467bac58198a1f166dd69789d348d4fe859cccb20e0cf287fbe

LABEL org.opencontainers.image.source="https://github.com/INAPP-Mobile/svix"

EXPOSE 6379

CMD ["redis-server", "--appendonly", "yes", "--appendfsync", "everysec", "--save", "60", "500", "--protected-mode", "no"]
