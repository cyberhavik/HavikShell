# ==============================================================================
# HAVIKSHELL — CUSTOM COMMANDS & HELP ENGINE
# Shared between Zsh (~/.zshrc) and Bash (~/.bashrc)
# ==============================================================================

# Helper to check if an argument is a help flag (-h, --h, --help, help)
_astro_is_help_flag() {
    case "${1:-}" in
        -h|--h|--help|help) return 0 ;;
        *) return 1 ;;
    esac
}

# Resolve external executables even when a shell function has the same name.
_astro_binary() {
    if [[ -n ${ZSH_VERSION:-} ]]; then whence -p "$1"; else type -P "$1"; fi
}

_astro_require() {
    local tool
    for tool in "$@"; do
        if ! _astro_binary "$tool" >/dev/null; then
            printf 'HavikShell needs %s. Install it or rerun setup with the relevant tools enabled.\n' "$tool" >&2
            return 127
        fi
    done
}

_astro_remind() {
    local dir="${XDG_STATE_HOME:-$HOME/.local/state}/astro-shell/reminders"
    [[ -t 0 && ! -e "$dir/$1" ]] || return 0
    printf '%s\n' "$2" >&2
    mkdir -p "$dir" && touch "$dir/$1"
}

# ==============================================================================
# 1. EXISTING CUSTOM COMMANDS (Preserved & Enhanced with -h / --h / --help)
# ==============================================================================

