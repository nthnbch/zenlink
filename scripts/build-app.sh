#!/bin/bash
# Builds a universal (arm64 + x86_64) ZenLink.app and a distributable zip.
#
#   scripts/build-app.sh            -> dist/ZenLink.app, dist/ZenLink-<version>.zip
#
# Uses swiftc directly so it only needs the Xcode Command Line Tools.
# Extra compiler flags can be passed through SWIFTC_FLAGS.
set -euo pipefail

cd "$(dirname "$0")/.."
VERSION="${VERSION:-$(tr -d '[:space:]' < VERSION)}"
BUILD="${BUILD:-$(git rev-list --count HEAD 2>/dev/null || echo 1)}"
SWIFTC="${SWIFTC:-swiftc}"
ARCHS="${ARCHS:-arm64 x86_64}"
DEPLOYMENT_TARGET="13.0"
OUT="dist"
APP="$OUT/ZenLink.app"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

rm -rf "$OUT"
mkdir -p "$OUT"

binaries=()
for arch in $ARCHS; do
  echo "==> Compiling for $arch"
  dir="$WORK/$arch"; mkdir -p "$dir"
  common=(-O -target "$arch-apple-macos$DEPLOYMENT_TARGET" ${SWIFTC_FLAGS:-})

  "$SWIFTC" "${common[@]}" -parse-as-library -module-name ZenLinkCore \
    -emit-module -emit-module-path "$dir/ZenLinkCore.swiftmodule" \
    -emit-library -static -o "$dir/libZenLinkCore.a" \
    Sources/ZenLinkCore/*.swift

  "$SWIFTC" "${common[@]}" -parse-as-library -module-name ZenLink \
    -I "$dir" -L "$dir" -lZenLinkCore \
    -o "$dir/ZenLink" Sources/ZenLink/*.swift
  binaries+=("$dir/ZenLink")
done

echo "==> Assembling $APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
if [ ${#binaries[@]} -gt 1 ]; then
  lipo -create "${binaries[@]}" -output "$APP/Contents/MacOS/ZenLink"
else
  cp "${binaries[0]}" "$APP/Contents/MacOS/ZenLink"
fi
sed -e "s/__VERSION__/$VERSION/" -e "s/__BUILD__/$BUILD/" Resources/Info.plist > "$APP/Contents/Info.plist"
cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
cp Resources/MenuBarTemplate.png Resources/MenuBarTemplate@2x.png "$APP/Contents/Resources/"
# Fonts are registered by the app itself, the first time a window opens.
cp -R Resources/Fonts "$APP/Contents/Resources/Fonts"
for lproj in Resources/*.lproj; do
  [ -d "$lproj" ] && cp -R "$lproj" "$APP/Contents/Resources/"
done
printf 'APPL????' > "$APP/Contents/PkgInfo"

# Ad-hoc signature: required for the app to run on Apple Silicon.
# There is no Developer ID, so Gatekeeper will still ask for confirmation on first launch.
codesign --force --sign - --timestamp=none "$APP"
codesign --verify --strict "$APP"

ZIP="$OUT/ZenLink-$VERSION.zip"
ditto -c -k --keepParent "$APP" "$ZIP"
(cd "$OUT" && shasum -a 256 "ZenLink-$VERSION.zip" > "ZenLink-$VERSION.zip.sha256")

echo "==> Done"
lipo -archs "$APP/Contents/MacOS/ZenLink"
ls -lh "$ZIP"
cat "$ZIP.sha256"
