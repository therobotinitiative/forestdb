#!/bin/sh

shopt -s nullglob

createdb() {
    DATABASE_NAME=$1
    SECRET_FILE="/run/secrets/${DATABASE_NAME}.secret"

    if [ -f "$SECRET_FILE" ]; then
        echo "Found $SECRET_FILE. Creating database and restricted user $DATABASE_NAME..."
        
        DATABASE_PASSWORD=$(cat "$SECRET_FILE" | tr -d '\r\n')

        psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<EOSQL
            CREATE DATABASE $DATABASE_NAME;
            CREATE USER $DATABASE_NAME WITH PASSWORD '$DATABASE_PASSWORD';

            REVOKE ALL ON DATABASE $DATABASE_NAME FROM PUBLIC;
            GRANT CONNECT ON DATABASE $DATABASE_NAME TO $DATABASE_NAME;

            \c $DATABASE_NAME

            -- Revoke public access to the public schema $DATABASE_NAME
            REVOKE ALL ON SCHEMA public FROM PUBLIC;

            -- Grant user '$DATABASE_NAME' permissions on the public schema
            GRANT USAGE, CREATE ON SCHEMA public TO $DATABASE_NAME;
            
            -- Ensure future tables created by 'bunnygree' remain owned/accessible by 'bunnygree'
            ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO $DATABASE_NAME;
            ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO $DATABASE_NAME;
EOSQL

        echo "User and database '$DATABASE_NAME' created successfully."
    else
        echo "Secret file $SECRET_FILE not found. Skipping '$DATABASE_NAME' setup."
    fi
}

secret_files=( /run/secrets/*.secret )

# Check if any files were found
if [ ${#secret_files[@]} -eq 0 ]; then
  echo "No .secret files found."
  exit 0
fi

echo "Found ${#secret_files[@]} secret file(s):"

# Iterate through the array
for file in "${secret_files[@]}"; do
  echo "----------------------------------------"
  filename=$(basename "$file" .secret)
  echo "Processing file: $filename"

  # Create  databases and users
  createdb "$filename"
  echo "----------------------------------------"
done