# --- Web Search via DuckDuckGo (ddgr) ---
search() {
    if [[ $# -eq 0 ]] || _astro_is_help_flag "${1:-}"; then
        printf '\033[1;36m╭──────────────────────────────────────────────────────────────╮\033[0m\n'
        printf '\033[1;36m│\033[0m  \033[1;35msearch\033[0m — Terminal Web Search via DuckDuckGo (ddgr)          \033[1;36m│\033[0m\n'
        printf '\033[1;36m╰──────────────────────────────────────────────────────────────╯\033[0m\n'
        printf '  \033[1;33mUsage:\033[0m   search <query> [ddgr options]\n'
        printf '  \033[1;33mFlags:\033[0m   -h, --h, --help    Show this help message\n'
        printf '           -n N               Show N results per page\n'
        printf '           -w SITE            Search within a specific site\n\n'
        printf '  \033[1;32mExamples:\033[0m\n'
        printf '    search fedora 44 release notes\n'
        printf '    search -w github.com rust terminal tools\n'
        [[ $# -eq 0 ]] && return 1 || return 0
    fi
    _astro_require ddgr || return 127
    ddgr "$@"
}

# --- YouTube Interactive Search & Player (yt-dlp + fzf + chafa + mpv) ---
yt() {
    if [[ $# -eq 0 ]] || _astro_is_help_flag "${1:-}"; then
        printf '\033[1;36m╭──────────────────────────────────────────────────────────────╮\033[0m\n'
        printf '\033[1;36m│\033[0m  \033[1;35myt\033[0m — Interactive YouTube Search, Thumbnail Preview & MPV    \033[1;36m│\033[0m\n'
        printf '\033[1;36m╰──────────────────────────────────────────────────────────────╯\033[0m\n'
        printf '  \033[1;33mUsage:\033[0m   yt <search query>\n'
        printf '  \033[1;33mFlags:\033[0m   -h, --h, --help    Show this help message\n\n'
        printf '  \033[1;33mDescription:\033[0m\n'
        printf '    Searches YouTube using yt-dlp, displays an interactive FZF menu\n'
        printf '    with live Chafa terminal thumbnail previews, and streams the\n'
        printf '    selected video directly in MPV.\n\n'
        printf '  \033[1;32mExample:\033[0m\n'
        printf '    yt lofi hip hop radio\n'
        [[ $# -eq 0 ]] && return 1 || return 0
    fi

    _astro_require yt-dlp fzf chafa curl mpv || return 127
    local query="$*"
    local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/astro-yt"
    mkdir -p "$cache_dir"

    yt-dlp "ytsearch10:$query" \
        --flat-playlist \
        --print "%(id)s	%(title)s	%(thumbnail)s" |
    fzf \
        --delimiter=$'\t' \
        --with-nth=2 \
        --height=85% \
        --layout=reverse \
        --border=rounded \
        --prompt="YouTube ❯ " \
        --pointer="▶" \
        --marker="◆" \
        --preview-window='right:45%:border-left' \
        --preview='
            id=$(echo {} | cut -f1)
            thumb=$(echo {} | cut -f3)
            cache="$HOME/.cache/astro-yt/${id}.jpg"

            if [[ ! -s "$cache" ]]; then
                curl -L -s --max-time 8 "$thumb" -o "$cache"
            fi

            if [[ -s "$cache" ]]; then
                chafa \
                    --format symbols \
                    --colors 256 \
                    --size "${FZF_PREVIEW_COLUMNS}x${FZF_PREVIEW_LINES}" \
                    "$cache"
            else
                printf "\033[2J"
                printf "\n  Thumbnail unavailable\n"
            fi
        ' |
    cut -f1 |
    xargs -r -I{} mpv "https://www.youtube.com/watch?v={}"
}

# --- Spotify Desktop Launcher ---
spotify() {
    if _astro_is_help_flag "${1:-}"; then
        printf '\033[1;36m╭──────────────────────────────────────────────────────────────╮\033[0m\n'
        printf '\033[1;36m│\033[0m  \033[1;35mspotify\033[0m — Launch Spotify Desktop Client in Background       \033[1;36m│\033[0m\n'
        printf '\033[1;36m╰──────────────────────────────────────────────────────────────╯\033[0m\n'
        printf '  \033[1;33mUsage:\033[0m   spotify [URI_OR_ARGS]\n'
        printf '  \033[1;33mFlags:\033[0m   -h, --h, --help    Show this help message\n\n'
        printf '  \033[1;32mExample:\033[0m\n'
        printf '    spotify\n'
        return 0
    fi
    _astro_launch_flatpak spotify Spotify "$@"
}

# --- GDM Lock Screen Wallpaper Manager ---
lockwall() {
    if [[ -x "$ASTRO_ROOT/bin/lockwall" ]]; then
        "$ASTRO_ROOT/bin/lockwall" "$@"
    elif [[ -x "/usr/local/bin/set-gdm-wallpaper" ]]; then
        if [[ $# -eq 0 ]] || _astro_is_help_flag "${1:-}"; then
            echo "Usage: lockwall [OPTIONS] /path/to/image"
            echo "       lockwall --uninstall"
            return 0
        fi
        sudo /usr/local/bin/set-gdm-wallpaper "$@"
    else
        echo "Error: lockwall script not found in $ASTRO_ROOT/bin/lockwall"
        return 1
    fi
}

# --- Wrapper for astro-claude to also accept --h ---
astro-claude() {
    _astro_require astro-claude || return 127
    if [[ ${1:-} == --h ]]; then shift; set -- --help "$@"; fi
    if ! _astro_is_help_flag "${1:-}"; then
        _astro_remind astro-claude 'Sign in through Claude Code if prompted.'
    fi
    builtin command astro-claude "$@"
}

# --- Wrapper for sofia to also accept --h ---
sofia() {
    _astro_require sofia || return 127
    if [[ ${1:-} == --h ]]; then shift; set -- --help "$@"; fi
    if ! _astro_is_help_flag "${1:-}"; then
        _astro_remind sofia 'For GitHub features, sign in with gh auth login --web if needed.'
    fi
    builtin command sofia "$@"
}

# --- Wrapper for spotdl to also accept --h ---
spotdl() {
    _astro_require spotdl || return 127
    if [[ ${1:-} == --h ]]; then shift; set -- --help "$@"; fi
    if ! _astro_is_help_flag "${1:-}"; then
        _astro_remind spotdl 'For private Spotify content, use spotdl --user-auth to sign in through your browser.'
    fi
    builtin command spotdl "$@"
}

_astro_agy_auth() {
    local cli=$1 rc
    if "$cli" login --status >/dev/null 2>&1; then return 0; else rc=$?; fi
    if [[ $rc != 1 || ! -t 0 || ! -t 2 ]]; then
        echo 'Antigravity needs sign-in. Run agy login or agy login --no-browser in a terminal.' >&2
        return "$rc"
    fi
    if [[ -n ${DISPLAY:-}${WAYLAND_DISPLAY:-} && -z ${SSH_CONNECTION:-} ]] && _astro_binary xdg-open >/dev/null; then
        echo 'Sign in to Antigravity in your browser. If it does not open, run agy login --no-browser.' >&2
        "$cli" login >&2 || return $?
    else
        echo 'Open the Antigravity sign-in link in a browser and follow the instructions.' >&2
        "$cli" login --no-browser >&2 || return $?
    fi
    "$cli" login --status >/dev/null 2>&1 || {
        echo 'Sign-in incomplete. Retry with agy login.' >&2
        return 1
    }
}

# --- agy: Antigravity AI Inline Normal-Terminal Command (with on/off toggle) ---
agy() {
    local state_dir="$HOME/.config/astro-shell"
    local state_file="$state_dir/agy_state"
    mkdir -p "$state_dir"

    # Default state is ON unless explicitly turned OFF
    local current_state="on"
    if [[ -f "$state_file" ]]; then
        current_state=$(<"$state_file")
    fi

    local status_badge cli
    cli=$(_astro_binary agy) || cli=''
    if [[ -z $cli ]]; then
        status_badge='Not installed. Run astro-install-agy'
    elif [[ "$current_state" == "off" ]]; then
        status_badge='\033[1;31m● OFF\033[0m'
    else
        status_badge='\033[1;32m● ON (Normal Terminal Mode)\033[0m'
    fi

    # Show inline help card when called with no arguments or -h / --h / --help / help
    if [[ $# -eq 0 ]] || _astro_is_help_flag "${1:-}"; then
        printf '\033[1;36m╭──────────────────────────────────────────────────────────────────────╮\033[0m\n'
        printf '\033[1;36m│\033[0m  \033[1;35magy\033[0m — Antigravity AI in Your Normal Terminal (No Fullscreen TUI)   \033[1;36m│\033[0m\n'
        printf '\033[1;36m╰──────────────────────────────────────────────────────────────────────╯\033[0m\n'
        printf '  \033[1;33mStatus:\033[0m  %b\n\n' "$status_badge"
        if [[ $# == 0 && -n $cli && $current_state != off ]]; then
            echo '  Run agy on to check sign-in and open your browser if needed.'
        fi
        printf '  \033[1;33mUsage:\033[0m   agy "<question or task>"     Get AI output directly in terminal\n'
        printf '           agy on                       Turn ON Antigravity terminal command\n'
        printf '           agy off                      Turn OFF Antigravity terminal command\n'
        printf '           agy status                   Check whether Antigravity is ON or OFF\n'
        printf '           agy -c "<follow-up>"         Continue your last conversation inline\n'
        printf '           agy login                    Sign in using your browser (or --no-browser)\n'
        printf '           agy logout                   Sign out of Antigravity\n'
        printf '           agy tui                      Open original fullscreen TUI (optional)\n'
        printf '  \033[1;33mFlags:\033[0m   -h, --h, --help              Show this help message\n\n'
        printf '  \033[1;32mExamples:\033[0m\n'
        printf '    agy on\n'
        printf '    agy "How do I create 10 files in Bash?"\n'
        printf '    agy -c "now show how to delete them safely"\n'
        printf '    agy off\n'
        return 0
    fi

    case "${1:-}" in
        off|disable|stop)
            printf 'off' > "$state_file" || return 1
            # Disable future requests without terminating other sessions.
            printf '\033[1;31m✦ Antigravity CLI is now OFF\033[0m\n'
            printf '  Run \033[1;32magy on\033[0m anytime to enable it again.\n'
            return 0
            ;;
        status)
            if [[ -n $cli && $current_state != off ]] && ! "$cli" login --status >/dev/null 2>&1; then
                status_badge='Sign-in required. Run agy login'
            fi
            printf '  \033[1;33mAntigravity Status:\033[0m %b\n' "$status_badge"
            return 0
            ;;
    esac
    if [[ -z $cli ]]; then
        echo 'Antigravity CLI is missing. Run astro-install-agy, then retry.' >&2
        return 127
    fi
    case "$1" in
        on|enable|start)
            _astro_agy_auth "$cli" || return $?
            printf 'on' > "$state_file" || return 1
            echo 'Antigravity CLI is ON and signed in.'
            return 0 ;;
        login|logout|--version|-v|update|install|changelog)
            "$cli" "$@"
            return $? ;;
    esac
    if [[ "$current_state" == off ]]; then
        echo 'Antigravity is OFF. Run agy on to enable it.' >&2
        return 1
    fi
    case "$1" in
        acp|agent|agents|agentview|conversations|mcp|mic-serve|models|plugin|plugins|remote-control|server|usage)
            "$cli" "$@"
            return $? ;;
    esac
    _astro_agy_auth "$cli" || return $?
    case "$1" in
        tui|--tui) shift; "$cli" "$@"; return $? ;;
    esac

    # Separate optional CLI flags from the prompt text so everything runs inline with -p
    local -a agy_flags=()
    local -a prompt_words=()
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -p|--print|--prompt)
                shift
                ;;
            -c|--continue|--dangerously-skip-permissions|--disable-slash-commands|--new-project|--remote-agent|--remote-control|--sandbox)
                agy_flags+=("$1")
                shift
                ;;
            --add-dir|--agent|--conversation|-r|--resume|--effort|--input-format|--json-schema|--log-file|--mode|--model|--output-format|--print-timeout|--project|--settings)
                agy_flags+=("$1")
                if [[ $# -gt 1 ]]; then
                    agy_flags+=("$2")
                    shift 2
                else
                    shift
                fi
                ;;
            --*=*)
                agy_flags+=("$1")
                shift
                ;;
            *)
                prompt_words+=("$1")
                shift
                ;;
        esac
    done

    local prompt_text="${prompt_words[*]}"
    if [[ -z "$prompt_text" ]]; then
        "$cli" "${agy_flags[@]}" -p
    else
        "$cli" "${agy_flags[@]}" -p "$prompt_text"
    fi
}

# --- Universal Desktop & Flatpak Application Launchers ---
_astro_launch_flatpak() {
    local cmd_name="$1"
    local app_id app_title="$2"
    shift 2
    [[ $cmd_name != whatsapp ]] || cmd_name=whatsie
    app_id=$(awk -v name="$cmd_name" '$1 == name {print $2; exit}' "$ASTRO_ROOT/config/apps.txt") || return 1
    [[ -n $app_id ]] || return 1
    if _astro_is_help_flag "${1:-}"; then
        printf '\033[1;36m╭──────────────────────────────────────────────────────────────╮\033[0m\n'
        printf '\033[1;36m│\033[0m  \033[1;35m%-12s\033[0m — Launch %-37s \033[1;36m│\033[0m\n' "$cmd_name" "$app_title"
        printf '\033[1;36m╰──────────────────────────────────────────────────────────────╯\033[0m\n'
        printf '  \033[1;33mUsage:\033[0m   %s [ARGS_OR_URL_OR_FILE]\n' "$cmd_name"
        printf '  \033[1;33mFlatpak:\033[0m %s\n' "$app_id"
        printf '  \033[1;33mFlags:\033[0m   -h, --h, --help    Show this help message\n'
        return 0
    fi
    local native
    native=$(_astro_binary "$cmd_name") || native=''
    if [[ $cmd_name == chrome && -z $native ]]; then native=$(_astro_binary google-chrome) || native=''; fi
    if [[ -z $native ]]; then
        _astro_require flatpak || return 127
        if ! flatpak info "$app_id" >/dev/null 2>&1; then
            local answer
            echo "$app_title is missing. Run havik-apps $cmd_name to install it." >&2
            [[ -t 0 && -t 2 ]] || return 127
            printf 'Install from Flathub for this user now? [y/N] ' >&2
            IFS= read -r answer || return 1
            case "$answer" in
                y|Y|yes|YES) "$ASTRO_ROOT/bin/havik-apps" "$cmd_name" || return $? ;;
                *) return 127 ;;
            esac
        fi
    fi
    case "$app_id" in
        com.spotify.Client|com.discordapp.Discord|com.protonvpn.www|com.ktechpit.whatsie|com.stremio.Stremio)
            _astro_remind "$app_id" "Complete sign-in in $app_title if prompted." ;;
    esac
    if [[ -n $native ]]; then
        ("$native" "$@" >/dev/null &)
    else
        (flatpak run "$app_id" "$@" >/dev/null &)
    fi
}

chrome()        { _astro_launch_flatpak "chrome" "Google Chrome Browser"          "$@"; }
google-chrome() { _astro_launch_flatpak "chrome" "Google Chrome Browser"          "$@"; }
brave()         { _astro_launch_flatpak "brave" "Brave Web Browser"              "$@"; }
discord()       { _astro_launch_flatpak "discord" "Discord Desktop Client"         "$@"; }
vlc()           { _astro_launch_flatpak "vlc" "VLC Media Player"               "$@"; }
obs()           { _astro_launch_flatpak "obs" "OBS Studio"                     "$@"; }
stremio()       { _astro_launch_flatpak "stremio" "Stremio Media Center"           "$@"; }
protonvpn()     { _astro_launch_flatpak "protonvpn" "Proton VPN Client"              "$@"; }
whatsie()       { _astro_launch_flatpak "whatsie" "Whatsie (WhatsApp Client)"      "$@"; }
whatsapp()      { _astro_launch_flatpak "whatsapp" "Whatsie (WhatsApp Client)"      "$@"; }
bottles()       { _astro_launch_flatpak "bottles" "Bottles Wine Manager"           "$@"; }
flatseal()      { _astro_launch_flatpak "flatseal" "Flatseal Permissions Manager"   "$@"; }
bazaar()        { _astro_launch_flatpak "bazaar" "Bazaar App Store"               "$@"; }
notes()         { _astro_launch_flatpak "notes" "Notes Desktop App"              "$@"; }

# Google ships the IDE separately from the Antigravity desktop app and agy.
_astro_ide_launcher() {
    local root="$HOME/.local/share/antigravity-ide"
    if [[ -x "$root/bin/antigravity-ide" ]]; then
        printf '%s\n' "$root/bin/antigravity-ide"
    elif [[ -x "$root/antigravity-ide" ]]; then
        printf '%s\n' "$root/antigravity-ide"
    else
        _astro_binary antigravity-ide
    fi
}

antigravity() {
    if _astro_is_help_flag "${1:-}"; then
        echo 'Usage: antigravity [options] [folder_or_file]'
        echo 'Open Google Antigravity IDE. Use antigravity . for the current folder.'
        return 0
    fi
    local ide answer
    if ! ide=$(_astro_ide_launcher); then
        echo 'Antigravity IDE is missing. Run update-antigravity --ide to install it.' >&2
        [[ -t 0 && -t 2 ]] || return 127
        printf 'Download and install Antigravity IDE from Google for this user? [y/N] ' >&2
        IFS= read -r answer || return 1
        case "$answer" in
            y|Y|yes|YES) "$ASTRO_ROOT/bin/update-antigravity" --ide || return $? ;;
            *) return 127 ;;
        esac
        ide=$(_astro_ide_launcher) || {
            echo 'Antigravity IDE launcher unavailable after installation.' >&2
            return 127
        }
    fi
    _astro_remind antigravity-ide 'Complete Google sign-in in Antigravity IDE if prompted.'
    if [[ $ide == "$HOME/.local/share/antigravity-ide/antigravity-ide" ]]; then
        ("$ide" "$@" &)
    else
        "$ide" "$@"
    fi
}

