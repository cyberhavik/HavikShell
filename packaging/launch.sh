# Embedded in the portable executable. Descriptor 3 starts at the archive.
set -euo pipefail
oldmask=$(umask)
umask 077
tmp=$(mktemp -d /tmp/havikshell.XXXXXXXX)
trap 'rm -rf -- "$tmp"' EXIT
tar -xzf - -C "$tmp" <&3
exec 3<&-
umask "$oldmask"
base=$tmp/usr/lib/havikshell
if [[ ${1:-} == --cli || -z ${DISPLAY:-}${WAYLAND_DISPLAY:-} ]]; then
    if [[ ${1:-} == --cli ]]; then shift; fi
    bash "$base/install.sh" "$@"
    exit
fi
for var in LD_LIBRARY_PATH GSETTINGS_SCHEMA_DIR GDK_PIXBUF_MODULE_FILE XDG_DATA_DIRS; do
    if [[ -v $var ]]; then export "SQ_SAVED_$var=${!var}"; fi
done
export SQ_PORTABLE_LIBS=1
(
export LD_LIBRARY_PATH="$tmp/runtime${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export GSETTINGS_SCHEMA_DIR="$tmp/share/glib-2.0/schemas"
export XDG_DATA_DIRS="$tmp/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
export GDK_PIXBUF_MODULE_FILE="$tmp/loaders.cache"
"$tmp/runtime/gdk-pixbuf-query-loaders" "$tmp/runtime/libpixbufloader-svg.so" > "$GDK_PIXBUF_MODULE_FILE"
exec "$base/havikshell-setup" "$@"
)
