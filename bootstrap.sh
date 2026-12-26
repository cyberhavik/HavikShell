#!/usr/bin/env bash
# Fetch a versioned source tree. Leave stdin available for sudo.
set -euo pipefail
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
curl -fsSL --retry 2 https://codeload.github.com/cyberhavik/HavikShell/tar.gz/refs/tags/v1.1.0 -o "$work/source.tar.gz"
mkdir "$work/source"
tar -xzf "$work/source.tar.gz" -C "$work/source" --strip-components=1
bash "$work/source/install.sh" "$@"
