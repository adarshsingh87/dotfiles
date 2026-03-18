#!/bin/bash

baseDir=~/dotfiles/hyde/.config/hyde/themes/Crimson\ Blade/wallpapers

wallpaper=$(ls "$baseDir" | shuf -n 1)

echo "$wallpaper"

wallpaperPath="$baseDir/$wallpaper"

rm ~/dotfiles/hyde/.config/hyde/themes/Crimson\ Blade/wall.set
ln -s "$wallpaperPath" ~/dotfiles/hyde/.config/hyde/themes/Crimson\ Blade/wall.set
swww img "$wallpaperPath" --transition-type=center --transition-fps=60 --transition-duration=1
matugen image "$wallpaperPath" --source-color-index 0
