#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PROJECT_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)

if [ "$#" -ne 1 ]; then
    printf 'Usage : %s CHEMIN_DE_SORTIE.deb\n' "$0" >&2
    exit 2
fi

STAGING_DIR=$(mktemp -d)
trap 'rm -rf "$STAGING_DIR"' EXIT

mkdir -p \
    "$STAGING_DIR/DEBIAN" \
    "$STAGING_DIR/usr/bin" \
    "$STAGING_DIR/usr/share/flight-init/template"

cp "$SCRIPT_DIR/deb/DEBIAN/control" "$STAGING_DIR/DEBIAN/control"
cp "$SCRIPT_DIR/deb/usr/bin/flight-init" "$STAGING_DIR/usr/bin/flight-init"

tar -C "$PROJECT_ROOT" \
    --exclude='app/log' \
    -cf "$STAGING_DIR/template.tar" \
    app public .env.example .gitignore README.md SECURITY.md \
    composer.json phpstan.neon.dist
tar -xf "$STAGING_DIR/template.tar" \
    -C "$STAGING_DIR/usr/share/flight-init/template"
mkdir -p "$STAGING_DIR/usr/share/flight-init/template/app/log"
cp "$PROJECT_ROOT/app/log/.gitkeep" \
    "$STAGING_DIR/usr/share/flight-init/template/app/log/.gitkeep"

dpkg-deb --build --root-owner-group "$STAGING_DIR" "$1"
