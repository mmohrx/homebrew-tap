#!/usr/bin/env bash
# Points Formula/spurlos.rb at the latest spurlos on npm; changes nothing if it is there already.
# The tarball is checked against the checksum npm publishes for it.
set -euo pipefail
cd "$(dirname "$0")"
formula=Formula/spurlos.rb

meta=$(curl -fsSL https://registry.npmjs.org/spurlos/latest)
version=$(jq -er .version <<<"$meta")
integrity=$(jq -er .dist.integrity <<<"$meta")
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "unexpected version: $version" >&2; exit 1; }
url="https://registry.npmjs.org/spurlos/-/spurlos-$version.tgz"
if grep -qF "\"$url\"" "$formula"; then
  echo "spurlos $version is current"
  exit 0
fi

# npm may answer with an older state for a moment: never go back
current=$(sed -nE 's|^  url ".*/spurlos-(.*)\.tgz"|\1|p' "$formula")
if [[ $(printf '%s\n' "$current" "$version" | sort -V | tail -1) == "$current" ]]; then
  echo "npm says $version, the formula has $current: left as it is"
  exit 0
fi

file=$(mktemp)
trap 'rm -f "$file"' EXIT
curl -fsSL -o "$file" "$url"
[[ "sha512-$(openssl dgst -sha512 -binary "$file" | openssl base64 -A)" == "$integrity" ]] || { echo "checksum of $url does not match" >&2; exit 1; }
sha=$(openssl dgst -sha256 -r "$file" | cut -d' ' -f1)

URL=$url SHA=$sha perl -pi -e 's|^  url ".*"|  url "$ENV{URL}"|; s|^  sha256 ".*"|  sha256 "$ENV{SHA}"|' "$formula"
echo "spurlos $version"
