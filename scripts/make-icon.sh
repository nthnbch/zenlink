#!/bin/sh
# Regenerates Resources/AppIcon.icns with the Dominium design system icon engine
# (white UnifrakturCook "Z" on black). Needs a checkout of dominium_design-system next to this repo.
set -eu
DS="${DS:-$(dirname "$0")/../../dominium_design-system}"
OUT="$(mktemp -d)"
node "$DS/scripts/make-icon.mjs" Z --variant dark --out "$OUT"
cp "$OUT/macos/AppIcon.icns" "$(dirname "$0")/../Resources/AppIcon.icns"
rm -rf "$OUT"
echo "Resources/AppIcon.icns updated"