code() {
    _astro_launch_flatpak code "Visual Studio Code" "$@"
}

vscode() {
    code "$@"
}

# --- open: Open any folder, file, or URL in GNOME ---
open() {
    if _astro_is_help_flag "${1:-}"; then
        printf '\033[1;36m╭──────────────────────────────────────────────────────────────╮\033[0m\n'
        printf '\033[1;36m│\033[0m  \033[1;35mopen\033[0m — Open Any Folder, File, or URL in Default Desktop App \033[1;36m│\033[0m\n'
        printf '\033[1;36m╰──────────────────────────────────────────────────────────────╯\033[0m\n'
        printf '  \033[1;33mUsage:\033[0m   open [path_or_url]   (default: current folder ".")\n'
        printf '  \033[1;32mExample:\033[0m open .               (opens current folder in Files)\n'
        return 0
    fi
    _astro_require xdg-open || return 127
    (xdg-open "${1:-.}" >/dev/null 2>&1 &)
}

# ==============================================================================
# 2. IN-TERMINAL COMMAND FINDER, CHEATSHEETS & ERROR SOLVER (Zero Browser Needed)
# ==============================================================================

# --- cmd: Interactive Command Finder by Task, Description, or Keyword ---
cmd() {
    if _astro_is_help_flag "${1:-}"; then
        printf '\033[1;36m╭──────────────────────────────────────────────────────────────╮\033[0m\n'
        printf '\033[1;36m│\033[0m  \033[1;35mcmd\033[0m — Interactive Terminal Command Finder (or \033[1;33mCtrl + G\033[0m)     \033[1;36m│\033[0m\n'
        printf '\033[1;36m╰──────────────────────────────────────────────────────────────╯\033[0m\n'
        printf '  \033[1;33mUsage:\033[0m   cmd [keyword or task description]\n'
        printf '  \033[1;33mHotkey:\033[0m  Press \033[1;32mCtrl + G\033[0m anytime to open the Command Palette!\n'
        printf '  \033[1;33mFlags:\033[0m   -h, --h, --help    Show this help message\n\n'
        printf '  \033[1;33mDescription:\033[0m\n'
        printf '    Searches all custom HavikShell commands, error-fixing recipes, and\n'
        printf '    installed Linux commands by what they do. Selecting a command\n'
        printf '    places it directly onto your terminal prompt ready to run!\n\n'
        printf '  \033[1;32mExamples:\033[0m\n'
        printf '    cmd                    # Open full interactive command search\n'
        printf '    cmd port               # Find commands related to network ports\n'
        printf '    cmd disk               # Find commands for disk space & cleanup\n'
        printf '    cmd wallpaper          # Find wallpaper commands\n'
        return 0
    fi

    local selected selected_cmd
    _astro_require fzf || return 127
    selected=$("$ASTRO_ROOT/bin/astro-cmd-db" --list | fzf \
        --query="${*:-}" \
        --height=85% \
        --layout=reverse \
        --border=rounded \
        --prompt="Find Command ❯ " \
        --header="Type what you want to do (e.g. 'port', 'disk', 'error', 'wifi', 'git') │ ENTER = Put on prompt" \
        --preview='"$ASTRO_ROOT/bin/astro-cmd-db" --preview {}' \
        --preview-window='right:52%:border-left:wrap')

    if [[ -n "$selected" ]]; then
        selected_cmd=$(printf '%s' "$selected" | awk -F'│' '{gsub(/^[ \t]+|[ \t]+$/, "", $2); print $2}')
        if [[ -n "${ZSH_VERSION:-}" ]]; then
            print -z "$selected_cmd"
        else
            printf '\n\033[1;32mCommand:\033[0m %s\n' "$selected_cmd"
            history -s "$selected_cmd" 2>/dev/null || true
        fi
    fi
}

