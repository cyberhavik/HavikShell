#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export ASTRO_ROOT="$sandbox/shell"
mkdir -p "$ASTRO_ROOT/bin" "$sandbox/bin"
cp -r config "$ASTRO_ROOT/"
cat > "$sandbox/bin/code" <<'STUB'
#!/bin/sh
echo "$*" > "$HOME/code-called"
STUB
cat > "$sandbox/bin/flatpak" <<'STUB'
#!/bin/sh
touch "$HOME/flatpak-called"
exit 1
STUB
cat > "$sandbox/ide" <<'STUB'
#!/bin/sh
printf '%s\n' "$@"
STUB
cat > "$ASTRO_ROOT/bin/update-antigravity" <<'STUB'
#!/bin/sh
set -e
echo "$*" >> "$HOME/install-log"
test "$*" = --ide
dir="$HOME/.local/share/antigravity-ide/bin"
mkdir -p "$dir"
cp "$HOME/../ide" "$dir/antigravity-ide"
STUB
chmod +x "$sandbox/bin/"* "$sandbox/ide" "$ASTRO_ROOT/bin/update-antigravity"
# Keep host IDE installations out of the simulated first-run PATH.
for tool in bash zsh mkdir cp awk touch cat ls grep; do
    ln -s "$(type -P "$tool")" "$sandbox/bin/$tool"
done
cat > "$sandbox/check" <<'CASE'
set -e
. "$ASTRO_ROOT/config/commands.sh"
antigravity --help >/dev/null
antigravity . </dev/null && exit 1 || test $? = 127
antigravity . && exit 1 || test $? = 127
test ! -e "$HOME/install-log"
antigravity . > "$HOME/out"
test "$(cat "$HOME/out")" = .
test "$(antigravity --new-window 'folder with spaces')" = "$(printf '%s\n' --new-window 'folder with spaces')"
test "$(cat "$HOME/install-log")" = --ide
test ! -e "$HOME/flatpak-called"
test ! -e "$HOME/code-called"
vscode .
CASE
python3 - "$sandbox" <<'PY'
import os, pathlib, pty, subprocess, sys
root = pathlib.Path(sys.argv[1])
for shell in ('bash', 'zsh'):
    home = root / shell
    home.mkdir()
    master, slave = pty.openpty()
    os.write(master, b'n\ny\n')
    result = subprocess.run([shell, root / 'check'], stdin=slave, stderr=slave,
                            env=dict(os.environ, PATH=str(root/'bin'), HOME=str(home), XDG_STATE_HOME=str(home/'state')), timeout=10)
    os.close(slave)
    if result.returncode:
        print(os.read(master,4096).decode())
        result.check_returncode()
    os.close(master)
PY
for shell in bash zsh; do
    for i in {1..30}; do [[ -s "$sandbox/$shell/code-called" ]] && break; sleep 0.05; done
    grep -qx '\.' "$sandbox/$shell/code-called"
done
echo 'Editor routing tests passed'
