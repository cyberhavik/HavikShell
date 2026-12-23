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

The [shared command file](../config/commands.sh) includes launchers for Flatpak apps, VS Code, Spotify, Antigravity, Sofia and Astro Claude. Install and sign in to those apps separately. AppImage, Mizuki, Stream Goat and Antigravity management scripts run when invoked. Compatible x86-64 desktops also receive UApp when appearance and downloads are selected. It requires GTK4 and Libadwaita.

The [GDM wallpaper and Waydroid helpers](../extras/) are provided for manual review. Setup does not activate them.

---

[← Developer preset](../profiles/developer/README.md) · [Themes →](themes.md)
