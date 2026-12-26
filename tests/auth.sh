#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export HOME="$sandbox" ASTRO_ROOT="$PWD" PATH="$sandbox/bin:/usr/bin:/bin" DISPLAY=:9
export XDG_STATE_HOME="$HOME/state"
unset SSH_CONNECTION
mkdir "$HOME/bin"
cat > "$HOME/cli" <<'CLI'
#!/bin/sh
echo "$*" >> "$HOME/log"
case "$*" in
    'login --status') test -e "$HOME/signed" ;;
    login|'login --no-browser') test ! -e "$HOME/cancel" || exit 2; touch "$HOME/signed" ;;
    logout) rm -f "$HOME/signed" ;;
    *) printf '%s\n' "$@" ;;
esac
CLI
chmod +x "$HOME/cli"
ln -s /bin/true "$HOME/bin/xdg-open"
cat > "$HOME/run" <<'CASE'
set -e
. "$ASTRO_ROOT/config/commands.sh"
agy status | grep -q astro-install-agy
agy on && exit 1 || test $? = 127
ln -s "$HOME/cli" "$HOME/bin/agy"
agy --help >/dev/null
test ! -e "$HOME/log"
agy on
agy -c "a test" > "$HOME/result"
test "$(cat "$HOME/result")" = "$(printf '%s\n' -c -p 'a test')"
test "$(grep -cx login "$HOME/log")" = 1
agy logout
touch "$HOME/cancel"
agy 'do not send' && exit 1 || test $? = 2
rm "$HOME/cancel"
agy 'do not send' </dev/null && exit 1 || test $? = 1
if grep -q 'do not send' "$HOME/log"; then exit 1; fi
SSH_CONNECTION=remote agy tui
grep -qx 'login --no-browser' "$HOME/log"
agy off
agy disabled && exit 1 || test $? = 1
agy login --status
rm "$HOME/bin/agy" "$HOME/log" "$HOME/signed"
CASE
# Simulate a real terminal without launching a browser or contacting a provider.
python3 - <<'PY'
import os, pty, subprocess
for shell in ('bash','zsh'):
    master, slave = pty.openpty()
    result = subprocess.run([shell,os.environ['HOME']+'/run'],stdin=slave,stderr=slave,timeout=15)
    os.close(slave)
    if result.returncode:
        print(os.read(master,4096).decode())
        result.check_returncode()
    os.close(master)
PY
echo 'Authentication tests passed'
