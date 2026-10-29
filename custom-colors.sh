#!/bin/bash

baseDir=~/dotfiles/wallpapers

mapfile -t files < <(find "$baseDir" -maxdepth 1 -type f)

if ((${#files[@]})); then
    wallpaper=${files[RANDOM % ${#files[@]}]}
else
    echo "No wallpapers found in $baseDir" >&2
    exit 1
fi

echo "$wallpaper"

wallpaperPath="$wallpaper"

rm ~/dotfiles/wallpaper.png
ln -s "$wallpaperPath" ~/dotfiles/wallpaper.png
rm ~/.config/net.imput.helium/Profile\ 4/background.jpg
cp "$wallpaperPath" ~/.config/net.imput.helium/Profile\ 4/background.jpg
# swww img "$wallpaperPath" --transition-type=center --transition-fps=60 --transition-duration=1
matugen image "$wallpaperPath" --source-color-index 0 --prefer saturation
exec ~/.config/quickshell/reload-quickshell.sh
