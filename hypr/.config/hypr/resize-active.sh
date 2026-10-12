#!/bin/bash
# Helper for old SUPER+SHIFT+HJKL binds (keybindings.conf:54-57, resizeactive +-30).
# hl.dsp.window.resize only supports exact sizes, so read current size and
# set current+delta. Usage: resize-active.sh DX DY  (e.g. resize-active.sh 30 0)

DX="$1"
DY="$2"

eval "$(hyprctl activewindow -j | jq -r '"W=\(.size[0]) H=\(.size[1])"')"
hyprctl dispatch "hl.dsp.window.resize({x=$((W + DX)), y=$((H + DY)), \"exact\"})"
