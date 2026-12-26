# Read choices before any package transactions or changes to the user's home.
ask() {
    local answer
    while :; do
        printf '%s ' "$1"
        if ! IFS= read -r answer; then printf '\nCancelled.\n'; exit 0; fi
        case ${answer,,} in
            q|quit) echo 'Cancelled. Nothing installed.'; exit 0 ;;
            '') choice=$2; return ;;
            *) choice=${answer,,}; if [[ $choice =~ $3 ]]; then return; fi ;;
        esac
        echo 'Please use one of the choices shown, or q to quit.'
    done
}
yes_no() {
    local hint='[Y/n]'
    if [[ $2 == no ]]; then hint='[y/N]'; fi
    ask "$1 $hint" "$2" '^(y|yes|n|no)$'
    case $choice in y|yes) choice=yes ;; *) choice=no ;; esac
}
banner() {
    printf '\n%sHavikShell%s   /   Setup   /   1.1.0\n' "$accent" "$plain"
    printf '%s\n' '──────────────────────────────────────────────────────'
    printf 'System   %s · %s\n' "$distro" "$(uname -m)"
    printf 'Setup    %s\n' "$manager"
    if [[ $manager == portable || ! $admin ]]; then
        echo 'Home-only mode. No administrator access or system packages.'
        echo 'Some tools may need to be installed separately.'
    fi
}
choose_mode() {
    cat <<'MENU'

  1  Default  ·  Recommended for your first install
     Set up Bash and Zsh, searchable commands, a colorful prompt
     and smart directory jumps. Desktop sessions also get media
     tools and the Ptyxis theme when available.

  2  Custom
     Choose your shell, downloads, desktop colors and media tools.
     Each step explains what it changes.

  3  Developer Personal Config
     Load the developer’s Zsh and Bash setup, Starship prompt,
     fzf colors and shortcuts. On desktops, use Campbell in Ptyxis
     with bright bold text and JetBrains Mono 11.

  q  Quit without installing

Press Enter to accept the suggested choice. Type q at any prompt to quit.
MENU
    ask 'Choose [1] →' 1 '^(1|2|3|default|custom|developer)$'
    case $choice in 1|default) mode=default ;; 3|developer) mode=developer ;; *) mode=custom ;; esac
}
customize() {
    printf '\n%s1 / Shell%s\n' "$accent" "$plain"
    echo 'Bash comes with most Linux systems. Zsh adds suggestions as you type.'
    echo 'This sets up startup files without changing your login shell.'
    ask '1 Both   2 Bash only   3 Zsh only   [1] →' 1 '^[123]$'
    case $choice in 2) shells=(bash) ;; 3) shells=(zsh) ;; esac
    printf '\n%s2 / System tools%s\n' "$accent" "$plain"
    if [[ $packages == yes ]]; then
        echo "$manager installs tools such as Git, Python, fzf and shell plugins."
        echo "$admin may ask for your Linux password. Typing it shows no characters."
        yes_no 'Install missing packages for this computer?' yes
        packages=$choice
    else
        echo 'Using existing system packages. No administrator access required.'
    fi
    printf '\n%s3 / Personal tools%s\n' "$accent" "$plain"
    echo 'Download verified tools into your home folder for the Starship prompt,'
    echo 'command correction, fuzzy search, navigation, Antigravity CLI, Sofia and the icon font.'
    echo 'Choose no to use only tools already on your system.'
    yes_no 'Download the personal toolkit?' yes
    downloads=$choice
    printf '\n%s4 / Terminal appearance%s\n' "$accent" "$plain"
    echo 'Ptyxis is a terminal app. This saves its current preferences, applies'
    echo 'Catppuccin Mocha and brightens bold text. Other terminals stay as they are.'
    echo 'If system packages are enabled, setup also tries to install Ptyxis.'
    yes_no 'Set up the Ptyxis desktop theme?' "$appearance"
    appearance=$choice
    if [[ $packages == yes ]]; then
        printf '\n%s5 / Optional media%s\n' "$accent" "$plain"
        echo 'MPV plays videos, yt-dlp finds them and Chafa draws thumbnails.'
        echo 'These packages can add a large download. Skip them on servers.'
        yes_no 'Install video and thumbnail tools?' "$media"
        media=$choice
    else media=no; fi
}
review() {
    printf '\n%sYour installation%s\n' "$accent" "$plain"
    if [[ $mode == developer ]]; then
        echo '  Preset             Developer Personal Config'
        echo '  Use Zsh for the full setup. Your login shell stays the same.'
        if [[ $appearance == yes ]]; then
            echo '  Desktop            Campbell · JetBrains Mono 11'
        else
            echo '  Desktop            Skipped. Run astro-appearance later inside Ptyxis.'
        fi
    fi
    printf '  Shells             %s\n' "${shells[*]}"
    printf '  System packages    %s\n  Personal downloads %s\n' "$packages" "$downloads"
    printf '  Ptyxis theme       %s\n  Media packages     %s\n' "$appearance" "$media"
    echo '  Backup folder      ~/.local/state/astro-shell/'
    echo '  Install folder     ~/.local/share/astro-shell/'
    echo 'Starship shows the current folder and Git branch. Ctrl+G finds commands.'
    if [[ $downloads == yes ]]; then
        echo 'Downloads include verified GitHub tools, Google Antigravity CLI and Sofia via pipx.'
        if [[ $appearance == yes && $(uname -m) == x86_64 ]]; then
            echo 'Compatible desktops also receive UApp, a graphical app installer.'
        fi
    fi
    if [[ $appearance == yes ]]; then
        echo 'Ptyxis preferences are backed up before applying the font and dark colors.'
    fi
    if [[ $media == yes ]]; then echo 'Media includes Flatpak and FFmpeg. Personal downloads also add spotDL via pipx.'; fi
    echo 'One line is added to each selected startup file. Existing files are backed up.'
    if [[ $packages == yes ]]; then
        echo "Package installation uses $admin. Removing HavikShell keeps system packages."
        echo "If asked for your Linux password, type it and press Enter. It stays hidden."
    fi
    if [[ -f $target/.managed ]]; then
        echo 'This replaces the managed toolkit. Previously enabled shells you deselect'
        echo 'lose their HavikShell startup hook. Changing presets can reapply desktop settings.'
    fi
}
