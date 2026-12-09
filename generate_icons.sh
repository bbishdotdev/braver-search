#!/bin/bash

set -euo pipefail

# Run relative to this checkout, even when invoked from another directory.
cd "$(dirname "$0")"
ASSET_PATH="Braver Search/Shared (App)/Assets.xcassets/AppIcon.appiconset"
HOST_ICON_PATH="Braver Search/Shared (App)/Resources/Icon.png"
EXTENSION_ICON_PATH="Braver Search/Shared (Extension)/Resources/images"
SOURCE_ICON="${SOURCE_ICON:-$ASSET_PATH/icon-1024.png}"

if [ ! -f "$SOURCE_ICON" ]; then
  echo "Missing source icon: $SOURCE_ICON" >&2
  exit 1
fi

if ! command -v magick >/dev/null 2>&1; then
  echo "ImageMagick (magick) is required to generate icons." >&2
  exit 1
fi

# Snapshot the master before regenerating it in place. The dark appearance is
# separately authored and must never be deleted or overwritten by this script.
SOURCE_DESCRIPTION="$SOURCE_ICON"
SOURCE_COPY="$(mktemp "${TMPDIR:-/tmp}/braver-search-icon.XXXXXX")"
trap 'rm -f "$SOURCE_COPY"' EXIT
cp "$SOURCE_ICON" "$SOURCE_COPY"
SOURCE_ICON="$SOURCE_COPY"

generate_icon() {
  local size="$1"
  local output="$2"
  generate_png "$size" "$ASSET_PATH/$output"
}

generate_png() {
  local size="$1"
  local output="$2"
  magick "$SOURCE_ICON" -resize "${size}x${size}!" -alpha off "PNG24:$output"
}

generate_rounded_png() {
  local size="$1"
  local output="$2"
  local radius=$(( size * 23 / 100 ))

  magick "$SOURCE_ICON" \
    -resize "${size}x${size}" \
    \( -size "${size}x${size}" xc:none -fill white -draw "roundrectangle 0,0,$((size - 1)),$((size - 1)),$radius,$radius" \) \
    -alpha set \
    -compose copyopacity \
    -composite \
    "$output"
}

# iOS and App Store: Xcode generates all sizes from the universal master.
generate_icon 1024 "icon-1024.png"

# macOS
generate_icon 16 "mac-16.png"
generate_icon 32 "mac-16@2x.png"
generate_icon 32 "mac-32.png"
generate_icon 64 "mac-32@2x.png"
generate_icon 128 "mac-128.png"
generate_icon 256 "mac-128@2x.png"
generate_icon 256 "mac-256.png"
generate_icon 512 "mac-256@2x.png"
generate_icon 512 "mac-512.png"
generate_icon 1024 "mac-512@2x.png"

echo "Generated app icons from $SOURCE_DESCRIPTION (dark appearance preserved)"

# Host app HTML icon
generate_png 384 "$HOST_ICON_PATH"

# Safari extension icons
generate_extension_icon() {
  local size="$1"
  local output="$2"
  generate_rounded_png "$size" "$EXTENSION_ICON_PATH/$output"
}

mkdir -p "$EXTENSION_ICON_PATH"
for size in 16 32 48 64 96 128 256 512 1024 2048; do
  generate_extension_icon "$size" "icon-${size}.png"
done

echo "Generated host and extension icons from $SOURCE_DESCRIPTION"
