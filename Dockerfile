# osm2pgsql 2.x from Debian 13 (trixie). Base image and package version are pinned; change both
# together (the package version must exist in that Debian release: apt-cache policy osm2pgsql).
FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0

ARG OSM2PGSQL_VERSION=2.1.1+ds-1
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends osm2pgsql=${OSM2PGSQL_VERSION} && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

ENV PBF_PATH=/data/data.osm.pbf
ENV LUA_SCRIPT_PATH=/data/filter.lua
ENV PGHOST=host.docker.internal
ENV PGUSER=postgres
ENV PGPASSWORD=password
ENV PGDATABASE=osm_db

ENTRYPOINT ["osm2pgsql"]
CMD ["-H", "$PGHOST", "-U", "$PGUSER", "-d", "$PGDATABASE", "--number-processes", "1", "-O", "flex", "$PBF_PATH", "-S", "$LUA_SCRIPT_PATH"]
