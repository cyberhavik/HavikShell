#!/usr/bin/env bash
set -euo pipefail
out=${1:?Pass the absolute directory containing payload.tar.gz}
[[ $out == /* ]] || exit 2
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
rpmbuild -bb --define "_topdir $work" --define "_sourcedir $out" "$(dirname "$0")/havikshell.spec"
cp "$work"/RPMS/x86_64/*.rpm "$out/"
