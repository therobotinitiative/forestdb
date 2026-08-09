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
        # Read the file content into the variable named by $var_name
        eval "$var_name=\$(cat \"\$file_path\")"
    fi
}

verify_run() {
    require_file $MASTER_USER_PASSWORDFILE

    overwrite_file $HOST_PORT_FILE HOST_PORT
    overwrite_file $IMAGE_NAME_FILE IMAGE_NAME
    overwrite_file $NETWORK_FILE NETWORK_NAME
    overwrite_file $CONTAINER_NAME_FILE CONTAINER_NAME
    overwrite_file $VERSION_NAME_FILE VERSION_NAME
}

#    -v /var/lib/dockerapp/forestdb:/var/lib/postgresql \
#    -v ./bunnygree.secret:/run/secrets/bunnygree.secret:ro \

run_container() {
    docker run -d \
    --name $CONTAINER_NAME \
    --network $NETWORK_NAME \
    -p $HOST_PORT:5432 \
    -v ./$MASTER_USER_PASSWORDFILE:/run/secrets/$MASTER_USER_PASSWORDFILE:ro \
    $IMAGE_NAME:$VERSION_NAME
}

usage() {
    echo "RTFM!"
    exit 0
}

if [ $# -lt 1 ]; then
    echo "try help"
    exit 0
fi

if [ $1 = "--help" ]; then
    usage
fi

verify_run
run_container