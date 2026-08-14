#!/bin/bash

baseDir=~/dotfiles/hyde/.config/hyde/themes/Crimson\ Blade/wallpapers

wallpaper=$(find "$baseDir" -maxdepth 1 -type f | shuf -n1)

echo "$wallpaper"

wallpaperPath="$wallpaper"

rm ~/dotfiles/hyde/.config/hyde/themes/Crimson\ Blade/wall.set
ln -s "$wallpaperPath" ~/dotfiles/hyde/.config/hyde/themes/Crimson\ Blade/wall.set
rm ~/dotfiles/hyde/.config/hyde/themes/Crimson\ Blade/wall.swww.png
ln -s "$wallpaperPath" ~/dotfiles/hyde/.config/hyde/themes/Crimson\ Blade/wall.swww.png
rm ~/.config/net.imput.helium/Profile\ 4/background.jpg
cp "$wallpaperPath" ~/.config/net.imput.helium/Profile\ 4/background.jpg
# swww img "$wallpaperPath" --transition-type=center --transition-fps=60 --transition-duration=1
matugen image "$wallpaperPath" --source-color-index 0 --prefer saturation
exec ~/.config/quickshell/reload-quickshell.sh
