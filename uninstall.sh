#!/usr/bin/env bash
set -euo pipefail
target="$HOME/.local/share/astro-shell"
[[ -f $target/.managed && ! -L $target ]] || { echo 'No managed installation found.'; exit 1; }
for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
    if [[ -f $rc && ! -L $rc ]]; then
        sed -i '\|^\[ ! -r "\$HOME/.local/share/astro-shell/config/init\..*" # astro-shell$|d' "$rc"
    fi
done
fonts="$HOME/.local/share/fonts/AstroShell"
if [[ $(readlink "$fonts" || :) == "$target/fonts" ]]; then unlink "$fonts"; fi
if [[ -f $HOME/.local/state/astro-shell/appearance.json ]]; then
    "$target/bin/astro-appearance" --restore
fi
dest=$(mktemp -d "$HOME/.local/state/astro-shell/removed.XXXXXXXX")
mv "$target" "$dest/"
echo "Files archived in $dest. System packages kept."
echo 'Open a new terminal tab to finish uninstalling. Existing tabs may still have HavikShell commands loaded.'
