<p align="center">
  <a href="../README.md">🐾 Home</a> &nbsp;·&nbsp; <kbd><strong>🧭 How it works</strong></kbd> &nbsp;·&nbsp; <a href="installation.md">🐧 Install</a> &nbsp;·&nbsp; <a href="../profiles/developer/README.md">🧑‍💻 Developer</a> &nbsp;·&nbsp; <a href="commands.md">⌨️ Commands</a><br>
  <a href="themes.md">🎨 Themes</a> &nbsp;·&nbsp; <a href="privacy.md">🔐 Privacy</a> &nbsp;·&nbsp; <a href="maintenance.md">🛠️ Maintenance</a> &nbsp;·&nbsp; <a href="credits.md">💛 Credits</a>
</p>

# 🧭 How HavikShell works

HavikShell Setup checks which tools your system can install before it offers any choices. If it can’t find a supported package manager or an administrator tool, it switches to **home-only mode**.

## 🗺️ From download to first prompt

```mermaid
flowchart TD
    start(["Run the install command"]) --> detect["Detect Linux distribution, package manager<br/>and desktop or SSH session"]
    detect --> mode{"Choose a setup"}
    mode -->|Default| defaults["Use recommended settings<br/>for Bash and Zsh"]
    mode -->|Custom| custom["Choose shells, tools<br/>and desktop extras"]
    mode -->|Developer Personal Config| developer["Load the developer settings<br/>and Campbell desktop preset"]
    defaults --> review{"Review the plan"}
    developer --> review
    custom --> review
    review -->|Quit| cancel(["Exit without installing"])
    review -->|Confirm| packages{"Install system packages?"}
    packages -->|Yes| system["Install selected packages<br/>with sudo or doas"]
    packages -->|No| home["Keep system packages unchanged"]
    system --> prepare["Prepare HavikShell in your home folder<br/>and verify any personal downloads"]
    home --> prepare
    prepare --> backup["Back up existing shell startup files<br/>and any previous installation"]
    backup --> enable["Connect the selected shells<br/>and apply optional Ptyxis settings"]
    enable --> ready(["Open a new terminal and press Ctrl+G"])
```

The installer keeps your login shell unchanged. To undo the setup, follow the [uninstall instructions](maintenance.md#uninstall).

## ⚡ What happens when you open a terminal?

1. Bash or Zsh loads your existing startup file. The line added by HavikShell Setup then loads the [Bash](../config/init.bash) or [Zsh](../config/init.zsh) settings.
2. HavikShell loads the [shared commands](../config/commands.sh), sets up shortcuts and starts Starship and Zoxide when available.
3. Press <kbd>Ctrl</kbd> + <kbd>G</kbd> to search the command catalog with fzf. Selecting an entry puts it on the command line for review. You decide whether to run it.

[⌨️ Explore commands](commands.md) · [🔐 See which files change](privacy.md)

---

[← Quick install](../README.md#install) · [Installation →](installation.md)
