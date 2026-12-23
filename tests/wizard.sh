#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export HOME="$sandbox"
unset DISPLAY WAYLAND_DISPLAY
bash install.sh --gui custom bash no no no no --dry-run > "$sandbox/gui"
grep -Eq 'Shells +bash$' "$sandbox/gui"
grep -Eq 'System packages +no$' "$sandbox/gui"
grep -q 'Preview only' "$sandbox/gui"
bash install.sh --gui developer both yes yes yes yes --dry-run | grep 'zsh bash' >/dev/null
if bash install.sh --gui custom bash invalid no no no --dry-run; then exit 1; fi
[[ ! -e $HOME/.local ]]
printf 'oops\n1\nn\n' | bash install.sh > "$sandbox/cancel"
grep -q 'Please use' "$sandbox/cancel"
grep -q 'Cancelled' "$sandbox/cancel"
printf '2\nq\n' | bash install.sh > "$sandbox/quit"
grep -q 'Cancelled' "$sandbox/quit"
printf '\n' | bash install.sh --dry-run > "$sandbox/plan"
grep -q 'bash zsh' "$sandbox/plan"
[[ ! -e $HOME/.local ]]
. ./platform.sh
detect_platform
for option in 2 3; do
    {
        printf '2\n%s\n' "$option"
        if [[ $manager != portable && -n $admin ]]; then printf 'n\n'; fi
        printf 'n\nn\ny\n'
    } | bash install.sh > "$sandbox/output"
    if [[ $option == 2 ]]; then
        grep -q '# astro-shell' "$HOME/.bashrc"
        [[ ! -e $HOME/.zshrc ]]
    else
        ! grep -q '# astro-shell' "$HOME/.bashrc" || exit 1
        grep -q '# astro-shell' "$HOME/.zshrc"
    fi
done
bash uninstall.sh
echo 'Wizard tests passed'
