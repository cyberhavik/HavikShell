#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export HOME="$sandbox" XDG_CONFIG_HOME="$sandbox/.config" XDG_CACHE_HOME="$sandbox/.cache"
export TERM=xterm-256color GSETTINGS_BACKEND=keyfile
unset ZDOTDIR
printf 'export TEST_PRESERVED=yes\n' > "$HOME/.zshrc"
bash install.sh --no-deps
bash install.sh --no-deps
[[ $(grep -c '# astro-shell$' "$HOME/.zshrc") == 1 ]]
export PATH="$HOME/.local/share/astro-shell/bin:$PATH"
mkdir -p "$HOME/.cache/astro-tldr"
echo '[]' > "$HOME/.cache/astro-tldr/examples_index.json"
test -s "$HOME/.local/share/astro-shell/LICENSE"
# No external search should run when the local index returns no results.
mkdir -p "$HOME/bin"
printf '#!/bin/sh\ntouch "$HOME/web-search-called"\n' > "$HOME/bin/ddgr"
chmod +x "$HOME/bin/ddgr"
PATH="$HOME/bin:$PATH" astro-howto qzxvqqn qxzqqqz zzqqxzw > "$HOME/search-result"
grep -q 'No local matches' "$HOME/search-result"
[[ ! -e $HOME/web-search-called ]]
astro-cmd-db --list > "$HOME/catalog"
[[ $(grep -c '│ term-theme ' "$HOME/catalog") == 2 ]]
grep -q '│ havikshell ' "$HOME/catalog"
grep -q '│ term-theme list ' "$HOME/catalog"
zsh -ic '[[ $TEST_PRESERVED == yes ]] && whence cmd && whence ff && bindkey "^G" | grep _astro_cmd_palette_widget && astro >/dev/null && havikshell | grep -q HAVIKSHELL'
bash -ic 'declare -F cmd && declare -F howto && astro >/dev/null && havikshell | grep -q HAVIKSHELL'
if command -v ptyxis >/dev/null; then
    gsettings set org.gnome.Ptyxis default-profile-uuid test
    term-theme list | grep -x 'Catppuccin Mocha'
    term-theme --preview 'Tokyo Night' | grep 'Text contrast'
    term-theme dracula
    astro-appearance
    term-theme current | grep 'Catppuccin Mocha'
    if term-theme no-such-palette; then exit 1; fi
fi
bash uninstall.sh
if command -v ptyxis >/dev/null; then
    gsettings get org.gnome.Ptyxis.Profile:/org/gnome/Ptyxis/Profiles/test/ palette | grep dracula
fi
grep -q TEST_PRESERVED "$HOME/.zshrc"
! grep -q '# astro-shell' "$HOME/.zshrc" || exit 1
[[ ! -d $HOME/.local/share/astro-shell ]]
echo 'Smoke tests passed'