# --- howto (alias tldr / cheat): Smart Command Finder & Natural-Language Search ---
howto() {
    "$ASTRO_ROOT/bin/astro-howto" "$@"
}
alias tldr='howto'
alias cheat='howto'

# --- fix: Smart Error Troubleshooter & Last-Command Fixer ---
fix() {
    local last_status="$?"
    if _astro_is_help_flag "${1:-}"; then
        printf '\033[1;36m╭──────────────────────────────────────────────────────────────╮\033[0m\n'
        printf '\033[1;36m│\033[0m  \033[1;35mfix\033[0m — Terminal Error Troubleshooter & Command Repair Tool   \033[1;36m│\033[0m\n'
        printf '\033[1;36m╰──────────────────────────────────────────────────────────────╯\033[0m\n'
        printf '  \033[1;33mUsage:\033[0m   fix                        Diagnose the last command you ran\n'
        printf '           fix <error or symptom>     Search fixes for a specific error\n'
        printf '  \033[1;33mFlags:\033[0m   -h, --h, --help            Show this help message\n\n'
        printf '  \033[1;32mExamples:\033[0m\n'
        printf '    fix                               # Analyze last command in history\n'
        printf '    fix port already in use           # Find command to free a port\n'
        printf '    fix permission denied             # Find permission/SELinux fixes\n'
        printf '    fix audio                         # Restart PipeWire/WirePlumber\n'
        printf '    fix dnf                           # Repair broken DNF packages\n'
        return 0
    fi

    # If user passed an error description, open the interactive command finder pre-filtered to it
    if [[ $# -gt 0 ]]; then
        cmd "$*"
        return 0
    fi

    # Otherwise, inspect the last command executed in history
    local last_cmd first_word
    if [[ -n "${ZSH_VERSION:-}" ]]; then
        last_cmd=$(fc -ln -1 2>/dev/null | sed 's/^[ \t]*//')
    else
        last_cmd=$(fc -ln -2 -2 2>/dev/null | sed 's/^[ \t]*//')
    fi
    first_word=$(printf '%s' "$last_cmd" | awk '{print $1}')

    printf '\n\033[1;36m╭──────────────────────────────────────────────────────────────────────╮\033[0m\n'
    printf '\033[1;36m│\033[0m  \033[1;35m✦ HAVIKSHELL ERROR DIAGNOSTIC & FIXER\033[0m                              \033[1;36m│\033[0m\n'
    printf '\033[1;36m├──────────────────────────────────────────────────────────────────────┤\033[0m\n'
    printf '\033[1;36m│\033[0m  \033[1;33mLast Command:\033[0m %-53.53s \033[1;36m│\033[0m\n' "${last_cmd:-<none>}"
    printf '\033[1;36m╰──────────────────────────────────────────────────────────────────────╯\033[0m\n'

    if [[ -n "$first_word" ]] && ! typeset -f "$first_word" >/dev/null 2>&1 && ! builtin command -v "$first_word" >/dev/null 2>&1; then
        printf '  \033[1;31m◈ Detected:\033[0m Command \033[1;33m%s\033[0m is not installed or was mistyped.\n' "$first_word"
        if builtin command -v pacman >/dev/null; then
            printf '  Search packages with pacman -Ss %s\n' "$first_word"
        elif builtin command -v apt-cache >/dev/null; then
            printf '  Search packages with apt-cache search %s\n' "$first_word"
        else
            printf '  Search packages with dnf provides "*/%s"\n' "$first_word"
        fi
    else
        printf '  \033[1;32m◈ Quick Fixes for Common Terminal Errors:\033[0m\n'
        printf '    • \033[1;33mPermission denied (root needed):\033[0m  \033[1;36msudo %s\033[0m\n' "${last_cmd:-!!}"
        printf '    • \033[1;33mScript not executable:\033[0m            \033[1;36mchmod +x <file>\033[0m\n'
        printf '    • \033[1;33mPort already in use:\033[0m              \033[1;36msudo fuser -k <port>/tcp\033[0m\n'
        printf '    • \033[1;33mService failed to start:\033[0m          \033[1;36mjournalctl -xe\033[0m\n'
        printf '    • \033[1;33mSearch all error fixes:\033[0m           \033[1;36mfix <keyword>\033[0m  (or press \033[1;32mCtrl + G\033[0m)\n\n'
    fi
}

# ==============================================================================
# 3. FUTURISTIC POWER COMMANDS (All supporting -h, --h, --help)
# ==============================================================================

# --- sysinfo: Futuristic System Telemetry Dashboard ---
sysinfo() {
    if _astro_is_help_flag "${1:-}"; then
        printf '\033[1;36m╭──────────────────────────────────────────────────────────────╮\033[0m\n'
        printf '\033[1;36m│\033[0m  \033[1;35msysinfo\033[0m — HavikShell System Telemetry Dashboard       \033[1;36m│\033[0m\n'
        printf '\033[1;36m╰──────────────────────────────────────────────────────────────╯\033[0m\n'
        printf '  \033[1;33mUsage:\033[0m   sysinfo\n'
        printf '  \033[1;33mFlags:\033[0m   -h, --h, --help    Show this help message\n'
        return 0
    fi

    local os_name kernel uptime_str cpu_model mem_info disk_info gpu_info ip_addr shell_ver
    os_name=$(grep -E '^PRETTY_NAME=' /etc/os-release 2>/dev/null | cut -d= -f2 | tr -d '"')
    kernel=$(uname -sr)
    uptime_str=$(uptime -p 2>/dev/null | sed 's/^up //')
    cpu_model=$(grep -m1 'model name' /proc/cpuinfo 2>/dev/null | cut -d: -f2 | sed 's/^ //')
    mem_info=$(free -h | awk '/^Mem:/ {printf "%s / %s (%.0f%%)", $3, $2, ($3/$2)*100}' 2>/dev/null)
    disk_info=$(df -h / | awk 'NR==2 {printf "%s / %s (%s)", $3, $2, $5}')
    gpu_info=$(lspci 2>/dev/null | grep -iE 'vga|3d|display' | head -n1 | sed -E 's/^.*: //')
    ip_addr=$(hostname -I 2>/dev/null | awk '{print $1}')
    shell_ver="${ZSH_VERSION:+Zsh $ZSH_VERSION}${BASH_VERSION:+Bash $BASH_VERSION}"

    printf '\n\033[1;36m╭──────────────────────────────────────────────────────────────────────╮\033[0m\n'
    printf '\033[1;36m│\033[0m  \033[1;35m✦ HAVIKSHELL SYSTEM INFO\033[0m                                            \033[1;36m│\033[0m\n'
    printf '\033[1;36m├──────────────────────────────────────────────────────────────────────┤\033[0m\n'
    printf '\033[1;36m│\033[0m  \033[1;34m◈ OS      \033[0m : %-54s \033[1;36m│\033[0m\n' "${os_name:-Linux}"
    printf '\033[1;36m│\033[0m  \033[1;34m◈ Kernel  \033[0m : %-54s \033[1;36m│\033[0m\n' "${kernel}"
    printf '\033[1;36m│\033[0m  \033[1;34m◈ Shell   \033[0m : %-54s \033[1;36m│\033[0m\n' "${shell_ver}"
    printf '\033[1;36m│\033[0m  \033[1;34m◈ Uptime  \033[0m : %-54s \033[1;36m│\033[0m\n' "${uptime_str}"
    printf '\033[1;36m│\033[0m  \033[1;34m◈ CPU     \033[0m : %-54.54s \033[1;36m│\033[0m\n' "${cpu_model}"
    [[ -n "$gpu_info" ]] && printf '\033[1;36m│\033[0m  \033[1;34m◈ GPU     \033[0m : %-54.54s \033[1;36m│\033[0m\n' "${gpu_info}"
    printf '\033[1;36m│\033[0m  \033[1;34m◈ Memory  \033[0m : %-54s \033[1;36m│\033[0m\n' "${mem_info}"
    printf '\033[1;36m│\033[0m  \033[1;34m◈ Disk /  \033[0m : %-54s \033[1;36m│\033[0m\n' "${disk_info}"
    printf '\033[1;36m│\033[0m  \033[1;34m◈ Local IP\033[0m : %-54s \033[1;36m│\033[0m\n' "${ip_addr:-offline}"
    printf '\033[1;36m╰──────────────────────────────────────────────────────────────────────╯\033[0m\n\n'
}

# --- ff: Interactive Fuzzy File Finder with Syntax Preview ---
ff() {
    if _astro_is_help_flag "${1:-}"; then
        printf '\033[1;36m╭──────────────────────────────────────────────────────────────╮\033[0m\n'
        printf '\033[1;36m│\033[0m  \033[1;35mff\033[0m — Interactive Fuzzy File Search with Bat Preview         \033[1;36m│\033[0m\n'
        printf '\033[1;36m╰──────────────────────────────────────────────────────────────╯\033[0m\n'
        printf '  \033[1;33mUsage:\033[0m   ff [initial_query]\n'
        printf '  \033[1;33mFlags:\033[0m   -h, --h, --help    Show this help message\n'
        return 0
    fi
    local file
    _astro_require fzf || return 127
    file=$(find . -maxdepth 4 -not -path '*/.*' -type f 2>/dev/null | fzf \
        --query="${*:-}" \
        --preview='bat --color=always --style=numbers --line-range=:200 {} 2>/dev/null || cat {}' \
        --preview-window='right:55%:border-left' \
        --prompt="Files ❯ ")
    if [[ -n "$file" ]]; then
        printf '%s\n' "$file"
    fi
}

# --- fcd: Interactive Fuzzy Directory Jumper ---
fcd() {
    if _astro_is_help_flag "${1:-}"; then
        printf '\033[1;36m╭──────────────────────────────────────────────────────────────╮\033[0m\n'
        printf '\033[1;36m│\033[0m  \033[1;35mfcd\033[0m — Interactive Fuzzy Directory Navigator                 \033[1;36m│\033[0m\n'
        printf '\033[1;36m╰──────────────────────────────────────────────────────────────╯\033[0m\n'
        printf '  \033[1;33mUsage:\033[0m   fcd [search_dir]\n'
        printf '  \033[1;33mFlags:\033[0m   -h, --h, --help    Show this help message\n'
        return 0
    fi
    local dir
    _astro_require fzf || return 127
    dir=$(find "${1:-.}" -maxdepth 4 -not -path '*/.*' -type d 2>/dev/null | fzf \
        --preview='ls -la --color=always {} 2>/dev/null' \
        --preview-window='right:50%:border-left' \
        --prompt="Jump Dir ❯ ")
    if [[ -n "$dir" ]]; then
        cd "$dir" || return 1
    fi
}

# --- mkcd: Create a directory and enter it immediately ---
mkcd() {
    if [[ $# -eq 0 ]] || _astro_is_help_flag "${1:-}"; then
        printf '\033[1;36m╭──────────────────────────────────────────────────────────────╮\033[0m\n'
        printf '\033[1;36m│\033[0m  \033[1;35mmkcd\033[0m — Create a Directory and CD Into It Immediately        \033[1;36m│\033[0m\n'
        printf '\033[1;36m╰──────────────────────────────────────────────────────────────╯\033[0m\n'
        printf '  \033[1;33mUsage:\033[0m   mkcd <directory_path>\n'
        printf '  \033[1;33mFlags:\033[0m   -h, --h, --help    Show this help message\n'
        [[ $# -eq 0 ]] && return 1 || return 0
    fi
    mkdir -p "$1" && cd "$1"
}

# --- up: Jump up N parent directories ---
up() {
    if _astro_is_help_flag "${1:-}"; then
        printf '\033[1;36m╭──────────────────────────────────────────────────────────────╮\033[0m\n'
        printf '\033[1;36m│\033[0m  \033[1;35mup\033[0m — Ascend N Parent Directories Quickly                    \033[1;36m│\033[0m\n'
        printf '\033[1;36m╰──────────────────────────────────────────────────────────────╯\033[0m\n'
        printf '  \033[1;33mUsage:\033[0m   up [levels]\n'
        printf '  \033[1;33mFlags:\033[0m   -h, --h, --help    Show this help message\n'
        printf '  \033[1;32mExample:\033[0m up 3   (jumps to ../../..)\n'
        return 0
    fi
    local d=""
    local limit="${1:-1}"
    [[ $limit =~ ^[1-9][0-9]{0,2}$ ]] || { echo 'Use up with 1 to 999 levels.'; return 1; }
    local i
    for ((i = 1; i <= limit; i++)); do
        d="../$d"
    done
    cd "${d:-..}" || return 1
}

# --- extract: Universal Archive Extractor ---
extract() {
    if [[ $# -eq 0 ]] || _astro_is_help_flag "${1:-}"; then
        printf '\033[1;36m╭──────────────────────────────────────────────────────────────╮\033[0m\n'
        printf '\033[1;36m│\033[0m  \033[1;35mextract\033[0m — Universal Archive Extractor                       \033[1;36m│\033[0m\n'
        printf '\033[1;36m╰──────────────────────────────────────────────────────────────╯\033[0m\n'
        printf '  \033[1;33mUsage:\033[0m   extract <archive_file>\n'
        printf '  \033[1;33mFlags:\033[0m   -h, --h, --help    Show this help message\n'
        printf '  \033[1;33mFormats:\033[0m .tar.gz, .tar.xz, .tar.bz2, .tar.zst, .zip, .7z, .rar, .gz, .xz\n'
        [[ $# -eq 0 ]] && return 1 || return 0
    fi
    if [[ ! -f "$1" ]]; then
        printf '\033[1;31mError:\033[0m "%s" is not a valid file.\n' "$1"
        return 1
    fi
    case "$1" in
        *.tar.bz2|*.tbz2) tar xjf "$1"   ;;
        *.tar.gz|*.tgz)   tar xzf "$1"   ;;
        *.tar.xz|*.txz)   tar xJf "$1"   ;;
        *.tar.zst)        tar --zstd -xf "$1" ;;
        *.bz2)            bunzip2 "$1"   ;;
        *.rar)
            if _astro_binary unrar >/dev/null; then unrar x "$1"
            elif _astro_binary unrar-free >/dev/null; then unrar-free -x "$1"
            else echo 'Install unrar or unrar-free to extract RAR files.' >&2; return 127; fi ;;
        *.gz)             gunzip "$1"    ;;
        *.tar)            tar xf "$1"    ;;
        *.zip)            unzip "$1"     ;;
        *.Z)              uncompress "$1";;
        *.7z)
            if _astro_binary 7zz >/dev/null; then 7zz x "$1"
            else _astro_require 7z || return 127; 7z x "$1"; fi ;;
        *.xz)             unxz "$1"      ;;
        *.zst)            unzstd "$1"    ;;
        *)                printf '\033[1;31mError:\033[0m Cannot extract "%s" (unknown format).\n' "$1"; return 1 ;;
    esac
}

