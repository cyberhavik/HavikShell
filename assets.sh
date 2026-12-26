#!/usr/bin/env bash
# Run in the staging directory, never as root.
set -euo pipefail
fetch() {
    curl -fsSL --retry 2 --connect-timeout 15 "https://github.com/$1" -o download
    echo "$2  download" | sha256sum -c -
}
plugin() {
    local name=$1 version=$2
    if [[ -r /usr/share/$name/$name.zsh || -r /usr/share/zsh/plugins/$name/$name.zsh ]]; then return; fi
    fetch "zsh-users/$name/archive/refs/tags/$version.tar.gz" "$3"
    mkdir -p "plugins/$name"
    tar -xzf download -C "plugins/$name" --strip-components=1
}
if [[ " $* " == *" zsh "* ]]; then
    plugin zsh-autosuggestions v0.7.1 0df7affff21cd87ed298e6a3970ed08a1dd66a6efa676454ee5b091ad503badf
    plugin zsh-syntax-highlighting 0.8.0 5981c19ebaab027e356fe1ee5284f7a021b89d4405cc53dc84b476c3aee9cc32
fi
arch=$(uname -m)
case "$arch" in
    x86_64)
        cpu=amd64
        fuzzy=7eb7b8db41cd3d996979cc816e79221613aa841ab895943b4156fca44177d4a5
        jump=566b8401ac2bf1bb8e3c7f823fc7061624b86ad330862ba99bcebd478dce19b0
        star=e37c84a07c3ed34da273934c2474380ddac1f1c67a6593051e8a938b04e3e168
        pay=8e174ce71ddbcd09492556d74c2b6bb2e867643ff26fd410a0fbdc9cfcdd5931 ;;
    aarch64)
        cpu=arm64
        fuzzy=1c392676742a34bbadbfd8d8b5223836016a6da9afdc35e6785e32d57d5e85b4
        jump=e45793bd38b9ef8aedfda080180a8e34a34ff09a66b0c01f4c610d7ef0ee1bf5
        star=d75976c3c9dc52da148657e7615ac04f7aa93ae0c87e5c67cd938e252812bdb4
        pay=5390927b46194b82982132b75d81f46bf3af016c394c1606537f9f6dd35bcf60 ;;
    *) echo "Install Starship and pay-respects manually on $arch." >&2 ;;
esac
if [[ -n ${star:-} ]]; then
    if ! command -v fzf >/dev/null || [[ $(command -v fzf) == "$HOME/.local/share/astro-shell/bin/fzf" ]]; then
        fetch "junegunn/fzf/releases/download/v0.76.0/fzf-0.76.0-linux_$cpu.tar.gz" "$fuzzy"
        tar -xzf download -C bin fzf
    fi
    if ! command -v zoxide >/dev/null || [[ $(command -v zoxide) == "$HOME/.local/share/astro-shell/bin/zoxide" ]]; then
        fetch "ajeetdsouza/zoxide/releases/download/v0.11.0/zoxide-0.11.0-$arch-unknown-linux-musl.tar.gz" "$jump"
        tar -xzf download -C bin zoxide
    fi
    fetch "starship/starship/releases/download/v1.28.1/starship-$arch-unknown-linux-musl.tar.gz" "$star"
    tar -xzf download -C bin starship
    if command -v zstd >/dev/null; then
        fetch "iffse/pay-respects/releases/download/v0.9.0/pay-respects-0.9.0-$arch-unknown-linux-musl.tar.zst" "$pay"
        zstd -dc download | tar -xf - -C bin pay-respects _pay-respects-module-100-runtime-rules
    else echo 'Skipping command correction because zstd is unavailable.'; fi
    if [[ $arch == x86_64 && $appearance == yes ]] && getconf GNU_LIBC_VERSION >/dev/null 2>&1; then
        fetch cyberhavik/universal-linux-app-installer/releases/download/v1.0.0/uapp-linux-x86_64 b3fdb8fa56a9d7f715b154577d60ee10ee6adb413b5e08291c2e3139884cc8bb
        install -m755 download bin/uapp
        ln -s uapp bin/rpm-app
        ln -s uapp bin/rpm-installer
        ln -s uapp bin/universal-app-installer
    fi
fi
if ! type -P agy >/dev/null && ! bin/astro-install-agy; then
    echo 'Antigravity unavailable. Retry with astro-install-agy after setup.' >&2
fi
install_python_tool() {
    if type -P "$1" >/dev/null; then return; fi
    if ! command -v pipx >/dev/null || ! pipx install "$2"; then
        printf 'Install pipx, then run pipx install %s for %s.\n' "$2" "$1" >&2
    fi
}
install_python_tool sofia 'https://github.com/cyberhavik/sofia/archive/6ed2a09f64f4ced880c321964a4ae9a1aae2cf7c.zip'
if [[ $media == yes ]]; then install_python_tool spotdl spotdl; fi
if ! command -v unzip >/dev/null; then
    echo 'Install a Nerd Font separately for prompt icons. unzip is unavailable.'
    rm -f download
    exit 0
fi
fetch ryanoasis/nerd-fonts/releases/download/v3.5.1/JetBrainsMono.zip fab782a66f7d3019da64f6572db9fc5d3a4bcb19f9fa13e2d8a62e3693d6396e
unzip -qo download 'JetBrainsMonoNerdFontMono-*.ttf' -d fonts
rm download
