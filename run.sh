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

run_container() {
    mount_opt=""
    if [ -f "$CURRENT_DIR/$DB_DATA_FOLDER_FILE" ]; then
        data_dir=$(cat "$CURRENT_DIR/$DB_DATA_FOLDER_FILE")
        
        # Check if $data_dir is not empty (non-zero length)
        if [ -n "$data_dir" ]; then
            echo "Using database data folder: $data_dir"
            mount_opt="-v $data_dir:/var/lib/postgresql"
        fi
    fi
    docker run -d \
    --name $CONTAINER_NAME \
    --network $NETWORK_NAME \
    --restart unless-stopped \
    -p $HOST_PORT:5432 \
    -v ./$MASTER_USER_PASSWORDFILE:/run/secrets/$MASTER_USER_PASSWORDFILE:ro \
    $mount_opt \
    $IMAGE_NAME:$VERSION_NAME
}

usage() {
    echo "RTFM!"
    exit 0
}

if [ $1 = "--help" ]; then
    usage
fi

verify_run
run_container