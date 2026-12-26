#!/usr/bin/env bash
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd)
. "$src/platform.sh"
. "$src/wizard.sh"
detect_platform
target="$HOME/.local/share/astro-shell"
state="$HOME/.local/state/astro-shell"
fonts="$HOME/.local/share/fonts/AstroShell"
accent='' plain=''
if [[ -t 1 && -z ${NO_COLOR:-} && ${TERM:-dumb} != dumb ]]; then
    accent=$'\033[1;36m'; plain=$'\033[0m'
fi
mode=ask
dry=no
apps=no
desktop_plan=()
# The desktop client reviews these same validated choices with --dry-run first.
if [[ ${1:-} == --gui ]]; then
    [[ $# == 7 || ( $# == 8 && $8 == --dry-run ) ]] || exit 2
    case $2 in default|developer|custom) mode=$2 ;; *) exit 2 ;; esac
    case $3 in bash|zsh|both) ;; *) exit 2 ;; esac
    for value in "$4" "$5" "$6" "$7"; do
        [[ $value == yes || $value == no ]] || exit 2
    done
    desktop_plan=("$3" "$4" "$5" "$6" "$7")
    shift 7
fi
for arg in "$@"; do
    case $arg in
        --default|--custom|--developer|--portable|--no-deps) mode=${arg#--} ;;
        --apps) apps=yes ;;
        --dry-run) dry=yes ;;
        --help|-h) echo 'Usage: bash install.sh [--default | --custom | --developer | --portable | --no-deps] [--apps] [--dry-run]'
            echo 'No options opens the wizard. --default installs without prompting.'
            echo '--developer selects Developer Personal Config and asks for confirmation.'
            echo '--portable skips the package manager. --no-deps also skips all downloads.'
            echo '--apps also installs the desktop app collection from Flathub.'
            echo '--dry-run shows the plan without making changes.'; exit 0 ;;
        *) echo "Unknown option $arg. Use --help." >&2; exit 2 ;;
    esac
done
if (( EUID == 0 )) && [[ $dry == no ]]; then
    echo 'Use your regular account. Setup only asks for administrator rights for packages.' >&2; exit 1
fi
shells=(bash zsh)
packages=yes downloads=yes appearance=no media=no
if [[ $manager == portable || ! $admin ]]; then packages=no; fi
if [[ -n ${WAYLAND_DISPLAY:-}${DISPLAY:-} && -z ${SSH_CONNECTION:-} ]]; then
    appearance=$packages
    media=$packages
fi
confirm=no
banner
if [[ $mode == ask ]]; then choose_mode; confirm=yes; fi
if (( ${#desktop_plan[@]} )); then
    if [[ $mode == custom ]]; then
        if [[ ${desktop_plan[0]} != both ]]; then shells=("${desktop_plan[0]}"); fi
        if [[ $packages == yes ]]; then packages=${desktop_plan[1]}; fi
        downloads=${desktop_plan[2]}
        appearance=${desktop_plan[3]}
        media=${desktop_plan[4]}
        if [[ $packages == no ]]; then media=no; fi
    elif [[ $mode == developer ]]; then
        shells=(zsh bash)
    fi
else
case $mode in
    custom) customize; confirm=yes ;;
    developer) shells=(zsh bash); confirm=yes ;;
    portable) packages=no; media=no; appearance=no ;;
    no-deps) packages=no; media=no; appearance=no; downloads=no ;;
esac
fi
if [[ $downloads != yes ]]; then apps=no; fi
review
if [[ $apps == yes ]]; then
    echo 'Desktop apps from Flathub (large download, user installation):'
    "$src/bin/havik-apps" --list
fi
if [[ $dry == yes ]]; then echo 'Preview only. Nothing changed.'; exit 0; fi
if [[ $confirm == yes ]]; then
    yes_no 'Ready to install?' yes
    if [[ $choice == no ]]; then echo 'Cancelled. Nothing installed.'; exit 0; fi
fi
export media appearance apps
if [[ -e $target && ! -f $target/.managed || -L $target ]]; then
    echo "Refusing to replace unmanaged $target" >&2; exit 1
fi
for shell in "${shells[@]}"; do
    rc="$HOME/.${shell}rc"
    if [[ -L $rc || ( -e $rc && ! -f $rc ) ]]; then
        echo "Cannot safely edit $rc. Use a regular file." >&2; exit 1
    fi
done
if [[ $packages == yes ]]; then
    echo "Step 1 of 3 · Installing system tools with $manager"
    bash "$src/packages.sh" "${shells[@]}"
