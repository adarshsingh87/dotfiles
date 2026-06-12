#!/bin/bash

TARGET="$1"

CURRENT=$(hyprctl activeworkspace -j | jq '.id')

if [ "$CURRENT" = "$TARGET" ]; then
    hyprctl dispatch workspace previous
else
    hyprctl dispatch workspace "$TARGET"
fi
