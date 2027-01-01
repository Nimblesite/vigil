#!/bin/bash
# Runs the Swift backend tests on an iPhone simulator ([UI-TESTING],
# [DESIGN-VERIFICATION]): the backend and the test bundle are compiled for the
# simulator SDK, and the simulator's own XCTest runner executes the bundle.
# [UI-HOST-SIMULATOR-MEMORY] Use an explicit healthy target; preserve shared devices.
set -euo pipefail
cd "$(dirname "$0")/.."
out="$PWD/.build/ios-tests"
coverage_flags=()
if [[ "${VIGIL_COVERAGE:-0}" == 1 ]]; then
    out="$PWD/.build/ios-tests-coverage"
    coverage_flags=(-profile-generate -profile-coverage-mapping)
fi
bundle="$out/OspreyNativeTests.xctest"
sdk=iphonesimulator
target="$(uname -m)-apple-ios17.0-simulator"
platform="$(xcrun --sdk $sdk --show-sdk-platform-path)"
device="$(python3 scripts/simulator.py)"
rm -rf "$out"
mkdir -p "$bundle"
xcrun --sdk $sdk swiftc ${coverage_flags[@]+"${coverage_flags[@]}"} -parse-as-library -enable-testing -target "$target" -emit-library -static -module-name OspreyNative \
    -emit-module-path "$out/OspreyNative.swiftmodule" -o "$out/libOspreyNative.a" src/swift/Sources/OspreyNative/*.swift
# XCTest's Swift overlay and its support library live beside the platform's frameworks.
overlay="$platform/Developer/usr/lib"
xcrun --sdk $sdk swiftc ${coverage_flags[@]+"${coverage_flags[@]}"} -target "$target" -emit-library -module-name OspreyNativeTests -I "$out" -L "$out" -lOspreyNative \
    -F "$platform/Developer/Library/Frameworks" -framework XCTest -I "$overlay" -L "$overlay" -lXCTestSwiftSupport \
    -Xlinker -rpath -Xlinker "$platform/Developer/Library/Frameworks" -Xlinker -rpath -Xlinker "$overlay" \
    -o "$bundle/OspreyNativeTests" src/swift/Tests/OspreyNativeTests/*.swift src/swift/Tests/NativeFixtures/*.swift
cat > "$bundle/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.vigil.OspreyNativeTests</string>
<key>CFBundleName</key><string>OspreyNativeTests</string>
<key>CFBundleExecutable</key><string>OspreyNativeTests</string>
<key>CFBundlePackageType</key><string>BNDL</string>
<key>CFBundleSupportedPlatforms</key><array><string>iPhoneSimulator</string></array>
<key>MinimumOSVersion</key><string>17.0</string>
</dict></plist>
PLIST
# The platform's simulator-built XCTest runner, spawned inside the device.
if [[ "${VIGIL_COVERAGE:-0}" == 1 ]]; then
    SIMCTL_CHILD_LLVM_PROFILE_FILE="$out/profile-%p.profraw" xcrun simctl spawn "$device" "$platform/Developer/Library/Xcode/Agents/xctest" -XCTest All "$bundle"
    xcrun llvm-profdata merge -sparse "$out"/*.profraw -o "$out/coverage.profdata"
    xcrun llvm-cov export -instr-profile "$out/coverage.profdata" "$bundle/OspreyNativeTests" > "$out/coverage.json"
else
    xcrun simctl spawn "$device" "$platform/Developer/Library/Xcode/Agents/xctest" -XCTest All "$bundle"
fi
