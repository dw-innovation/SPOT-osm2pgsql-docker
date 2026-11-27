# osm2pgsql 2.x from Debian 13 (trixie). Base image and package version are pinned; change both
# together (the package version must exist in that Debian release: apt-cache policy osm2pgsql).
FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0

ARG OSM2PGSQL_VERSION=2.1.1+ds-1
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends osm2pgsql=${OSM2PGSQL_VERSION} postgresql-client && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# The import script, its allow list and the SQL to run after the import. Mount a folder over
# /data to use another script or list, or to give the extract (the default PBF_PATH).
COPY data/filter.lua data/allowed_tags.txt /data/
COPY sql/planet.sql /sql/planet.sql
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

# Settings of the default command (see docker-entrypoint.sh). There is no default password:
# pass PGPASSWORD at run time.
ENV PBF_PATH=/data/data.osm.pbf \
    LUA_SCRIPT_PATH=/data/filter.lua \
    PLANET_SQL=/sql/planet.sql \
    OSM2PGSQL_PROCESSES=1 \
    PGHOST=host.docker.internal \
    PGPORT=5432 \
    PGUSER=postgres \
    PGDATABASE=osm_db

ENTRYPOINT ["docker-entrypoint.sh"]
