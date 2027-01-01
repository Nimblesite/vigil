#!/bin/bash
# Compiles Vigil's app icon, made from the brand mark, into a bundle's
# resources together with any further asset catalogs, and writes the icon's
# Info.plist keys to `<work>/icons.plist` for the caller to merge:
# `scripts/icon.sh macosx|iphoneos <minimum OS> <resources> <work> [catalog...]`.
set -euo pipefail
cd "$(dirname "$0")/.."
platform="$1" minimum="$2" resources="$3" work="$4"
shift 4
mark=src/swift/Sources/VigilApp/Resources/Brand.xcassets/VigilIcon.imageset/VigilIcon.png
icons="$work/Icons.xcassets/AppIcon.appiconset"
mkdir -p "$icons" "$resources"
# The square mark is full bleed: both systems mask it to their icon shape. iOS
# scales one 1024-pixel image; the Mac takes every size at 1x and 2x.
devices=()
if [[ "$platform" == iphoneos ]]; then
    sips -z 1024 1024 "$mark" --out "$icons/AppIcon.png" >/dev/null
    images='{"filename":"AppIcon.png","idiom":"universal","platform":"ios","size":"1024x1024"}'
    devices=(--target-device iphone --target-device ipad)
else
    images=""
    for size in 16 32 128 256 512; do
        for scale in 1 2; do
            file="icon_${size}@${scale}x.png"
            sips -z $((size * scale)) $((size * scale)) "$mark" --out "$icons/$file" >/dev/null
            images+="{\"filename\":\"$file\",\"idiom\":\"mac\",\"scale\":\"${scale}x\",\"size\":\"${size}x${size}\"},"
        done
    done
    images="${images%,}"
fi
printf '{"images":[%s],"info":{"author":"xcode","version":1}}\n' "$images" > "$icons/Contents.json"
xcrun actool --compile "$resources" --platform "$platform" --minimum-deployment-target "$minimum" ${devices[@]+"${devices[@]}"} \
    --app-icon AppIcon --output-partial-info-plist "$work/icons.plist" --output-format human-readable-text --notices --warnings \
    "$@" "$work/Icons.xcassets" >/dev/null
