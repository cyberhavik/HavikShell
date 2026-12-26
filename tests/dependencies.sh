#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export HOME="$sandbox" PATH="$sandbox/bin:/usr/bin:/bin"
mkdir "$HOME/bin"
cat > "$HOME/bin/flatpak" <<'STUB'
#!/bin/sh
echo "$*" >> "$HOME/log"
case "$1" in
    info) test -f "$HOME/$2" ;;
    install) touch "$HOME/$5" ;;
esac
STUB
chmod +x "$HOME/bin/flatpak"
bash install.sh --default --apps --dry-run > "$HOME/plan"
grep -q com.spotify.Client "$HOME/plan"
bash install.sh --no-deps --apps >/dev/null
test ! -e "$HOME/log"
export ASTRO_ROOT="$HOME/.local/share/astro-shell"
"$ASTRO_ROOT/bin/havik-apps" spotify discord
"$ASTRO_ROOT/bin/havik-apps" spotify
test "$(grep -c '^install ' "$HOME/log")" = 2
test "$(grep -c '^remote-add ' "$HOME/log")" = 1
for shell in bash zsh; do
    "$shell" -c '. "$ASTRO_ROOT/config/commands.sh"; spotify --help >/dev/null; discord --help | grep -q com.discordapp.Discord'
done
# Reject corrupt downloads and keep the temporary archive out of the live bin.
printf '#!/bin/sh\necho bad > cli.tar.gz\n' > "$HOME/bin/curl"
chmod +x "$HOME/bin/curl"
if "$ASTRO_ROOT/bin/astro-install-agy" >/dev/null 2>&1; then exit 1; fi
test ! -e "$ASTRO_ROOT/bin/agy"
cp /bin/true "$ASTRO_ROOT/bin/agy"
bash install.sh --no-deps >/dev/null
cmp /bin/true "$ASTRO_ROOT/bin/agy"
echo 'Dependency tests passed'
