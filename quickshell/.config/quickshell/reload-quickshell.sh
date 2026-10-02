#!/bin/bash
# Reload QuickShell by clean respawn.
# Note: quickshell has no in-place reload signal (SIGHUP terminates it), and
# `qs ipc` exposes no reload call in this setup, so kill + start is the reload.
# Match BOTH process names: the binary runs as `qs` (symlink, autostart) or
# `quickshell`. The old script only matched `quickshell`, so it never saw the
# live `qs` instance and stacked duplicate shells on every run.

for name in qs quickshell; do
    if pgrep -x "$name" > /dev/null; then
        echo "Stopping $name..."
        pkill -x "$name"
    fi
done

# Wait up to 5 seconds for all instances to exit
for i in $(seq 1 50); do
    if ! pgrep -x qs > /dev/null && ! pgrep -x quickshell > /dev/null; then
        break
    fi
    sleep 0.1
done

# Force kill leftovers
for name in qs quickshell; do
    if pgrep -x "$name" > /dev/null; then
        echo "Force stopping $name..."
        pkill -9 -x "$name"
    fi
done

# Start a single instance, same as Hyprland autostart (bare `qs` = default config)
echo "Starting QuickShell..."
nohup qs > /dev/null 2>&1 &

echo "Done."
