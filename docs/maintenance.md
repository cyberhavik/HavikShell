<p align="center">
  <a href="../README.md">🐾 Home</a> &nbsp;·&nbsp; <a href="how-it-works.md">🧭 How it works</a> &nbsp;·&nbsp; <a href="installation.md">🐧 Install</a> &nbsp;·&nbsp; <a href="../profiles/developer/README.md">🧑‍💻 Developer</a> &nbsp;·&nbsp; <a href="commands.md">⌨️ Commands</a><br>
  <a href="themes.md">🎨 Themes</a> &nbsp;·&nbsp; <a href="privacy.md">🔐 Privacy</a> &nbsp;·&nbsp; <kbd><strong>🛠️ Maintenance</strong></kbd> &nbsp;·&nbsp; <a href="credits.md">💛 Credits</a>
</p>

# 🛠️ Update or uninstall HavikShell

## 🔎 Inspect the installer

Review the [bootstrap script](../bootstrap.sh), [package choices](../packages.sh) and [SHA-256 checks for personal downloads](../assets.sh). From an extracted copy, run `bash install.sh --default --dry-run` to preview settings. Run `bash install.sh` to open the wizard.

## ⬆️ Update

Use the install command from the [latest README](https://github.com/cyberhavik/HavikShell#install). The `update` command updates system packages.

> [!IMPORTANT]
> Save personal edits outside the managed directory before reinstalling.

<a name="uninstall"></a>

## 🧹 Uninstall

Run the following command, then open a fresh terminal.

```bash
bash ~/.local/share/astro-shell/uninstall.sh
```

If an older installation shows a missing Starship error or a blank prompt, press **Ctrl+D** at an empty prompt and open a new terminal tab. The uninstall has already finished if you saw “Files archived”.

This removes the startup hooks and font link, restores saved Ptyxis preferences and archives the managed files. System packages, caches, history and backups remain.

## 🧪 Run the tests in a temporary home

Run these from an extracted copy as a regular user with the dependencies installed.

```bash
bash tests/wizard.sh
bash tests/developer.sh
bash tests/smoke.sh
bash tests/uninstall-prompt.sh
```

The tests cover menu choices, cancellation, repeat installs, profile switching and restoration on uninstall.

---

[← Privacy](privacy.md) · [Credits →](credits.md)