# --- ports: Inspect Open Listening Network Ports ---
ports() {
    if _astro_is_help_flag "${1:-}"; then
        printf '\033[1;36m╭──────────────────────────────────────────────────────────────╮\033[0m\n'
        printf '\033[1;36m│\033[0m  \033[1;35mports\033[0m — Inspect Active Listening TCP/UDP Ports              \033[1;36m│\033[0m\n'
        printf '\033[1;36m╰──────────────────────────────────────────────────────────────╯\033[0m\n'
        printf '  \033[1;33mUsage:\033[0m   ports\n'
        printf '  \033[1;33mFlags:\033[0m   -h, --h, --help    Show this help message\n'
        return 0
    fi
    _astro_require ss || return 127
    ss -tulanp
}

# --- weather: Terminal Weather Forecast ---
weather() {
    if _astro_is_help_flag "${1:-}"; then
        printf '\033[1;36m╭──────────────────────────────────────────────────────────────╮\033[0m\n'
        printf '\033[1;36m│\033[0m  \033[1;35mweather\033[0m — Live Terminal Weather Forecast (wttr.in)          \033[1;36m│\033[0m\n'
        printf '\033[1;36m╰──────────────────────────────────────────────────────────────╯\033[0m\n'
        printf '  \033[1;33mUsage:\033[0m   weather [city_name]\n'
        printf '  \033[1;33mFlags:\033[0m   -h, --h, --help    Show this help message\n'
        return 0
    fi
    curl -fsSL "https://wttr.in/${1:-}?M"
}

