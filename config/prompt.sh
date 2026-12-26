# Starship embeds its executable path in the prompt and timing hooks. Open
# shells retain those hooks after uninstall.sh archives the managed directory.
_astro_starship() {
    if [[ -x $ASTRO_ROOT/bin/starship ]]; then
        "$ASTRO_ROOT/bin/starship" "$@"
    elif [[ $1 == time ]]; then
        # Bash evaluates the result as an integer before every command.
        printf '0'
    elif [[ $1 == prompt && ${2:-} != --right ]]; then
        printf '$ '
    fi
}

if [[ -x $ASTRO_ROOT/bin/starship ]]; then
    _astro_init=$(starship init "$1" --print-full-init)
    _astro_exe="$ASTRO_ROOT/bin/starship"
    eval "${_astro_init//"$_astro_exe"/_astro_starship}"
    unset _astro_init _astro_exe
else
    eval "$(starship init "$1")"
fi
