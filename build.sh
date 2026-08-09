#!/bin/sh
CURRENT_DIR="$(cd -- "$(dirname -- "$0")" && pwd)"

IMAGE_NAME="forestdb"
IMAGE_NAME_FILE="image.name"

if [ -f "$CURRENT_DIR/VERSION" ]; then
    VERSION=$(cat $CURRENT_DIR/VERSION)
    echo "Found version file: $VERSION"
fi

if [ -f "$CURRENT_DIR/$IMAGE_NAME_FILE" ]; then
    $IMAGE_NAME=$(cat $CURRENT_DIR/$IMAGE_NAME_FILE)
    echo "Found $IMAGE_NAME_FILE"
fi

docker build -t ${IMAGE_NAME}:${VERSION} .