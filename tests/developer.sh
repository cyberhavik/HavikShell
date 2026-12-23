#!/usr/bin/env bash
# Run the actual installer in a disposable HOME with package and network steps stubbed.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp/home" GSETTINGS_BACKEND=keyfile TERM=xterm-256color
export XDG_CONFIG_HOME="$HOME/.config" XDG_CACHE_HOME="$HOME/.cache"
unset ZDOTDIR SSH_CONNECTION
export DISPLAY=:42 DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent
mkdir -p "$HOME" "$tmp/src"
cp -R config profiles bin extras *.sh LICENSE "$tmp/src/"
cd "$tmp/src"
printf 'exit 0\n' > packages.sh
printf 'exit 0\n' > assets.sh
printf '3\nn\n' | bash install.sh > "$tmp/plan"
grep -q 'Cancelled' "$tmp/plan"
[[ ! -e $HOME/.local ]]
root="$HOME/.local/share/astro-shell"
export PATH="$root/bin:$PATH"
if command -v ptyxis >/dev/null; then
    gsettings set org.gnome.Ptyxis default-profile-uuid test
    profile=org.gnome.Ptyxis.Profile:/org/gnome/Ptyxis/Profiles/test/
    gsettings set "$profile" palette dracula
    gsettings set org.gnome.Ptyxis disable-padding true
fi
printf '3\n\n' | bash install.sh
cmp profiles/developer/ptyxis.json "$root/config/ptyxis.json"
cmp profiles/developer/starship.toml "$root/config/starship.toml"
zsh -ic '[[ $HAVIKSHELL_PROFILE == developer && $HISTSIZE == 50000 && $FZF_DEFAULT_OPTS == *rounded* ]] && whence cmd && bindkey "^G" | grep _astro_cmd_palette_widget'
bash -ic '[[ $HAVIKSHELL_PROFILE == developer && $HISTSIZE == 50000 ]] && declare -F cmd'
if command -v ptyxis >/dev/null; then
    astro-appearance
    term-theme current | grep campbell
    [[ $(gsettings get org.gnome.Ptyxis disable-padding) == false ]]
fi
bash install.sh --default
[[ ! -e $root/config/ptyxis.json ]]
bash -ic '[[ $HAVIKSHELL_PROFILE == default ]]'
if command -v ptyxis >/dev/null; then
    astro-appearance
    term-theme current | grep 'Catppuccin Mocha'
    [[ $(gsettings get org.gnome.Ptyxis disable-padding) == true ]]
fi
printf 'y\n' | bash install.sh --developer
if command -v ptyxis >/dev/null; then
    astro-appearance
    term-theme current | grep campbell
fi
bash uninstall.sh
if command -v ptyxis >/dev/null; then
    [[ $(gsettings get "$profile" palette) == "'dracula'" ]]
    [[ $(gsettings get org.gnome.Ptyxis disable-padding) == true ]]
fi
echo 'Developer profile tests passed'
