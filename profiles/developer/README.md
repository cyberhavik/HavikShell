<p align="center">
  <a href="../../README.md">🐾 Home</a> &nbsp;·&nbsp; <a href="../../docs/how-it-works.md">🧭 How it works</a> &nbsp;·&nbsp; <a href="../../docs/installation.md">🐧 Install</a> &nbsp;·&nbsp; <kbd><strong>🧑‍💻 Developer</strong></kbd> &nbsp;·&nbsp; <a href="../../docs/commands.md">⌨️ Commands</a><br>
  <a href="../../docs/themes.md">🎨 Themes</a> &nbsp;·&nbsp; <a href="../../docs/privacy.md">🔐 Privacy</a> &nbsp;·&nbsp; <a href="../../docs/maintenance.md">🛠️ Maintenance</a> &nbsp;·&nbsp; <a href="../../docs/credits.md">💛 Credits</a>
</p>

# 🧑‍💻 Developer Personal Config

Choose **3** in HavikShell Setup to use the developer’s desktop settings with the HavikShell command set. Start `zsh` for the full experience. Bash is configured too. Your login shell stays the same.

## 🗂️ Inside the preset

| File | What it controls |
| --- | --- |
| [zshrc](zshrc) | Shared 50,000-entry history, directory navigation, completion menus and keyboard shortcuts |
| [bashrc](bashrc) | History, directory spelling corrections and prefix search |
| [fzf.sh](fzf.sh) | The rounded search window, colors, selection marker and layout |
| [highlighting.zsh](highlighting.zsh) | Syntax colors for commands, options, paths and errors |
| [starship.toml](starship.toml) | Two-line prompt, Git status, language versions, jobs, clock and duration |
| [ptyxis.json](ptyxis.json) | Campbell colors, bright bold text, JetBrains Mono 11, 105 × 32 starting size and directory preservation |

The first five files are also the basis of Default and Custom. Developer Personal Config adds the Campbell desktop preset, suggests Zsh first and shows the current user and working directory in the Zsh window title. The [Zsh loader](../../config/init.zsh), [Bash loader](../../config/init.bash) and [shared commands](../../config/commands.sh) handle tool detection and shortcuts.

> [!NOTE]
> This preset contains history settings, never anyone’s command history, profile IDs or credentials. The prompt shows your own username and hostname. Check screenshots before sharing them.

## 🎨 Desktop appearance

On a desktop, setup applies the preset to native Ptyxis when available. If JetBrains Mono is missing, the installer uses the Nerd Font variant when available. Run `astro-appearance` inside Ptyxis if setup was deferred. Other terminal apps keep their own colors and fonts.

## ↩️ Switch back

To go back, run HavikShell Setup again and select **1 · Default**. On a supported desktop this reapplies Catppuccin Mocha. Uninstalling restores the preferences saved before HavikShell first changed them.

---

[← Installation](../../docs/installation.md) · [Commands →](../../docs/commands.md)
