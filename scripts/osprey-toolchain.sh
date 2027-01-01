#!/usr/bin/env bash
# [DELIVERY-RELEASE-TOOLCHAIN] Install the published Osprey release pinned in scripts/osprey-version into
# target/osprey: the compiler, its Apple runtime archives and the pinned @osprey packages. Vigil never
# builds against an Osprey checkout. @osprey/native comes from packages-api.ospreylang.dev; graphics/json
# use the pinned v0.29.0 release archive only until those two packages clear registry quarantine/approval.
# Usage: scripts/osprey-toolchain.sh [--verify-only]
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
dir=$here/target/osprey
tag=v$(cat "$here/scripts/osprey-version")
platform=darwin-arm64
[[ "$(uname -s)-$(uname -m)" == Darwin-arm64 ]] || { echo "osprey-toolchain: Vigil builds on Apple silicon Macs only" >&2; exit 1; }
case "$tag" in
    v0.36.0)
        sha=ce4a90e0fd3d7d955ffdbe53b36b4263fe6ee0ad8dbad37b6c37bab433eb5070
        native_digest=sha256:7b3bf632c366aef65963c2cdcf4b3f87966b38c269140f1cfcb01f8aff48af96
        native_sha=26ce483865605a29e6220627186db35f4b3a2007f5cb1fe4f14db81ca61866d1
        deps_tag=v0.29.0
        deps_sha=0d2a58c07989a393e0849a0aac0f69f509a3a49521e994cc3e879ee80f39aff1
        tree=2ed7bacc7483095a5281f2b046dfdecad109865f463e0b13fb2705cd9720d366
        ;;
    *) echo "osprey-toolchain: pin the $tag $platform digests in $0" >&2; exit 1 ;;
esac
# Hashes the path and contents of every installed file; symlinks, FIFOs and devices fail closed.
verify_tree() (
    cd "$1" || return 1
    [[ -z "$(find . ! -type d ! -type f -print -quit)" ]] || return 1
    local actual
    actual=$(find . -type f ! -path './.release' -exec shasum -b -a 256 {} + | LC_ALL=C sort | shasum -b -a 256) || return 1
    [[ "${actual%% *}" == "$tree" ]] || { echo "osprey-toolchain: tree digest is ${actual%% *}, expected $tree" >&2; return 1; }
)
check_sha() {
    local actual
    actual=$(shasum -a 256 "$1" | cut -d' ' -f1)
    [[ "$actual" == "$2" ]] || { echo "osprey-toolchain: $1 SHA-256 is $actual, expected $2" >&2; exit 1; }
}
marker="$tag-$platform-$sha-$native_sha-$deps_sha"
if [[ -f "$dir/.release" && ! -L "$dir/.release" && "$(cat "$dir/.release")" == "$marker" ]] && verify_tree "$dir"; then
    exit 0
fi
if [[ ${1:-} == --verify-only ]]; then
    echo "osprey-toolchain: missing or modified installation of $tag ($platform); run make _toolchain" >&2
    exit 1
fi
name="osprey-${tag#v}-$platform"
scratch=$(mktemp -d "${TMPDIR:-/tmp}/osprey-toolchain.XXXXXX")
trap 'rm -rf "$scratch"' EXIT
curl -fsSL --retry 3 -o "$scratch/$name.tar.gz" "https://github.com/Nimblesite/osprey/releases/download/$tag/$name.tar.gz"
check_sha "$scratch/$name.tar.gz" "$sha"
tar -xzf "$scratch/$name.tar.gz" -C "$scratch"
root="$scratch/$name"

curl -fsSL --retry 3 -o "$scratch/native.json" "https://packages-api.ospreylang.dev/v1/releases/$native_digest/source"
check_sha "$scratch/native.json" "$native_sha"
python3 - "$scratch/native.json" "$root/packages/@osprey/native" <<'PY'
import json, sys
from pathlib import Path
bundle = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
dst = Path(sys.argv[2])
for item in bundle["files"]:
    rel = Path(item["path"])
    if rel.is_absolute() or ".." in rel.parts:
        raise SystemExit(f"osprey-toolchain: unsafe package path {rel}")
    out = dst / rel
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(item["text"], encoding="utf-8")
PY

deps_name="osprey-${deps_tag#v}-$platform"
curl -fsSL --retry 3 -o "$scratch/$deps_name.tar.gz" "https://github.com/Nimblesite/osprey/releases/download/$deps_tag/$deps_name.tar.gz"
check_sha "$scratch/$deps_name.tar.gz" "$deps_sha"
mkdir -p "$scratch/deps"
tar -xzf "$scratch/$deps_name.tar.gz" -C "$scratch/deps" \
    "$deps_name/registry/@osprey/graphics/1.1" \
    "$deps_name/registry/@osprey/json/1.1"
mv "$scratch/deps/$deps_name/registry/@osprey/graphics/1.1" "$root/packages/@osprey/graphics"
mv "$scratch/deps/$deps_name/registry/@osprey/json/1.1" "$root/packages/@osprey/json"

verify_tree "$root" || { echo "osprey-toolchain: extracted tree differs from its reviewed digest" >&2; exit 1; }
echo "$marker" > "$root/.release"
rm -rf "$dir"
mkdir -p "$(dirname "$dir")"
mv "$root" "$dir"
echo "osprey-toolchain: $tag $platform in $dir"
