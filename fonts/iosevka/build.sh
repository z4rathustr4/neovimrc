#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

BUILD_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/iosevka"
REPO="https://github.com/be5invis/Iosevka.git"
REF="v33.2.2"

if [[ ! -d "$BUILD_DIR/.git" ]]; then
    git clone \
        --depth 1 \
        --branch "$REF" \
        --single-branch \
        "$REPO" "$BUILD_DIR"
fi

cp "$SCRIPT_DIR/private-build-plans.toml" \
   "$BUILD_DIR/private-build-plans.toml"

cd "$BUILD_DIR"

npm ci
npm run build -- ttf::IosevkaAxiom

FONT_DEST="${XDG_DATA_HOME:-$HOME/.local/share}/fonts/IosevkaAxiom"

mkdir -p "$FONT_DEST"
cp dist/IosevkaAxiom/TTF/*.ttf "$FONT_DEST/"

fc-cache -f "$FONT_DEST"

echo "Iosevka Axiom installed."
