#!/bin/bash
# Builds Vigil for the Mac: the Osprey application as a static library through
# the Mac C ABI (`--target=macos`), the Swift backend linked against it, and
# the assembled, ad-hoc signed development bundle.
set -euo pipefail
cd "$(dirname "$0")/.."
# [DELIVERY-RELEASE-TOOLCHAIN] The pinned release unless OSPREY_COMPILER overrides it.
scripts/osprey-toolchain.sh
compiler="${OSPREY_COMPILER:-$PWD/target/osprey/osprey}"
compiler="$(readlink -f "$compiler")"
# [UI-BOUNDARY] This regression must pass before any application archive is replaced.
OSPREY_COMPILER="$compiler" python3 scripts/host-input-check.py
target="${1:-macos}"
library=".build/osprey/$target"
mkdir -p "$library"
"$compiler" src/osprey --compile --target="$target" --memory=arc -o "$library/libOspreyApp.a"
symbols="$(nm "$library/libOspreyApp.a")"
for symbol in osprey_main osprey_app_start osprey_app_dispatch osprey_host_abi_version osprey_release_string; do
    if ! grep -q " T _$symbol\$" <<<"$symbols"; then
        echo "The Osprey library does not export $symbol" >&2
        exit 1
    fi
done
cp "$library/libOspreyApp.h" src/swift/Sources/OspreyApp/include/libOspreyApp.h
if [[ "$target" != macos ]]; then
    printf 'Built %s\n' "$library/libOspreyApp.a"
    exit 0
fi
swiftpm=(--package-path src/swift --scratch-path .build -c release)
swift build "${swiftpm[@]}"
products="$(swift build "${swiftpm[@]}" --show-bin-path)"
app="$PWD/.build/Vigil.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$products/Vigil" "$app/Contents/MacOS/Vigil.new"
mv -f "$app/Contents/MacOS/Vigil.new" "$app/Contents/MacOS/Vigil"
rm -rf "$app/Contents/Resources/Vigil_VigilApp.bundle"
cp -R "$products/Vigil_VigilApp.bundle" "$app/Contents/Resources/"
minimum=14.0
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.vigil.security</string>
<key>CFBundleName</key><string>Vigil</string>
<key>CFBundleExecutable</key><string>Vigil</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$(cat scripts/VERSION)</string>
<key>CFBundleVersion</key><string>2</string>
<key>LSMinimumSystemVersion</key><string>$minimum</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
# The app icon, made from the brand mark, for the Dock and Finder.
scripts/icon.sh macosx "$minimum" "$app/Contents/Resources" "$PWD/.build/macos"
/usr/libexec/PlistBuddy -c "Merge $PWD/.build/macos/icons.plist" "$app/Contents/Info.plist" >/dev/null
# Seal the assembled development bundle; this is not Developer ID signing or notarization.
/usr/bin/codesign --force --sign - "$app"
/usr/bin/codesign --verify --deep --strict "$app"
# Refresh Launch Services after replacing a development bundle, including its icon.
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app"
printf 'Built %s\n' "$app"
