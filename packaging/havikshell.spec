Name: havikshell-setup
Version: 1.0.0
Release: 1
Summary: Graphical setup for HavikShell
License: MIT
URL: https://github.com/cyberhavik/HavikShell
Source0: payload.tar.gz
Requires: bash, tar, gzip, unzip, zstd, coreutils, ca-certificates
Requires: /usr/bin/curl
Requires: gtk3, vte291
%global debug_package %{nil}
%global _build_id_links none
%global __os_install_post %{nil}
%global __requires_exclude_from ^/usr/lib/havikshell/(bin/|extras/|profiles/|config/).*$
%description
Review and install HavikShell for your own account from a GTK desktop.
The package does not edit startup files during the package transaction.
%install
mkdir -p "%{buildroot}"
tar -xzf "%{SOURCE0}" -C "%{buildroot}"
%files
/usr/bin/havikshell-setup
/usr/lib/havikshell
/usr/share/applications/havikshell-setup.desktop
/usr/share/icons/hicolor/scalable/apps/havikshell.svg
