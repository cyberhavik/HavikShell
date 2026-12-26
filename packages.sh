#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/platform.sh"
detect_platform
[[ $manager != portable && -n $admin ]] || exit 0
base=(bash git ca-certificates unzip tar zstd fontconfig)
command -v curl >/dev/null || base+=(curl)
tools=(bat fzf zoxide pciutils man-db ddgr)
if [[ " $* " == *" zsh "* ]]; then
    base+=(zsh)
    tools+=(zsh-autosuggestions zsh-syntax-highlighting)
fi
desktop=(ptyxis)
case $manager in
  apt-get)
    "$admin" apt-get update
    install=("$admin" env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends)
    base+=(python3 procps iproute2 xz-utils)
    desktop+=(python3-gi libglib2.0-bin) ;;
  dnf|yum)
    install=("$admin" "$manager" install -y)
    if [[ $manager == dnf ]]; then install+=(--setopt=install_weak_deps=False); fi
    base+=(python3 procps-ng iproute xz)
    desktop+=(python3-gobject glib2) ;;
  pacman)
    if [[ ! -s /var/lib/pacman/sync/core.db ]]; then
        echo 'Pacman needs current databases. Review the full system upgrade before proceeding.'
        "$admin" pacman -Syu
    fi
    install=("$admin" pacman -S --needed --noconfirm)
    base+=(python procps-ng iproute2 xz)
    desktop+=(python-gobject glib2) ;;
  zypper)
    install=("$admin" zypper --non-interactive install --no-recommends)
    base+=(python3 procps iproute2 xz findutils)
    desktop+=(glib2-tools)
    tools=(bat fzf zoxide pciutils)
    ;;
  apk)
    install=("$admin" apk add --no-cache)
    base+=(python3 procps-ng iproute2 xz coreutils findutils grep sed)
    tools=(bat fzf zoxide pciutils mandoc)
    if [[ " $* " == *" zsh "* ]]; then tools+=(zsh-autosuggestions zsh-syntax-highlighting); fi
    desktop+=(py3-gobject3 glib) ;;
  xbps-install)
    install=("$admin" xbps-install -Sy)
    base+=(python3 procps-ng iproute2 xz)
    desktop+=(python3-gobject glib-devel) ;;
  eopkg)
    install=("$admin" eopkg install -y)
    base+=(python3 procps-ng iproute2 xz)
    desktop+=(python-gobject glib2) ;;
esac
group() {
    if ! "${install[@]}" "$@"; then
        echo 'Trying packages individually so unavailable extras can be skipped.'
        for pkg in "$@"; do
            "${install[@]}" "$pkg" || printf 'Skipped %s. Features using it may be unavailable.\n' "$pkg" >&2
        done
    fi
}
tools+=(xdg-utils gzip bzip2 nano)
case $manager in
    apt-get) tools+=(apt-file 7zip unrar-free pipx gh) ;;
    pacman) tools+=(7zip unrar python-pipx github-cli) ;;
    *) tools+=(7zip unrar pipx gh) ;;
esac
group "${base[@]}"
group "${tools[@]}"
if [[ $media == yes ]]; then
    group mpv yt-dlp chafa
    if [[ $manager == dnf || $manager == yum ]]; then group ffmpeg-free; else group ffmpeg; fi
fi
if [[ $media == yes || ${apps:-no} == yes ]]; then group flatpak; fi
if [[ $appearance == yes ]]; then
    if [[ $manager == zypper ]] && command -v python3 >/dev/null; then
        desktop+=("python$(python3 -c 'import sys; print("%d%d" % sys.version_info[:2])')-gobject")
    fi
    group "${desktop[@]}"
fi
