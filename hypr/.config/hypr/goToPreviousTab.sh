#!/bin/bash
# Ported from dotfiles goToPreviousTab.sh.
# Hyprland 0.56+ Lua: `hyprctl dispatch` takes a Lua dispatcher expression
# (classic `hyprctl dispatch workspace 2` fails), so use hl.dsp.focus objects.

TARGET="$1"

CURRENT=$(hyprctl activeworkspace -j | jq '.id')

if [ "$CURRENT" = "$TARGET" ]; then
    hyprctl dispatch 'hl.dsp.focus({workspace="previous"})'
else
    hyprctl dispatch "hl.dsp.focus({workspace=$TARGET})"
fi
