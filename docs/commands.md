<p align="center">
  <a href="../README.md">🐾 Home</a> &nbsp;·&nbsp; <a href="how-it-works.md">🧭 How it works</a> &nbsp;·&nbsp; <a href="installation.md">🐧 Install</a> &nbsp;·&nbsp; <a href="../profiles/developer/README.md">🧑‍💻 Developer</a> &nbsp;·&nbsp; <kbd><strong>⌨️ Commands</strong></kbd><br>
  <a href="themes.md">🎨 Themes</a> &nbsp;·&nbsp; <a href="privacy.md">🔐 Privacy</a> &nbsp;·&nbsp; <a href="maintenance.md">🛠️ Maintenance</a> &nbsp;·&nbsp; <a href="credits.md">💛 Credits</a>
</p>

# ⌨️ Commands and keyboard shortcuts

Type `havikshell` to open the guide in your terminal. Press <kbd>Ctrl</kbd> + <kbd>G</kbd>, type `port`, and browse the suggestions with the arrow keys. Press <kbd>Esc</kbd> to leave without selecting anything.

## 🔎 Find and fix commands

| Command or shortcut | What it does |
| --- | --- |
| `cmd port` or <kbd>Ctrl</kbd> + <kbd>G</kbd> | Search tasks and errors. Inspect the preview before running a suggestion. |
| `howto compress a folder` | Search examples. `cheat` and `tldr` are aliases. |
| `fix`, `f`, `love` | Diagnose a failure or suggest a correction with Pay Respects. |
| `term-theme` | Search palettes, see samples and check blue text contrast. Enter applies, Esc cancels. |
| `term-theme list` | Print palettes bundled with your Ptyxis version. These two commands are the only theme entries in the finder. |

## 📂 Files, navigation and system tools

| Command | What it does |
| --- | --- |
| `ff`, `fcd`, `z`, `zi` | Search file previews or navigate to a directory. |
| `mkcd`, `up`, `extract` | Create a folder and enter it, ascend directories or unpack archives. |
| `sysinfo`, `ports`, `weather` | Inspect your machine, listening sockets or forecast. |
| `search`, `yt` | Search DuckDuckGo or browse YouTube with Chafa previews and MPV playback. |
| `update --check`, `update` | Check or apply OS updates. Fedora includes the original multi-source updater. Ubuntu and Arch use native package tools. |

## ⚡ Keyboard shortcuts

| Shortcut | What it does |
| --- | --- |
| <kbd>Ctrl</kbd> + <kbd>G</kbd> | Search the command catalog. |
| <kbd>Ctrl</kbd> + <kbd>R</kbd>, <kbd>Ctrl</kbd> + <kbd>T</kbd>, <kbd>Alt</kbd> + <kbd>C</kbd> | Search history, insert a path or change directory. |
| <kbd>Ctrl</kbd> + <kbd>Space</kbd>, <kbd>↑ / ↓</kbd> | Accept a Zsh suggestion or search matching history. |

> [!TIP]
> In Bash, `cmd` puts your selection in history. Use <kbd>Ctrl</kbd> + <kbd>G</kbd> to insert it directly into the prompt. Review any suggested command before running it, especially one that uses `sudo` or deletes files.

[🎨 See the theme picker](themes.md)

## 🧩 Optional apps and system helpers

Personal downloads include Google’s Antigravity CLI on glibc Linux (x86-64 and ARM64). Setup reuses an existing CLI. Run `astro-install-agy` to retry a failed download.

Run `agy on`, `agy tui` or `agy "your question"` in a terminal. If you’re signed out, the CLI opens your browser before continuing. Over SSH or without a desktop, follow the printed link. Use `agy login --no-browser` if the browser doesn’t open. Scripts exit with a reminder when sign-in is needed. `agy off` disables prompts and `agy logout` signs out.

Use `antigravity .` to open the current folder in Google Antigravity IDE. If the IDE is missing, confirm the download from Google or run `update-antigravity --ide` to install it under `~/.local/share/antigravity-ide`. The launcher also recognizes `antigravity-ide` on PATH. Use `code .` or `vscode .` for Visual Studio Code.

Setup uses pipx for Sofia and, with media enabled, spotDL. For GitHub access use `gh auth login --web`. For private Spotify content add `--user-auth` to your spotDL command. Astro Claude and the Antigravity desktop application require separate installations.

Run `havik-apps --list` to list desktop launchers, `havik-apps spotify vlc` to install selected apps or `havik-apps --all` to install the collection. Missing apps offer installation on first interactive launch. These installs add Flathub for your user and keep apps after HavikShell is removed.

AppImage, Mizuki, Stream Goat and Antigravity management scripts run when invoked. Compatible x86-64 desktops also receive UApp when appearance and downloads are selected. It requires GTK4 and Libadwaita.

The [GDM wallpaper and Waydroid helpers](../extras/) are provided for manual review. Setup does not activate them.

---

[← Developer preset](../profiles/developer/README.md) · [Themes →](themes.md)
