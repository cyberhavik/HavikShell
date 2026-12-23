#!/usr/bin/env bash
# Build from a clean source tree. Keep the output outside the repository.
set -euo pipefail
cd "$(dirname "$0")/.."
version=1.0.0
out=${1:?Pass an absolute output directory}
[[ $out == /* ]] || exit 2
mkdir -p "$out"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
root=$tmp/root
lib=$root/usr/lib/havikshell
mkdir -p "$lib" "$root/usr/bin"
cp -R config profiles extras bin LICENSE assets.sh install.sh packages.sh platform.sh uninstall.sh wizard.sh "$lib"
install -m644 docs/havikshell.svg gui/style.css "$lib"
gcc -DSQ_VERSION=\"$version\" -std=c11 -Wall -Wextra -Wno-unused-parameter -Werror -O2 -D_FORTIFY_SOURCE=2 -fstack-protector-strong -fPIE -pie -Wl,-z,relro,-z,now -s gui/setup.c -o "$lib/havikshell-setup" $(pkg-config --cflags --libs gtk+-3.0 vte-2.91)
if [[ ${2:-} == --local ]]; then
    # Build for the current CPU without producing architecture-specific packages.
    dest=$(mktemp -d "$out/HavikShell.XXXXXXXX")
    cp -R "$lib/." "$dest/"
    printf 'Launch with %q\n' "$dest/havikshell-setup"
    exit 0
fi
[[ $(uname -m) == x86_64 ]] || { echo 'Use --local for this architecture.' >&2; exit 2; }
ln -s ../lib/havikshell/havikshell-setup "$root/usr/bin/havikshell-setup"
desktop=havikshell-setup.desktop
desktop-file-validate "gui/$desktop"
install -Dm644 "gui/$desktop" "$root/usr/share/applications/$desktop"
install -Dm644 docs/havikshell.svg "$root/usr/share/icons/hicolor/scalable/apps/havikshell.svg"
# Only explicitly selected runtime files go into the payload.
tar --owner=0 --group=0 -czf "$out/payload.tar.gz" -C "$root" usr
mkdir "$root/DEBIAN"
cat > "$root/DEBIAN/control" <<META
Package: havikshell-setup
Version: $version
Architecture: amd64
Maintainer: HavikShell contributors <172996345+cyberhavik@users.noreply.github.com>
Homepage: https://github.com/cyberhavik/HavikShell
Section: utils
Priority: optional
Depends: bash, libc6 (>= 2.34), libgtk-3-0 (>= 3.24), libvte-2.91-0 (>= 0.60), librsvg2-common, curl, ca-certificates, tar, gzip, unzip, zstd, coreutils
Description: Graphical setup for HavikShell
 Review terminal customization options and set up Bash and Zsh for your account.
META
dpkg-deb --root-owner-group -Zxz --build "$root" "$out/havikshell-setup_${version}_amd64.deb"
rm -r "$root/DEBIAN"
# Optional Arch package. pacman resolves libraries from its own repositories.
if command -v bsdtar >/dev/null; then
    cat > "$root/.PKGINFO" <<META
pkgname = havikshell-setup
pkgbase = havikshell-setup
pkgver = $version-1
pkgdesc = Graphical setup for HavikShell
url = https://github.com/cyberhavik/HavikShell
builddate = $(date +%s)
packager = HavikShell contributors
size = $(du -sb "$root/usr" | cut -f1)
arch = x86_64
license = MIT
depend = gtk3
depend = vte3
depend = librsvg
depend = bash
depend = curl
depend = ca-certificates
depend = unzip
depend = zstd
depend = tar
META
    (cd "$root"; bsdtar --uid 0 --gid 0 -cf - .PKGINFO usr | zstd -q -o "$out/havikshell-setup-$version-1-x86_64.pkg.tar.zst")
    rm "$root/.PKGINFO"
fi
# AppImage uses the host GTK and VTE stacks so themes and security fixes stay current.
cp "gui/$desktop" "$root/"
cp docs/havikshell.svg "$root/"
ln -s havikshell.svg "$root/.DirIcon"
cp packaging/AppRun "$root/"
runtime="$tmp/runtime"
curl -fsSL --retry 2 https://github.com/AppImage/type2-runtime/releases/download/continuous/runtime-x86_64 -o "$runtime"
echo "617aa77314d57c8b8e4fae9c3f0b35af7b30d5529cb69e98f64f92510ed98a46  $runtime" | sha256sum -c -
mksquashfs "$root" "$tmp/fs" -noappend -all-root -comp gzip -processors 2 -quiet
app="$out/HavikShell-$version-x86_64.AppImage"
cat "$runtime" "$tmp/fs" > "$app"
chmod +x "$app"
bash packaging/portable.sh "$out" "$version"