# ==============================================================================
# 4. HAVIKSHELL COMMAND CENTER (help / commands / command --h / command --help)
# ==============================================================================

astro_help() {
    if [[ $# -gt 0 ]]; then
        case "$1" in
            -h|--h|--help|--all|-a)
                # Fall through to print full Command Center dashboard
                ;;
            -i|--interactive|--fzf)
                cmd
                return 0
                ;;
            *)
                # User asked for help on a specific command: e.g. `help update` or `help yt`
                if typeset -f "$1" >/dev/null 2>&1 || builtin command -v "$1" >/dev/null 2>&1; then
                    "$1" --help
                    return $?
                else
                    printf '\033[1;31mUnknown command:\033[0m %s\n' "$1"
                    return 1
                fi
                ;;
        esac
    fi

    printf '%b\n' \
        "" \
        "\033[1;36m╭══════════════════════════════════════════════════════════════════════════════╮\033[0m" \
        "\033[1;36m│\033[0m  \033[1;35m✦ HAVIKSHELL — CUSTOM COMMAND CENTER          \033[0m                            \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m  \033[0;37mInspect any command with:  \033[1;33m<cmd> --h\033[0m  │  \033[1;33m<cmd> --help\033[0m  │  \033[1;33mhelp <cmd>\033[0m        \033[1;36m│\033[0m" \
        "\033[1;36m├══════════════════════════════════════════════════════════════════════════════┤\033[0m" \
        "\033[1;36m│\033[0m  \033[1;34m◆ COMMAND FINDER & ERROR TROUBLESHOOTING (NO BROWSER NEEDED)\033[0m                \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mcmd [keyword]\033[0m          Interactive FZF command & error-fix finder (\033[1;33mCtrl+G\033[0m)\033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mfix [error]\033[0m            Diagnose last failed command or search error fixes \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mhowto <cmd/task>\033[0m       Instant command examples & cheatsheets (alias \033[1;32mtldr\033[0m)\033[1;36m│\033[0m" \
        "\033[1;36m├──────────────────────────────────────────────────────────────────────────────┤\033[0m" \
        "\033[1;36m│\033[0m  \033[1;34m◆ SYSTEM & DESKTOP MANAGEMENT\033[0m                                               \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mterm-theme\033[0m             Preview and apply a Ptyxis color palette           \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mupdate\033[0m                 Update packages with your system tools             \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32muapp\033[0m / \033[1;32mrpm-app\033[0m         Universal Drag & Drop App Installer (.deb/.rpm/...) \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mappimage\033[0m               Install, update, list, rollback or remove AppImages\033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mlockwall\033[0m               Set or restore GDM login/lock screen wallpaper     \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mgnome-theme-switcher\033[0m   Launch GTK4 desktop theme manager                  \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32msysinfo\033[0m                Futuristic system hardware & resource telemetry    \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mwaydroid-storage-automount\033[0m  Waydroid Android storage automount service    \033[1;36m│\033[0m" \
        "\033[1;36m├──────────────────────────────────────────────────────────────────────────────┤\033[0m" \
        "\033[1;36m│\033[0m  \033[1;34m◆ MEDIA, WEB, APPS & AI\033[0m                                                     \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32myt <query>\033[0m             YouTube FZF search + live thumbnail preview + MPV  \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32msearch <query>\033[0m         Search the web in terminal via DuckDuckGo (ddgr)   \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mspotify\033[0m                Launch Spotify desktop client cleanly in background\033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mspotdl <url/query>\033[0m     Download Spotify tracks/playlists with metadata    \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mmizuki\033[0m                 Launch Mizuki with silent background update check  \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mu-mizuki\033[0m               Mizuki AppImage installer, status & rollback tool  \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mmizuki-autoupdate\033[0m      Automated background updater for Mizuki            \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mstreamgoat [url]\033[0m       Launch Stream Goat or update from .flatpak URL     \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mu-streamgoat <url>\033[0m     In-place Stream Goat Flatpak updater (--auto/URL)  \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mchrome\033[0m / \033[1;32mbrave\033[0m         Launch Google Chrome or Brave Browser in background\033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mcode\033[0m / \033[1;32mvscode [path]\033[0m   Launch Code Editor / Antigravity IDE (e.g. code .) \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mdiscord\033[0m / \033[1;32mvlc\033[0m / \033[1;32mobs\033[0m    Launch Discord, VLC Media Player, or OBS Studio    \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mstremio\033[0m / \033[1;32mprotonvpn\033[0m    Launch Stremio or Proton VPN client                \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mopen [path/url]\033[0m        Open folder/file/URL in default GNOME application  \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32magy \"<prompt>\"\033[0m         Ask Antigravity AI inline in your normal terminal  \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32magy on\033[0m / \033[1;32magy off\033[0m       Turn Antigravity terminal command ON or OFF        \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mastro-claude [path]\033[0m    Native AI Desktop Environment for Claude Code      \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32msofia\033[0m                  Sofia CLI workflow assistant                       \033[1;36m│\033[0m" \
        "\033[1;36m├──────────────────────────────────────────────────────────────────────────────┤\033[0m" \
        "\033[1;36m│\033[0m  \033[1;34m◆ SMART NAVIGATION & POWER UTILITIES\033[0m                                        \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mff [query]\033[0m             Interactive fuzzy file finder with Bat preview     \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mfcd [dir]\033[0m              Interactive fuzzy directory jumper with preview    \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mz <name>\033[0m / \033[1;32mzi\033[0m          Zoxide smart jump to frecent directory / FZF menu  \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mmkcd <dir>\033[0m             Create directory and cd into it immediately        \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mup [N]\033[0m                 Ascend N parent directories (e.g. 'up 3')          \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mextract <archive>\033[0m      Extract any archive (.tar.gz, .zip, .7z, .xz, ...) \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mports\033[0m                  Display open listening TCP/UDP ports & processes   \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mweather [city]\033[0m         Live terminal weather forecast                     \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;32mhelp\033[0m / \033[1;32mcommands\033[0m        Show this Custom Command Center ('help -i' for FZF)\033[1;36m│\033[0m" \
        "\033[1;36m├──────────────────────────────────────────────────────────────────────────────┤\033[0m" \
        "\033[1;36m│\033[0m  \033[1;34m◆ KEYBOARD SHORTCUTS & AUTOSUGGESTIONS\033[0m                                      \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;33mCtrl + G\033[0m               Open Interactive Command & Error Finder Palette    \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;33m→ (Right Arrow) / End\033[0m  Accept inline ghost autosuggestion                 \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;33mCtrl + Space\033[0m           Accept inline ghost autosuggestion                 \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;33mCtrl + → / Ctrl + ←\033[0m    Jump forward / backward by word                    \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;33m↑ / ↓ (Up / Down)\033[0m      Smart history search matching typed prefix         \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;33mCtrl + R\033[0m               Interactive FZF fuzzy command history search       \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;33mCtrl + T\033[0m               Interactive FZF fuzzy file path insertion          \033[1;36m│\033[0m" \
        "\033[1;36m│\033[0m    \033[1;33mAlt  + C\033[0m               Interactive FZF fuzzy directory jump               \033[1;36m│\033[0m" \
        "\033[1;36m╰══════════════════════════════════════════════════════════════════════════════╯\033[0m" \
        ""
}

