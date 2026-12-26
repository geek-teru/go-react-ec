FROM postgres:17

COPY --chmod=755 init.sh /docker-entrypoint-initdb.d/10-init.sh
COPY initdb/sql/init.sql /docker-entrypoint-initdb.d/sql/init.sql