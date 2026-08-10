#!/bin/sh
CURRENT_DIR="$(cd -- "$(dirname -- "$0")" && pwd)"

MASTER_USER_PASSWORDFILE="pg_master_password"

IMAGE_NAME="forestdb"
IMAGE_NAME_FILE="image.name"
HOST_PORT=5050
HOST_PORT_FILE="host.port"
NETWORK_NAME="forestnetwork"
NETWORK_FILE="network.name"
CONTAINER_NAME="forestdb"
CONTAINER_NAME_FILE="container.name"
VERSION_NAME="0.0.1"
VERSION_NAME_FILE="VERSION"

DB_DATA_FOLDER_FILE="storage.dir"

DOCKER_ACTION=""

require_file() {
    if [ ! -f "$CURRENT_DIR/$1" ]; then
        echo "Required file $1 not found, exiting..."
        exit 0
    fi
}

overwrite_file() {
    file_path="$CURRENT_DIR/$1"
    var_name="$2"

    if [ ! -f "$file_path" ]; then
        echo "$1 not found, keeping default value"
    else
        eval "$var_name=\$(cat \"\$file_path\")"
    fi
}

verify_run() {
    require_file "$MASTER_USER_PASSWORDFILE"

    overwrite_file "$HOST_PORT_FILE" HOST_PORT
    overwrite_file "$IMAGE_NAME_FILE" IMAGE_NAME
    overwrite_file "$NETWORK_FILE" NETWORK_NAME
    overwrite_file "$CONTAINER_NAME_FILE" CONTAINER_NAME
    overwrite_file "$VERSION_NAME_FILE" VERSION_NAME
}

run_compose() {
    # Generate an override compose file on the fly for optional mounts
    OVERRIDE_FILE="$CURRENT_DIR/docker-compose.override.yml"
    
    # Start clean
    rm -f "$OVERRIDE_FILE"

    if [ -f "$CURRENT_DIR/$DB_DATA_FOLDER_FILE" ]; then
        data_dir=$(cat "$CURRENT_DIR/$DB_DATA_FOLDER_FILE")
        if [ -n "$data_dir" ]; then
            echo "Using database data folder: $data_dir"
            cat <<EOF > "$OVERRIDE_FILE"
services:
  forestdb:
    volumes:
      - $data_dir:/var/lib/postgresql
EOF
        fi
    fi

    echo "Starting Docker Compose ($CONTAINER_NAME on port $HOST_PORT)..."

    # Pass all variables as inline environment variables to docker compose
    CONTAINER_NAME="$CONTAINER_NAME" \
    IMAGE_NAME="$IMAGE_NAME" \
    VERSION_NAME="$VERSION_NAME" \
    HOST_PORT="$HOST_PORT" \
    NETWORK_NAME="$NETWORK_NAME" \
    MASTER_USER_PASSWORDFILE="$MASTER_USER_PASSWORDFILE" \
    docker compose $DOCKER_ACTION
}

usage() {
    echo "Options:"
    echo "  -d, --down: Bring down the container"
    echo "  -u, --up:   Bring up the container"
    echo "  -h, --help: This help"
    exit 0
}

if [ "$1" = "--help" ]; then
    usage
fi

# Parse command-line flags
while [ $# -gt 0 ]; do
  case "$1" in
    -v|--volumes)
      REMOVE_VOLUMES="--volumes"
      shift
      ;;
    --down|-d)
        DOCKER_ACTION="down --remove-orphans"
      shift
      ;;
    --up|-u)
        DOCKER_ACTION="up -d --build"
      shift
      ;;
    -h|--help)
      usage
      ;;
    *)
      echo "Unknown option: $1"
      usage
      ;;
  esac
done

verify_run
run_compose