# Expose `help`, `commands`, `astro`, and `command --h` / `command --help`
help() {
    astro_help "$@"
}

commands() {
    astro_help "$@"
}

havikshell() {
    astro_help "$@"
}

astro() {
    astro_help "$@"
}

# Intercept `command --h`, `command --help`, `command -h` while keeping builtin `command` intact
command() {
    if [[ $# -eq 0 ]] || { [[ $# -eq 1 ]] && _astro_is_help_flag "$1"; }; then
        astro_help
        return 0
    fi
    builtin command "$@"
}

# ==============================================================================
# 5. ENHANCED ALIASES
# ==============================================================================
if builtin command ls --group-directories-first -d . >/dev/null 2>&1; then
alias ls='ls --color=auto --group-directories-first'
alias ll='ls -lah --color=auto --group-directories-first'
alias la='ls -A --color=auto --group-directories-first'
alias l='ls -CF --color=auto --group-directories-first'
else
    alias ll='ls -lah'
    alias la='ls -A'
    alias l='ls -CF'
fi
alias grep='grep --color=auto'
alias df='df -h'
alias free='free -h'
alias cls='clear'
alias reload='exec $SHELL -l'
alias zshconfig='${EDITOR:-nano} ~/.zshrc'
alias starshipconfig='${EDITOR:-nano} "$STARSHIP_CONFIG"'
if builtin command -v bat >/dev/null 2>&1; then
    alias bcat='bat --paging=never'
fi

# A freshly installed Ptyxis creates its first profile on first launch.
if [[ -e "$ASTRO_ROOT/.appearance-pending" && -n ${DBUS_SESSION_BUS_ADDRESS:-} && -n ${VTE_VERSION:-} ]]; then
    if "$ASTRO_ROOT/bin/astro-appearance" 2>/dev/null; then
        rm -f "$ASTRO_ROOT/.appearance-pending"
    fi
fi
