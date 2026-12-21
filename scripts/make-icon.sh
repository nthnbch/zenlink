#!/bin/sh
# Regenerates Resources/AppIcon.icns with the Dominium design system icon engine
# (white UnifrakturCook lowercase "z" on black). Needs a checkout of dominium_design-system next to this repo.
set -eu
DS="${DS:-$(dirname "$0")/../../dominium_design-system}"
OUT="$(mktemp -d)"
node "$DS/scripts/make-icon.mjs" z --variant dark --out "$OUT"
cp "$OUT/macos/AppIcon.icns" "$(dirname "$0")/../Resources/AppIcon.icns"
cp "$OUT/macos/MenuBarTemplate.png" "$OUT/macos/MenuBarTemplate@2x.png" "$(dirname "$0")/../Resources/"
rm -rf "$OUT"
echo "Resources/AppIcon.icns and MenuBarTemplate updated"
