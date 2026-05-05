#!/bin/bash

baseDir=~/dotfiles/hyde/.config/hyde/themes/Crimson\ Blade/wallpapers

wallpaper=$(ls "$baseDir" | shuf -n 1)

echo "$wallpaper"

wallpaperPath="$baseDir/$wallpaper"

rm ~/dotfiles/hyde/.config/hyde/themes/Crimson\ Blade/wall.set
ln -s "$wallpaperPath" ~/dotfiles/hyde/.config/hyde/themes/Crimson\ Blade/wall.set
rm ~/dotfiles/hyde/.config/hyde/themes/Crimson\ Blade/wall.swww.png
ln -s "$wallpaperPath" ~/dotfiles/hyde/.config/hyde/themes/Crimson\ Blade/wall.swww.png
rm ~/.config/net.imput.helium/Profile\ 4/background.jpg
cp "$wallpaperPath" ~/.config/net.imput.helium/Profile\ 4/background.jpg
# swww img "$wallpaperPath" --transition-type=center --transition-fps=60 --transition-duration=1
matugen image "$wallpaperPath" --source-color-index 0
exec ~/.config/quickshell/reload-quickshell.sh
