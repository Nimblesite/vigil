#!/bin/bash
# Builds Vigil for iPhone: the Osprey `ios` archive, the Swift backend and entry
# point linked for the iPhone SDK, and the compiled asset catalog, assembled as
# `.build/ios/Payload/Vigil.app`. `scripts/ios.sh sign` also signs it with a local
# development provisioning profile that lists the phone and packages
# `.build/ios/Vigil.ipa`, which `scripts/ota/publish.sh` serves ([PLATFORM-IOS-INSTALL]).
set -euo pipefail
cd "$(dirname "$0")/.."
out="$PWD/.build/ios"
app="$out/Payload/Vigil.app"
bundle_id=local.vigil.security
minimum=17.0
target=arm64-apple-ios$minimum
# The team that signs development builds: Nimblesite's unless VIGIL_TEAM names another.
team="${VIGIL_TEAM:-M8F8L5N745}"

# The backend as a static library and module, as `make _ios` builds it.
native() {
    mkdir -p "$out/modules/OspreyApp"
    xcrun --sdk iphoneos swiftc -parse-as-library -target "$target" -emit-library -static -module-name OspreyNative \
        -emit-module-path "$out/modules/OspreyNative.swiftmodule" \
        -o "$PWD/.build/osprey/ios/libOspreyNative.a" src/swift/Sources/OspreyNative/*.swift
    printf 'module OspreyApp {\n    header "%s"\n    export *\n}\n' \
        "$PWD/src/swift/Sources/OspreyApp/include/libOspreyApp.h" > "$out/modules/OspreyApp/module.modulemap"
}

# The entry point linked against both archives. The catalog is compiled into
# the app itself, so `.module` names the main bundle, as SwiftPM's accessor would.
link() {
    mkdir -p "$app"
    echo 'import Foundation
extension Foundation.Bundle { static let module = Bundle.main }' > "$out/ResourceBundle.swift"
    xcrun --sdk iphoneos swiftc -parse-as-library -target "$target" -module-name VigilApp \
        -I "$out/modules" -L "$PWD/.build/osprey/ios" -lOspreyApp -lOspreyNative \
        -o "$app/Vigil" src/swift/Sources/VigilApp/VigilApp.swift "$out/ResourceBundle.swift"
}

# Brand.xcassets plus the app icon made from the same mark.
catalog() {
    scripts/icon.sh iphoneos "$minimum" "$app" "$out" src/swift/Sources/VigilApp/Resources/Brand.xcassets
}

# The iPhone Info.plist; the build number is the build time, so each install is an update.
info() {
    cat > "$app/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>$bundle_id</string>
<key>CFBundleName</key><string>Vigil</string>
<key>CFBundleDisplayName</key><string>Vigil</string>
<key>CFBundleExecutable</key><string>Vigil</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$(cat scripts/VERSION)</string>
<key>CFBundleVersion</key><string>$(date +%Y%m%d%H%M)</string>
<key>CFBundleSupportedPlatforms</key><array><string>iPhoneOS</string></array>
<key>MinimumOSVersion</key><string>$minimum</string>
<key>LSRequiresIPhoneOS</key><true/>
<key>UIDeviceFamily</key><array><integer>1</integer><integer>2</integer></array>
<key>UIRequiredDeviceCapabilities</key><array><string>arm64</string></array>
<key>UILaunchScreen</key><dict/>
<key>UIApplicationSupportsIndirectInputEvents</key><true/>
</dict></plist>
PLIST
    /usr/libexec/PlistBuddy -c "Merge $out/icons.plist" "$app/Info.plist" >/dev/null
}

# Prints an unexpired iOS development profile of the team whose app ID covers
# the bundle, preferring an exact app ID to the wildcard. VIGIL_PROFILE overrides it.
profile() {
    if [[ -n "${VIGIL_PROFILE:-}" ]]; then echo "$VIGIL_PROFILE"; return; fi
    local file id best=""
    for file in "$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles"/*.mobileprovision \
        "$HOME/Library/MobileDevice/Provisioning Profiles"/*.mobileprovision; do
        [[ -f "$file" ]] && decode "$file" "$out/candidate.plist" || continue
        id="$(field "$out/candidate.plist" :Entitlements:application-identifier)"
        [[ "$(field "$out/candidate.plist" :Platform:0)" == iOS && "$(field "$out/candidate.plist" :Entitlements:get-task-allow)" == true ]] || continue
        [[ "$(plutil -extract ExpirationDate raw -o - "$out/candidate.plist")" > "$(date -u +%Y-%m-%dT%H:%M:%SZ)" ]] || continue
        if [[ "$id" == "$team.$bundle_id" ]]; then echo "$file"; return; fi
        [[ "$id" == "$team.*" ]] && best="$file"
    done
    [[ -n "$best" ]] || { echo "No iOS development profile of team $team covers $bundle_id; set VIGIL_PROFILE." >&2; exit 1; }
    echo "$best"
}

decode() { security cms -D -i "$1" > "$2" 2>/dev/null; }
field() { /usr/libexec/PlistBuddy -c "Print $2" "$1" 2>/dev/null || true; }

# Prints the SHA-1 of the profile's certificate whose private key is in the keychain.
identity() {
    local index=0 hash identities
    identities="$(security find-identity -v -p codesigning)"
    while /usr/libexec/PlistBuddy -c "Print :DeveloperCertificates:$index" "$out/profile.plist" > "$out/cert.der" 2>/dev/null; do
        hash="$(openssl x509 -inform der -in "$out/cert.der" -noout -fingerprint -sha1 | sed 's/.*=//; s/://g')"
        if grep -q "$hash" <<<"$identities"; then echo "$hash"; return; fi
        index=$((index + 1))
    done
    echo 'No signing identity in the keychain matches the profile.' >&2
    exit 1
}

# Embeds the profile, signs with the profile's own entitlements narrowed to this app, and zips the IPA.
sign() {
    local source
    source="$(profile)"
    decode "$source" "$out/profile.plist"
    cp "$source" "$app/embedded.mobileprovision"
    cat > "$out/entitlements.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>application-identifier</key><string>$team.$bundle_id</string>
<key>com.apple.developer.team-identifier</key><string>$team</string>
<key>get-task-allow</key><true/>
</dict></plist>
PLIST
    /usr/bin/codesign --force --sign "$(identity)" --entitlements "$out/entitlements.plist" --timestamp=none "$app"
    /usr/bin/codesign --verify --deep --strict "$app"
    (cd "$out" && rm -f Vigil.ipa && /usr/bin/zip -qry Vigil.ipa Payload)
    printf 'Built %s, signed with "%s"\n' "$out/Vigil.ipa" "$(field "$out/profile.plist" :Name)"
}

rm -rf "$out"
scripts/build.sh ios
native
link
catalog
info
if [[ "${1:-}" == sign ]]; then sign; else printf 'Built %s, unsigned\n' "$app"; fi
