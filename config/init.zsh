[[ $- == *i* ]] || return 0
export ASTRO_ROOT="$HOME/.local/share/astro-shell"
export HAVIKSHELL_PROFILE=default
[[ ! -f "$ASTRO_ROOT/config/ptyxis.json" ]] || export HAVIKSHELL_PROFILE=developer
export STARSHIP_CONFIG="$ASTRO_ROOT/config/starship.toml"
# ==============================================================================
# ASTRO FUTURISTIC ZSH CONFIGURATION (~/.zshrc)
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. Environment & Deduplicated PATH
# ------------------------------------------------------------------------------
export HOSTNAME="${HOSTNAME:-${HOST:-$(hostname 2>/dev/null || echo fedora)}}"

# Load Deno environment if present
[[ -f "$HOME/.deno/env" ]] && . "$HOME/.deno/env"

typeset -U path PATH
path=(
    "$HOME/.local/bin"
    "$HOME/bin"
    "$HOME/.cargo/bin"
    "$HOME/.spicetify"
    $path
)
export PATH

# Load NVM (Node Version Manager)
export NVM_DIR="$HOME/.nvm"
[[ -s "$NVM_DIR/nvm.sh" ]] && \. "$NVM_DIR/nvm.sh"
[[ -s "$NVM_DIR/bash_completion" ]] && \. "$NVM_DIR/bash_completion"

# Clear any legacy update function so ~/.local/bin/update is used cleanly
unfunction update 2>/dev/null || true

# ------------------------------------------------------------------------------
# 2. History & Smart Directory Navigation Options
# ------------------------------------------------------------------------------
source "$ASTRO_ROOT/config/zshrc"

# 5. FZF (Fuzzy Finder) & Zoxide Smart Navigation
# ------------------------------------------------------------------------------
source "$ASTRO_ROOT/config/fzf.sh"

export PATH="$ASTRO_ROOT/bin:$PATH"
if command -v fzf >/dev/null; then
    if _bindings=$(fzf --zsh 2>/dev/null); then
        eval "$_bindings"
    else
        for _file in /usr/share/fzf/shell/key-bindings.zsh /usr/share/doc/fzf/examples/key-bindings.zsh /usr/share/fzf/key-bindings.zsh; do
            [[ -r "$_file" ]] && { source "$_file"; break; }
        done
        unset _file
    fi
    unset _bindings
fi
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh)"
fi

# ------------------------------------------------------------------------------
# 6. Starship Prompt & VTE / Ptyxis Working Directory Tracking
# ------------------------------------------------------------------------------
if [[ "${TERM:-dumb}" != "dumb" ]] && command -v starship >/dev/null 2>&1; then
    source "$ASTRO_ROOT/config/prompt.sh" zsh
fi

# Ensure VTE OSC 7 working directory reporting is active so opening terminals
# inside folders or new tabs always preserves the exact current directory
autoload -Uz add-zsh-hook

astro_terminal_Integration() {
    # Emit OSC 7 current working directory for Ptyxis / VTE / GNOME Terminal
    if declare -f __vte_osc7 >/dev/null 2>&1; then
        __vte_osc7
    elif [[ -x /usr/libexec/vte-urlencode-cwd ]]; then
        printf "\e]7;file://%s%s\e\\" "${HOSTNAME}" "$(/usr/libexec/vte-urlencode-cwd)"
    else
        printf "\e]7;file://%s%s\e\\" "${HOSTNAME}" "${PWD}"
    fi
    # Set clean window title showing HavikShell & current directory
    if [[ $HAVIKSHELL_PROFILE == developer ]]; then
        print -Pn '\e]0;%n ◈ %~\a'
    else
        print -Pn '\e]0;HavikShell ◈ %~\a'
    fi
}

add-zsh-hook precmd astro_terminal_Integration
add-zsh-hook chpwd  astro_terminal_Integration

# ------------------------------------------------------------------------------
# 7. Astro Custom Commands & Interactive Help System
# ------------------------------------------------------------------------------
if [[ -f "$ASTRO_ROOT/config/commands.sh" ]]; then
    source "$ASTRO_ROOT/config/commands.sh"
fi

# Bind Ctrl+G to open the Interactive Command & Error Finder Palette directly
_astro_cmd_palette_widget() {
    local selected selected_cmd
    selected=$("$ASTRO_ROOT/bin/astro-cmd-db" --list | fzf \
        --query="$BUFFER" \
        --height=85% \
        --layout=reverse \
        --border=rounded \
        --prompt="Find Command ❯ " \
        --header="Type task or error (e.g. 'port', 'disk', 'error', 'wifi') │ ENTER = Insert command" \
        --preview='"$ASTRO_ROOT/bin/astro-cmd-db" --preview {}' \
        --preview-window='right:52%:border-left:wrap')
    if [[ -n "$selected" ]]; then
        selected_cmd=$(printf '%s' "$selected" | awk -F'│' '{gsub(/^[ \t]+|[ \t]+$/, "", $2); print $2}')
        BUFFER="$selected_cmd"
        CURSOR=${#BUFFER}
    fi
    zle reset-prompt
}
zle -N _astro_cmd_palette_widget
bindkey '^G' _astro_cmd_palette_widget

# ------------------------------------------------------------------------------
# 7b. pay-respects — Automatic Command Correction (Rust replacement for thefuck)
#     f / love   : Suggest & run fix for the previous failed command
#     Ctrl+X ^X  : Auto-correct current command directly on the prompt
# ------------------------------------------------------------------------------
if command -v pay-respects >/dev/null 2>&1; then
    eval "$(pay-respects zsh --alias f)"
    alias love='f'
fi

# ------------------------------------------------------------------------------
# 8. Zsh Autosuggestions (Ghost Text Suggestions from History & Completion)
# ------------------------------------------------------------------------------
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=242'
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
ZSH_AUTOSUGGEST_USE_ASYNC=1

for _plugin in "$ASTRO_ROOT/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh; do
    [[ -r "$_plugin" ]] || continue
    source "$_plugin"
    # Accept autosuggestion with Ctrl+Space (in addition to Right Arrow / End)
    bindkey '^ ' autosuggest-accept
    break
done

# ------------------------------------------------------------------------------
# 9. Astro Zsh Syntax Highlighting (MUST be loaded LAST)
# ------------------------------------------------------------------------------
source "$ASTRO_ROOT/config/highlighting.zsh"

for _plugin in "$ASTRO_ROOT/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
    [[ -r "$_plugin" ]] || continue
    source "$_plugin"
    break
done
unset _plugin
