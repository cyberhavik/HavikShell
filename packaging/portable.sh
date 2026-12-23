#!/usr/bin/env bash
# Build inside Debian bookworm amd64 after packaging/build.sh creates payload.tar.gz.
set -euo pipefail
cd "$(dirname "$0")"
out=${1:?Absolute output directory required}
version=${2:?Version required}
[[ $out == /* && $(uname -m) == x86_64 ]] || exit 2
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
root=$tmp/root
mkdir -p "$root"/{runtime,licenses,share/icons,share/glib-2.0/schemas}
tar -xzf "$out/payload.tar.gz" -C "$root"
pix=/usr/lib/x86_64-linux-gnu/gdk-pixbuf-2.0
loader=$pix/2.10.0/loaders/libpixbufloader-svg.so
query=$pix/gdk-pixbuf-query-loaders
cp "$loader" "$query" "$root/runtime/"
cp /usr/share/glib-2.0/schemas/gschemas.compiled "$root/share/glib-2.0/schemas/"
cp -r /usr/share/mime "$root/share/"
mkdir -p "$root/share/icons/Adwaita"
cp -r /usr/share/icons/Adwaita/{index.theme,scalable,16x16,24x24} "$root/share/icons/Adwaita/"
# Keep the host glibc and loader together. Include the GUI libraries and their notices.
ldd "$root/usr/bin/havikshell-setup" "$loader" "$query" | awk '$2=="=>" && $3 ~ /^\// {print $3}' | sort -u > "$tmp/libs"
while read -r lib; do
    case ${lib##*/} in libc.so.*|libpthread.so.*|libdl.so.*|libm.so.*|librt.so.*|libresolv.so.*|libutil.so.*) continue;; esac
    cp -L "$lib" "$root/runtime/"
done < "$tmp/libs"
dpkg-query -W -f='${binary:Package} ${Version}\n' > "$root/licenses/build-packages.txt"
cp -rL /usr/share/common-licenses "$root/licenses/"
for file in /usr/share/doc/*/copyright; do
    pkg=${file%/copyright}
    cp -L "$file" "$root/licenses/${pkg##*/}.txt"
done
tar -czf "$tmp/data" -C "$root" .
python3 -c 'import json;print("static char launch[]="+json.dumps(open("launch.sh").read())+";")' > "$tmp/launch.h"
app=$out/HavikShell-$version-x86_64.run
gcc -I"$tmp" -DPAYLOAD_SIZE="$(stat -c %s "$tmp/data")" -O2 -Wall -Werror -pie -s portable.c -o "$tmp/stub"
cat "$tmp/stub" "$tmp/data" > "$app"
chmod 755 "$app"