else echo 'Step 1 of 3 · Keeping system packages unchanged'; fi
echo 'Step 2 of 3 · Preparing personal tools'
mkdir -p "$HOME/.local/share" "$state" "$HOME/.local/share/fonts"
stage=$(mktemp -d "$HOME/.local/share/.astro.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
cp -R "$src"/{config,bin,extras,uninstall.sh,platform.sh,LICENSE} "$stage/"
# Copy only reviewed, versioned settings. Never read the installer's own dotfiles.
cp "$src"/profiles/developer/{bashrc,zshrc,fzf.sh,highlighting.zsh,starship.toml} "$stage/config/"
if [[ $mode == developer ]]; then
    cp "$src/profiles/developer/ptyxis.json" "$stage/config/"
fi
touch "$stage/.managed"
ln -s appimage "$stage/bin/AppImage"
ln -s u-streamgoat "$stage/bin/streamgoat"
if ! command -v bat >/dev/null && command -v batcat >/dev/null; then
    ln -s "$(command -v batcat)" "$stage/bin/bat"
fi
# Preserve a managed, possibly self-updated CLI even on offline reinstalls.
if [[ -x $target/bin/agy ]]; then cp -p "$target/bin/agy" "$stage/bin/"; fi
export PATH="$HOME/.local/bin:$PATH"
if [[ $downloads == yes ]]; then
    (cd "$stage"; bash "$src/assets.sh" "${shells[@]}")
elif [[ -f $target/.managed ]]; then
    for name in fzf zoxide starship pay-respects _pay-respects-module-100-runtime-rules uapp rpm-app rpm-installer universal-app-installer; do
        if [[ -e $target/bin/$name ]]; then cp -P "$target/bin/$name" "$stage/bin/"; fi
    done
    if [[ -d $target/plugins ]]; then cp -R "$target/plugins" "$stage/"; fi
    if [[ -d $target/fonts ]]; then cp -R "$target/fonts" "$stage/"; fi
fi
if [[ $apps == yes ]]; then
    "$stage/bin/havik-apps" --all || echo 'Some desktop apps were skipped. Retry with havik-apps --all.' >&2
fi
echo 'Step 3 of 3 · Saving backups and connecting your shells'
backup=$(mktemp -d "$state/backup.XXXXXXXX")
for rc in .bashrc .zshrc; do
    if [[ -f $HOME/$rc ]]; then cp -p "$HOME/$rc" "$backup/$rc"; fi
done
if [[ -d $target ]]; then mv "$target" "$backup/previous"; fi
if ! mv "$stage" "$target"; then
    if [[ -d $backup/previous ]]; then mv "$backup/previous" "$target"; fi
    exit 1
fi
trap - EXIT
for shell in bash zsh; do
    rc="$HOME/.${shell}rc"
    hook="[ ! -r \"\$HOME/.local/share/astro-shell/config/init.$shell\" ] || . \"\$HOME/.local/share/astro-shell/config/init.$shell\" # astro-shell"
    if [[ " ${shells[*]} " != *" $shell "* ]]; then
        if [[ -f $rc && ! -L $rc ]] && grep -Fqx "$hook" "$rc"; then
            sed -i '\|^\[ ! -r "\$HOME/.local/share/astro-shell/config/init\..*" # astro-shell$|d' "$rc"
        fi
        continue
    fi
    if ! grep -Fqx "$hook" "$rc" 2>/dev/null; then
        printf '\n%s\n' "$hook" >> "$rc"
    fi
done
if [[ -d $target/fonts && ! -e $fonts && ! -L $fonts ]]; then
    ln -s "$target/fonts" "$fonts"
    if command -v fc-cache >/dev/null; then fc-cache -f "$fonts" || true; fi
fi
if [[ $appearance == yes ]] && command -v ptyxis >/dev/null; then
    touch "$target/.appearance-pending"
    if [[ -n ${DBUS_SESSION_BUS_ADDRESS:-} ]] && "$target/bin/astro-appearance"; then
        rm -f "$target/.appearance-pending"
    fi
fi
export PATH="$target/bin:$PATH"
printf '\n%sBoop! HavikShell is installed.%s\nBackups: %s\n' "$accent" "$plain" "$backup"
for tool in "${shells[@]}" fzf starship python3 zoxide; do
    command -v "$tool" >/dev/null || echo "Missing $tool. Install it with your distribution's package manager for full functionality."
done
if [[ $appearance == yes ]] && ! command -v ptyxis >/dev/null; then
    echo 'Ptyxis is unavailable. Choose your colors and font in your terminal preferences.'
fi
start_shell=${shells[0]}
if ! command -v "$start_shell" >/dev/null && [[ $mode == developer ]]; then start_shell=bash; fi
echo "Open a new terminal or run $start_shell to start."
echo "Type havikshell for help. Press Ctrl+G to find commands or Ctrl+R to search history."
if [[ $appearance == yes ]]; then echo 'Open Ptyxis and type term-theme to browse colors.'; fi
echo "Undo setup with bash ~/.local/share/astro-shell/uninstall.sh"
