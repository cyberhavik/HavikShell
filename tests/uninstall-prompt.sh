#!/usr/bin/env bash
# Exercise actual prompt redraws in a shell that stays open through uninstall.
set -euo pipefail
cd "$(dirname "$0")/.."
star=$(type -P starship) || { echo 'Skipped prompt test (Starship unavailable)'; exit 0; }
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export TERM=xterm-256color PATH=/usr/bin:/bin
unset ZDOTDIR STARSHIP_CONFIG
for shell in bash zsh; do
    export HOME="$sandbox/$shell"
    export XDG_CONFIG_HOME="$HOME/.config" XDG_CACHE_HOME="$HOME/.cache" XDG_DATA_HOME="$HOME/.local/share"
    mkdir -p "$HOME"
    bash install.sh --no-deps >/dev/null
    root="$HOME/.local/share/astro-shell"
    cp "$star" "$root/bin/starship"
    if command -v zoxide >/dev/null; then cp "$(type -P zoxide)" "$root/bin/zoxide"; fi
    echo 'format = "LIVE> "' > "$root/config/starship.toml"
    "$shell" -i > "$HOME/out" 2>&1 <<'COMMANDS' || { cat "$HOME/out"; exit 1; }
bash ~/.local/share/astro-shell/uninstall.sh
cd "$HOME"
echo still-running > "$HOME/result"
exit 0
COMMANDS
    if ! grep -q 'LIVE>' "$HOME/out" || ! grep -q 'Files archived' "$HOME/out" ||
       ! grep -Fq '$ ' "$HOME/out" || ! grep -qx still-running "$HOME/result" || grep -Ei '(starship|zoxide).*(not found|no such file)|no such file.*(starship|zoxide)|arithmetic syntax error' "$HOME/out"; then
        cat "$HOME/out" >&2
        exit 1
    fi
    echo "$shell prompt survived uninstall"
done
