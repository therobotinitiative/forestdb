#!/bin/bash

echo "[*] Create db with user"

read -p "[*] Container name: " CONTAINER_NAME
read -p "[*] Database name: " dbname
read -p "[*] Database user: " dbuser
read -p "[*] Password file: " pwdfile

# Check if the container is running using docker ps filter
if [ $(docker ps -q -f name="^/${CONTAINER_NAME}$" -f status=running | wc -l) -gt 0 ]; then
    echo "[*] Container '$CONTAINER_NAME' is running."
else
    echo "[!] Container '$CONTAINER_NAME' is NOT running."
    exit 1
fi

if [ ! -f "$pwdfile" ]; then
    echo "[!] Password file not found on host"
    exit 1
fi

# Read password from host file into host variable
dbpassword=$(cat "$pwdfile")

if [ -z "$dbpassword" ]; then
    echo "[!] Password file is empty"
    exit 1
fi

echo "[*] Fetching container superuser configuration..."
PGUSER=$(docker exec "$CONTAINER_NAME" printenv POSTGRES_USER)
PGDATABASE=$(docker exec "$CONTAINER_NAME" printenv POSTGRES_DB)

PGUSER=${PGUSER:-postgres}
PGDATABASE=${PGDATABASE:-postgres}

echo "[*] Connecting as '$PGUSER' to database '$PGDATABASE' inside '$CONTAINER_NAME'..."

docker exec -i "$CONTAINER_NAME" psql -U "$PGUSER" -d "$PGDATABASE" -v ON_ERROR_STOP=1 << EOF
DO \$\$
BEGIN
   IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = '$dbuser') THEN
      EXECUTE format('CREATE USER %I WITH PASSWORD %L', '$dbuser', '$dbpassword');
   END IF;
END
\$\$;

CREATE DATABASE "$dbname" OWNER "$dbuser";
EOF

if [ $? -eq 0 ]; then
    echo "[*] Database '$dbname' created successfully"
    echo "[*] User '$dbuser' for '$dbname' created successfully"
else
    echo "[!] Failed to create database or user"
    exit 1
fi