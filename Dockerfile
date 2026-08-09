FROM postgres:18.4-alpine3.24
ENV POSTGRES_USER=forestkeeper
ENV POSTGRES_DB=forestmoon
ENV POSTGRES_PASSWORD_FILE=/run/secrets/pg_master_password
WORKDIR /app
COPY secrets/*.secret /run/secrets/
# entrypoint files
COPY createalldb.sh /docker-entrypoint-initdb.d/