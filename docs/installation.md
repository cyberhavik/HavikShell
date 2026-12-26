<p align="center">
  <a href="../README.md">🐾 Home</a> &nbsp;·&nbsp; <a href="how-it-works.md">🧭 How it works</a> &nbsp;·&nbsp; <kbd><strong>🐧 Install</strong></kbd> &nbsp;·&nbsp; <a href="../profiles/developer/README.md">🧑‍💻 Developer</a> &nbsp;·&nbsp; <a href="commands.md">⌨️ Commands</a><br>
  <a href="themes.md">🎨 Themes</a> &nbsp;·&nbsp; <a href="privacy.md">🔐 Privacy</a> &nbsp;·&nbsp; <a href="maintenance.md">🛠️ Maintenance</a> &nbsp;·&nbsp; <a href="credits.md">💛 Credits</a>
</p>

# 🐧 Installation and Linux compatibility

[🚀 Quick install](../README.md#install) · [📦 Download v1.1.0](https://github.com/cyberhavik/HavikShell/archive/refs/tags/v1.1.0.tar.gz) · [📝 Release notes](https://github.com/cyberhavik/HavikShell/releases/tag/v1.1.0)

> [!NOTE]
> Upgrading an earlier installation? HavikShell uses the existing `astro-shell` settings and backup directories. The `astro` shortcut still works.

<a name="desktop"></a>

## 🖥️ Desktop installer

### 🧳 Portable installer for x86-64

Download the [HavikShell portable launcher](https://github.com/cyberhavik/HavikShell/releases/download/v1.1.0/HavikShell-1.1.0-x86_64.run) to run a single executable without installing a desktop package. In your file manager, open **Properties → Permissions**, allow execution and launch the file. Or open a terminal in the download folder and run

```bash
chmod +x HavikShell-1.1.0-x86_64.run
./HavikShell-1.1.0-x86_64.run
```

This build includes GTK and VTE. It needs a glibc-based Linux desktop, Bash, tar, gzip and permission to run temporary files under `/tmp`. The launcher extracts into a private temporary folder and removes it on normal exit. You can move or delete the launcher after closing it. Terminal settings and tools you choose to install remain in your account. Add `--cli` for text mode.

Select **ⓘ** for details, support, issue reporting and credits. The mascot appears inside Setup. Your desktop controls whether a standalone executable shows a custom file or dock icon.

<details>
<summary>See the About window</summary>

![About HavikShell with the app icon, version and support links](about.png)

</details>

### 📦 Desktop packages

Choose your download for **64-bit Intel or AMD Linux**. Open the package in your software installer, then launch **HavikShell Setup** from the applications menu as your regular user. If double-clicking a package doesn’t work, open a terminal in the download folder and use the matching command.

| Linux system | Download | Install or launch |
| --- | --- | --- |
| Debian, Ubuntu, Mint | [DEB](https://github.com/cyberhavik/HavikShell/releases/download/v1.1.0/havikshell-setup_1.1.0_amd64.deb) | `sudo apt install ./havikshell-setup_1.1.0_amd64.deb` |
| Fedora and compatible RPM systems | [RPM](https://github.com/cyberhavik/HavikShell/releases/download/v1.1.0/havikshell-setup-1.1.0-1.x86_64.rpm) | `sudo dnf install ./havikshell-setup-1.1.0-1.x86_64.rpm` |
| Arch and derivatives | [Arch](https://github.com/cyberhavik/HavikShell/releases/download/v1.1.0/havikshell-setup-1.1.0-1-x86_64.pkg.tar.zst) | `sudo pacman -U ./havikshell-setup-1.1.0-1-x86_64.pkg.tar.zst` |
| Other compatible desktops | [AppImage](https://github.com/cyberhavik/HavikShell/releases/download/v1.1.0/HavikShell-1.1.0-x86_64.AppImage) | `chmod +x ./HavikShell-1.1.0-x86_64.AppImage && ./HavikShell-1.1.0-x86_64.AppImage` |

**First time?** Leave **Default** selected and click **Continue**. Check the plan, then click **Install**. Choose **Custom** to limit changes to one shell or skip system packages. If Linux asks for a password, type it in the progress window and press Enter. Open a new terminal when setup finishes.

![HavikShell Setup with Default selected alongside Custom and Developer Personal Config](desktop.png)

The GUI needs glibc 2.34 or newer, GTK 3.24 and GTK 3 VTE 2.91. The AppImage uses these libraries from your system. If FUSE is unavailable, add `--appimage-extract-and-run` when launching it. Add `--cli` for text mode. Check downloads against [SHA256SUMS](https://github.com/cyberhavik/HavikShell/releases/download/v1.1.0/SHA256SUMS). Packages are unsigned.

To undo your shell changes, reopen Setup and choose **Uninstall** before removing the desktop package. Removing the package alone leaves your terminal settings in place.

### 🛠️ Other CPUs and Linux distributions

Use the [terminal installer](../README.md#install) or build the GUI locally. With GCC, pkg-config and development files for GTK 3 and VTE 2.91 installed, run this from the extracted source directory.

```bash
bash packaging/build.sh "$HOME/.local/opt" --local
```

Run the launcher path printed by the build. This compiles for your machine. Package availability and optional downloads vary by distribution and CPU.

## 📋 Terminal installation

Run this in a Linux terminal as your regular user. You’ll need Bash, curl, tar and gzip.

1. Copy the [install command](../README.md#install) into your terminal.
2. Press <kbd>Enter</kbd> for Default, or choose another setup below.
3. Review the plan. Press <kbd>Enter</kbd> to proceed or <kbd>q</kbd> to quit.

> [!TIP]
> HavikShell Setup only requests administrator access for system packages. If it asks for your password, the characters stay hidden as you type.

## 🧰 Choose your setup

| HavikShell Setup option | Choose it when… | What it sets up |
| --- | --- | --- |
| ✨ **1 · Default** | You want a ready-to-use terminal. | Bash and Zsh, smart navigation and command search. Desktop sessions also get media tools and Catppuccin Mocha in Ptyxis where available. |
| 🎛️ **2 · Custom** | You want to keep parts of your current setup. | Choose shells, system packages, personal downloads, desktop appearance and media tools separately. |
| 🧑‍💻 **3 · Developer Personal Config** | You want the maintainer’s setup. | Both shells with a Zsh-first workflow, Campbell colors, bright bold text and JetBrains Mono 11 in Ptyxis. |

### 🧑‍💻 Developer Personal Config

Explore the [configuration files](../profiles/developer/) before installing. The three options share the developer’s [Starship prompt](../profiles/developer/starship.toml), [fzf colors](../profiles/developer/fzf.sh), [Zsh shortcuts](../profiles/developer/zshrc) and [custom commands](../config/commands.sh). Option 3 adds the [developer’s Ptyxis settings](../profiles/developer/ptyxis.json) and shows your username and working directory in the Zsh window title.

Your login shell stays the same. Run `zsh` for autosuggestions and syntax highlighting. On a system that normally starts another shell, open Bash or Zsh to use the toolkit.

## 🐧 Linux compatibility

Setup reads the distribution information in `/etc/os-release` and checks for its package manager. A shared package manager does not guarantee identical package names. Missing optional packages are reported separately.

| Linux family | Manager | Coverage |
| --- | --- | --- |
| Debian, Ubuntu, Mint, Pop!_OS and derivatives | APT | Debian 13 and Ubuntu 26.04 tested |
| Fedora, RHEL, Rocky, AlmaLinux and derivatives | DNF or Yum | Fedora 45 tested |
| Arch, EndeavourOS, Manjaro and derivatives | pacman | Arch rolling tested |
| openSUSE and SUSE | Zypper | Tumbleweed tested |
| Alpine | APK | Alpine 3.25 tested with doas |
| Void Linux | XBPS | Package mapping included, untested |
| Solus | eopkg | Package mapping included, untested |
| Other distributions, unsupported immutable systems, or no sudo/doas | Home-only | Tested without administrator tools on Alpine |

Tests cover x86-64 containers. Desktop sessions, derivatives and other architectures may behave differently. Arch requires current package databases. If no sync database exists, pacman asks you to review an upgrade. For a managed or immutable desktop, choose home-only mode to avoid system package changes.

## 🏠 Home-only mode and installer options

Home-only setup writes to your account and skips the package manager. On x86-64 and ARM64 it can download Starship, fzf and Zoxide, even when the distribution does not package them. It needs `sha256sum` to verify assets. Zsh, Python 3, zstd for command correction, unzip for fonts, and native Ptyxis with Python GObject for themes may need to be installed separately. On other architectures, supply the tools through your own package manager.

From an extracted copy, use these commands for more control.

| Command | What happens |
| --- | --- |
| `bash install.sh --default --dry-run` | Print the suggested setup without writing anything. |
| `bash install.sh --developer` | Review Developer Personal Config and confirm before installing. |
| `bash install.sh --custom` | Start with the individual questions. |
| `bash install.sh --default` | Skip the wizard and install defaults. Administrator authentication may still be needed. |
| `bash install.sh --portable` | Use home-only mode, skip the wizard and leave desktop settings unchanged. |
| `bash install.sh --default --apps` | Also install the [desktop app collection](../config/apps.txt) through user Flatpak. This can take several gigabytes. Add `--dry-run` to preview. |
| `bash install.sh --no-deps` | Use existing tools without package transactions, asset downloads or appearance changes. |

---

[← How it works](how-it-works.md) · [Developer preset →](../profiles/developer/README.md)
