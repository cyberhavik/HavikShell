# Shared by the setup wizard and the update command.
detect_platform() {
    local ID=linux ID_LIKE='' PRETTY_NAME=Linux
    if [[ -r /etc/os-release ]]; then . /etc/os-release
    elif [[ -r /usr/lib/os-release ]]; then . /usr/lib/os-release; fi
    distro=$PRETTY_NAME
    distro_id=$ID
    manager=portable
    admin=''
    if command -v sudo >/dev/null; then admin=sudo
    elif command -v doas >/dev/null; then admin=doas; fi
    if [[ -e /run/ostree-booted || -e /etc/transactional-update.conf ]]; then return; fi
    case " $ID $ID_LIKE " in
        *" nixos "*|*" guix "*|*" gentoo "*|*" clear-linux-os "*) return ;;
        *" alpine "*) manager=apk ;;
        *" void "*) manager=xbps-install ;;
        *" solus "*) manager=eopkg ;;
        *" opensuse"*|*" suse "*|*" sles "*) manager=zypper ;;
        *" arch "*|*" archlinux "*|*" manjaro "*) manager=pacman ;;
        *" debian "*|*" ubuntu "*) manager=apt-get ;;
        *" fedora "*|*" rhel "*|*" centos "*|*" amzn "*|*" ol "*)
            if command -v dnf >/dev/null; then manager=dnf; else manager=yum; fi ;;
    esac
    if ! command -v "$manager" >/dev/null; then manager=portable; fi
}
