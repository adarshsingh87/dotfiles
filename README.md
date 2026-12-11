# dotfiles

My Hyprland desktop on Arch (CachyOS). The shell is a customised build of
[end-4's illogical-impulse](https://github.com/end-4/dots-hyprland) on Quickshell. Every app's
colours are generated from the current wallpaper by [matugen](https://github.com/InioX/matugen).

![Desktop](screenshots/desktop.jpg)

## Screenshots

| | |
|---|---|
| ![Terminals](screenshots/terminals.jpg) | ![Sidebar](screenshots/sidebar.jpg) |
| Ghostty running fastfetch, Neovim and btop, all themed from the wallpaper | Right sidebar: quick toggles, notifications, calendar, to-do and timer |
| ![Overview](screenshots/overview.jpg) | ![Cheatsheet](screenshots/cheatsheet.jpg) |
| Workspace overview with search, calculator and run prompt | Keybind cheatsheet, built from the live Hyprland binds |
| ![Session menu](screenshots/session.jpg) | |
| Session menu | |

## What's in here

Each top-level folder is a [GNU Stow](https://www.gnu.org/software/stow/) package that mirrors
`$HOME`, so `stow hypr` links `hypr/.config/hypr/...` into `~/.config/hypr/...`.

| Package | What it is |
|---|---|
| `hypr` | Hyprland (Lua config), hyprlock, hypridle. Stock binds live in `hyprland/`, my changes in `custom/` |
| `quickshell` | The illogical-impulse shell: bar, sidebars, overview, launcher, notifications, lock screen, OSDs |
| `illogical-impulse` | Shell settings (`config.json`) |
| `matugen` | Colour templates for everything below, generated from the wallpaper |
| `ghostty` | Terminal. Monaspace Radon, translucent background, matugen theme |
| `fish`, `starship` | Shell and prompt |
| `nvim` | Neovim, based on kickstart.nvim with my plugins in `lua/custom/plugins` |
| `fastfetch` | System info with a custom logo |
| `vicinae` | Launcher, clipboard history and emoji picker |
| `pypr` | Pyprland: Heynote scratchpad and zoom |
| `Kvantum`, `Kde`, `Dolphin` | Qt / KDE theming and the file manager |
| `mailspring` | Light and dark matugen themes for Mailspring |
| `system` | Files outside `$HOME` (a pacman hook that keeps Mailspring's window transparent) |
| `wallpapers` | The wallpaper pool |

`kitty`, `rio`, `rofi`, `waybar`, `swaync` and `wlogout` are left over from an older HyDE setup.
Nothing launches them now, and `install.sh` doesn't stow them.

## Colours

At login, [`custom-colors.sh`](custom-colors.sh) picks a random image from `wallpapers/` and runs
`matugen image` on it. Matugen then writes colour files for Hyprland, Quickshell, Ghostty, fish,
Starship, Neovim, GTK 3/4, Qt5ct/Qt6ct, Kvantum, Vicinae, Mailspring, Zen and Helium, and the shell
reloads. Run the script again to get a new wallpaper and palette.

Because of this, the colour files in the repo change every time the wallpaper does. That churn in
`git status` is expected.

## Install

> [!WARNING]
> This is my personal setup, not a distro. The script targets Arch, and a few configs still hardcode
> `/home/nokia3310`. Read [`install.sh`](install.sh) before running it.

From a TTY on a fresh Arch install with working network:

```sh
git clone https://github.com/adarshsingh87/dotfiles ~/dotfiles
~/dotfiles/install.sh            # --no-dev, --no-apps, --no-gpu to skip parts
```

It installs the packages (repo + AUR via yay), GPU drivers, fonts and the Quickshell Python venv.
It also stows the packages; anything that conflicts is moved to `~/.dotfiles-backup-<date>`. Last, it
enables SDDM, NetworkManager and Bluetooth and sets fish as the login shell. It's safe to re-run.

`hypr/custom/env.lua` sets NVIDIA environment variables. If you don't have an NVIDIA GPU, comment
them out first or Hyprland may not start.

To take only some of the configs instead:

```sh
cd ~/dotfiles
stow --no-folding ghostty fish starship nvim
```

## Keybinds

`SUPER` is the main modifier. The ones I use most:

| Keys | Action |
|---|---|
| `SUPER` + `Return` | Terminal (Ghostty) |
| `SUPER` + `Space` | Launcher (Vicinae) |
| `SUPER` + `E` / `B` | File manager / browser |
| `SUPER` + `Q` | Close window |
| `SUPER` + `H` `J` `K` `L` or arrows | Move focus |
| `SUPER` + `1`…`9` | Go to workspace |
| `SUPER` + `SHIFT` + `1`…`0` | Move window to workspace |
| `SUPER` + `N` | Sidebar |
| `SUPER` + `A` | Notes scratchpad (Heynote) |
| `SUPER` + `V` / `.` | Clipboard history / emoji picker |
| `CTRL` + `ALT` + `Delete` | Session menu |
| `SUPER` + `/` | Keybind cheatsheet |

The full list is in the cheatsheet (`SUPER` + `/`). It reads
`hyprctl binds -j`, so any bind that has a `description = "Section: what it does"` shows up there
automatically.

## Credits

- [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) for the illogical-impulse shell, and
  [Renqwee's fork](https://github.com/Renqwee/dots-hyprland) for the extra bar/dock settings
- [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim) as the Neovim base
- Wallpapers belong to their respective artists
