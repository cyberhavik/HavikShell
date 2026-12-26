[[ $- == *i* ]] || return 0
export ASTRO_ROOT="$HOME/.local/share/astro-shell"
export HAVIKSHELL_PROFILE=default
[[ ! -f "$ASTRO_ROOT/config/ptyxis.json" ]] || export HAVIKSHELL_PROFILE=developer
export STARSHIP_CONFIG="$ASTRO_ROOT/config/starship.toml"
# ==============================================================================
# ASTRO FUTURISTIC BASH CONFIGURATION (~/.bashrc)
# ==============================================================================

# Load Deno environment if present
[[ -f "$HOME/.deno/env" ]] && . "$HOME/.deno/env"

# Build & deduplicate PATH
export PATH="$HOME/.local/bin:$HOME/bin:$HOME/.cargo/bin:$HOME/.spicetify:$PATH"
astro_dedup_path() {
    local new_path=""
    local IFS=":"
    local dir
    for dir in $PATH; do
        [[ -z "$dir" ]] && continue
        case ":$new_path:" in
            *":$dir:"*) ;;
            *) new_path="${new_path:+$new_path:}$dir" ;;
        esac
    done
    PATH="$new_path"
}
astro_dedup_path
unset -f astro_dedup_path
export PATH

# Load NVM if present
export NVM_DIR="$HOME/.nvm"
[[ -s "$NVM_DIR/nvm.sh" ]] && \. "$NVM_DIR/nvm.sh"
[[ -s "$NVM_DIR/bash_completion" ]] && \. "$NVM_DIR/bash_completion"

# Ensure any legacy in-memory update function is cleared
unset -f update 2>/dev/null || true

# Only run interactive features in interactive shells
[[ $- == *i* ]] || return 0

source "$ASTRO_ROOT/config/bashrc"

# FZF Configuration & Keybindings
source "$ASTRO_ROOT/config/fzf.sh"
export PATH="$ASTRO_ROOT/bin:$PATH"
if command -v fzf >/dev/null; then
    if _bindings=$(fzf --bash 2>/dev/null); then
        eval "$_bindings"
    else
        for _file in /usr/share/fzf/shell/key-bindings.bash /usr/share/doc/fzf/examples/key-bindings.bash /usr/share/fzf/key-bindings.bash; do
            [[ -r "$_file" ]] && { source "$_file"; break; }
        done
        unset _file
    fi
    unset _bindings
fi
# Starship Prompt & Zoxide Navigation
if [[ "${TERM:-dumb}" != "dumb" ]] && command -v starship >/dev/null 2>&1; then
    source "$ASTRO_ROOT/config/prompt.sh" bash
fi
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init bash)"
fi

# Shared Astro Custom Commands & Help Center
if [[ -f "$ASTRO_ROOT/config/commands.sh" ]]; then
    source "$ASTRO_ROOT/config/commands.sh"
fi

_astro_picker() {
    local line
    line=$("$ASTRO_ROOT/bin/astro-cmd-db" --list | fzf --query="$READLINE_LINE" --prompt='Find Command ❯ ' --preview='"$ASTRO_ROOT/bin/astro-cmd-db" --preview {}') || return
    READLINE_LINE=$(printf '%s' "$line" | awk -F'│' '{gsub(/^[ \t]+|[ \t]+$/, "", $2);print $2}')
    READLINE_POINT=${#READLINE_LINE}
}
bind -x '"\C-g":_astro_picker' 2>/dev/null
if command -v pay-respects >/dev/null; then
    eval "$(pay-respects bash --alias f)"
    alias love='f'
fi
