# PostgreSQL 16 companion for the Svix Railway template.
#
# Constants are baked as ENV because Railway's `templates create`
# only carries ${{...}} expressions into template defaults — literals
# would land on the deploy form as required fields. The only variable
# on this service is POSTGRES_PASSWORD (${{secret(32)}}), which the
# svix service references as ${{postgres.POSTGRES_PASSWORD}}.
#
# PGDATA is a SUBDIR of the mount because initdb refuses a volume
# mount point directly (it contains lost+found). Digest reused from
# the proven HedgeDoc/Huginn/Etherpad/NodeBB/SolidInvoice companion
# (postgres:16).
FROM docker.io/library/postgres@sha256:ca0bd484cb98bf4b24eb1010e73fb3fcbd6714d240fbc1a10eea5b7dbecb641d

ENV PGDATA=/var/lib/postgresql/data/pgdata \
    POSTGRES_USER=svix \
    POSTGRES_DB=svix

LABEL org.opencontainers.image.source="https://github.com/INAPP-Mobile/svix"
