#!/bin/bash

baseDir=~/dotfiles/wallpapers

wallpaper=$(find "$baseDir" -maxdepth 1 -type f | shuf -n1)

echo "$wallpaper"

wallpaperPath="$wallpaper"

rm ~/dotfiles/wallpaper.png
ln -s "$wallpaperPath" ~/dotfiles/wallpaper.png
rm ~/.config/net.imput.helium/Profile\ 4/background.jpg
cp "$wallpaperPath" ~/.config/net.imput.helium/Profile\ 4/background.jpg
# swww img "$wallpaperPath" --transition-type=center --transition-fps=60 --transition-duration=1
matugen image "$wallpaperPath" --source-color-index 0 --prefer saturation
exec ~/.config/quickshell/reload-quickshell.sh
