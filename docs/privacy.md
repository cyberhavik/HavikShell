<p align="center">
  <a href="../README.md">🐾 Home</a> &nbsp;·&nbsp; <a href="how-it-works.md">🧭 How it works</a> &nbsp;·&nbsp; <a href="installation.md">🐧 Install</a> &nbsp;·&nbsp; <a href="../profiles/developer/README.md">🧑‍💻 Developer</a> &nbsp;·&nbsp; <a href="commands.md">⌨️ Commands</a><br>
  <a href="themes.md">🎨 Themes</a> &nbsp;·&nbsp; <kbd><strong>🔐 Privacy</strong></kbd> &nbsp;·&nbsp; <a href="maintenance.md">🛠️ Maintenance</a> &nbsp;·&nbsp; <a href="credits.md">💛 Credits</a>
</p>

# 🔐 Privacy and backups

## 🗂️ What changes on your computer

- **Startup files.** Setup adds one line to each selected startup file, `~/.bashrc` or `~/.zshrc`. It stops if a selected file is a symlink. Your existing settings load first, then HavikShell’s aliases, prompt and key bindings take precedence.
- **Local files.** The toolkit lives in `~/.local/share/astro-shell`. Backups of startup files and previous installs go to `~/.local/state/astro-shell`. Fonts are linked under `~/.local/share/fonts`. These paths keep older installations compatible.

## 🌐 What goes online

- **Search and history.** The finder downloads [tldr-pages](https://github.com/tldr-pages/tldr) on first use. `howto` searches locally, including when there’s no match. The developer preset includes history settings only.
- **Online services.** Downloads contact package and release hosts. Commands such as `search`, `yt`, `weather` and `agy` send requests to their providers when you run them. Avoid putting private information in those requests.

> [!IMPORTANT]
> Before sharing a screenshot or log, check for usernames, hostnames, file paths and private command arguments.

[↩️ Restore settings or uninstall HavikShell](maintenance.md#uninstall)

---

[← Themes](themes.md) · [Maintenance →](maintenance.md)
