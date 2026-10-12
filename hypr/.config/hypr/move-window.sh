#!/bin/bash
# Helper for old SUPER+SHIFT+CTRL+arrow binds (keybindings.conf:61-65).
# Floating windows move by pixels, tiled windows move directionally.
# Usage: move-window.sh DX DY DIR  (e.g. move-window.sh -30 0 l)

DX="$1"
DY="$2"
DIR="$3"

if hyprctl activewindow -j | jq -e .floating >/dev/null; then
    hyprctl dispatch "hl.dsp.window.move({x=$DX, y=$DY})"
else
    hyprctl dispatch "hl.dsp.window.move({direction=\"$DIR\"})"
fi
