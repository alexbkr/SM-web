#!/usr/bin/env bash
set -euo pipefail

ARCH="${1:-amd64}"
case "$ARCH" in
    amd64|arm64) ;;
    *)
        echo "Usage: $0 [amd64|arm64]" >&2
        exit 1
        ;;
esac

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVER_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DIST_DIR="$SERVER_DIR/dist"
BIN_NAME="messenger-server-linux-$ARCH"

mkdir -p "$DIST_DIR"
rm -f "$DIST_DIR/$BIN_NAME" "$DIST_DIR/$BIN_NAME.sha256"

echo "==> Building $BIN_NAME (ubuntu:24.04, linux/$ARCH)..."
docker buildx build \
    --platform "linux/$ARCH" \
    --target export \
    --output "type=local,dest=$DIST_DIR" \
    -f "$SERVER_DIR/Dockerfile" \
    "$SERVER_DIR"

if [[ ! -f "$DIST_DIR/messenger-server" ]]; then
    echo "Build finished but binary was not extracted." >&2
    exit 1
fi

mv "$DIST_DIR/messenger-server" "$DIST_DIR/$BIN_NAME"

(
    cd "$DIST_DIR"
    shasum -a 256 "$BIN_NAME" > "$BIN_NAME.sha256"
)

echo "==> Done:"
file "$DIST_DIR/$BIN_NAME"
cat "$DIST_DIR/$BIN_NAME.sha256"
