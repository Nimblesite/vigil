#!/bin/bash
# Publishes `.build/ios/Vigil.ipa` on a website on this Mac that an iPhone on
# the same network installs from ([PLATFORM-IOS-INSTALL]). iOS installs over
# the air only from an HTTPS manifest, so a local certificate authority, made
# once and limited to `.local` names and private addresses, signs the site's
# certificate; the phone trusts that authority once. The page and the
# authority's certificate are also served over plain HTTP for that first visit.
set -euo pipefail
cd "$(dirname "$0")/../.."
host="${VIGIL_OTA_HOST:-$(scutil --get LocalHostName).local}"
authority="${VIGIL_OTA_AUTHORITY:-$HOME/.local/share/vigil-ota}"
out="$PWD/.build/ota"
site="$out/site"
app=.build/ios/Payload/Vigil.app

# The authority, made once and kept outside the repository so the phone's trust survives a clean build.
authority() {
    [[ -f "$authority/ca.pem" ]] && return
    mkdir -p "$authority" && chmod 700 "$authority"
    printf '%s\n' '[req]' 'prompt=no' 'distinguished_name=dn' 'x509_extensions=ca' '[dn]' 'CN=Vigil local install authority' \
        '[ca]' 'basicConstraints=critical,CA:TRUE' 'keyUsage=critical,keyCertSign,cRLSign' 'subjectKeyIdentifier=hash' \
        'nameConstraints=critical,permitted;DNS:local,permitted;IP:10.0.0.0/255.0.0.0,permitted;IP:172.16.0.0/255.240.0.0,permitted;IP:192.168.0.0/255.255.0.0' \
        > "$out/authority.cnf"
    (umask 077 && openssl req -x509 -new -nodes -newkey rsa:2048 -sha256 -days 3650 -config "$out/authority.cnf" \
        -keyout "$authority/ca.key" -out "$authority/ca.pem" 2>/dev/null)
}

# A fresh site certificate for this host and its current private addresses, within Apple's 398-day limit.
certificate() {
    local names="DNS:$host" address
    for address in $(ifconfig | awk '$1 == "inet" && $2 ~ /^(10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.)/ {print $2}'); do names+=",IP:$address"; done
    printf '%s\n' 'basicConstraints=CA:FALSE' 'keyUsage=critical,digitalSignature,keyEncipherment' 'extendedKeyUsage=serverAuth' \
        "subjectAltName=$names" 'authorityKeyIdentifier=keyid' > "$out/site.ext"
    (umask 077 && openssl req -new -nodes -newkey rsa:2048 -subj "/CN=$host" -keyout "$out/site.key" -out "$out/site.csr" 2>/dev/null)
    openssl x509 -req -sha256 -days 397 -in "$out/site.csr" -CA "$authority/ca.pem" -CAkey "$authority/ca.key" \
        -set_serial "0x$(openssl rand -hex 16)" -extfile "$out/site.ext" -out "$out/site.pem" 2>/dev/null
    openssl verify -CAfile "$authority/ca.pem" "$out/site.pem" >/dev/null
}

# The page, the manifest iOS reads, the IPA, its icons and the authority's profile.
site() {
    local version build
    version="$(plutil -extract CFBundleShortVersionString raw -o - "$app/Info.plist")"
    build="$(plutil -extract CFBundleVersion raw -o - "$app/Info.plist")"
    rm -rf "$site" && mkdir -p "$site"
    cp .build/ios/Vigil.ipa "$site/"
    profile > "$site/vigil-authority.mobileconfig"
    for size in 57 512; do sips -z $size $size src/swift/Sources/VigilApp/Resources/Brand.xcassets/VigilIcon.imageset/VigilIcon.png --out "$site/icon-$size.png" >/dev/null; done
    sed -e "s|@HOST@|$host|g" -e "s|@VERSION@|$version|g" -e "s|@BUILD@|$build|g" scripts/ota/index.html > "$site/index.html"
    sed -e "s|@HOST@|$host|g" -e "s|@VERSION@|$version|g" \
        -e "s|@BUNDLE@|$(plutil -extract CFBundleIdentifier raw -o - "$app/Info.plist")|g" scripts/ota/manifest.plist > "$site/manifest.plist"
}

# The authority as a configuration profile, which Safari offers to install; a bare
# certificate is only saved as a file. Its identifiers follow the certificate, so
# installing it again replaces the earlier copy.
profile() {
    local der uuid
    der="$(openssl x509 -in "$authority/ca.pem" -outform der | base64)"
    uuid="$(openssl x509 -in "$authority/ca.pem" -noout -fingerprint -sha256 | sed 's/.*=//; s/://g')"
    sed -e "s|@CERTIFICATE@|$der|" -e "s|@CERTIFICATE_UUID@|$(uuid "${uuid:0:32}")|" \
        -e "s|@PROFILE_UUID@|$(uuid "${uuid:32:32}")|" scripts/ota/authority.mobileconfig
}

uuid() { echo "${1:0:8}-${1:8:4}-${1:12:4}-${1:16:4}-${1:20:12}"; }

# Replaces any running server with one for the new site, then fetches the manifest through the authority.
serve() {
    local pid
    pid="$(cat "$out/server.pid" 2>/dev/null || true)"
    if [[ -n "$pid" ]] && ps -p "$pid" -o command= | grep -q 'scripts/ota/serve.py'; then kill "$pid" && sleep 1; fi
    nohup /usr/bin/python3 -I scripts/ota/serve.py "$site" "$out/site.pem" "$out/site.key" > "$out/server.log" 2>&1 &
    echo $! > "$out/server.pid"
    sleep 1
    curl -sf --cacert "$authority/ca.pem" -o /dev/null "https://$host:8443/manifest.plist" \
        || { echo "The site did not answer at https://$host:8443; see $out/server.log" >&2; exit 1; }
}

[[ -f .build/ios/Vigil.ipa ]] || { echo 'Run scripts/ios.sh sign first.' >&2; exit 1; }
mkdir -p "$out"
authority
certificate
site
serve
printf 'Open http://%s:8080 on the iPhone (same network) to install Vigil. Server log: %s\n' "$host" "$out/server.log"
