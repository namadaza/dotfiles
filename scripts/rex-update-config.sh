#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_FILE="$SCRIPT_DIR/../rex/init.lua"
DEST_DIR="$HOME/.config/rex"

mkdir -p "$DEST_DIR"
cp -f "$SOURCE_FILE" "$DEST_DIR/init.lua"

echo "Rex configuration copied to $DEST_DIR/init.lua"
echo "Choose Reload Config in Rex to apply the changes."
