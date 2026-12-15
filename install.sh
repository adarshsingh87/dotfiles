#!/usr/bin/env bash
# Bootstrap a minimal Arch Linux install into this Hyprland + illogical-impulse (Quickshell) desktop.
#
# Run as your normal user (with sudo rights) from a TTY after a plain `pacstrap base linux linux-firmware`
# style install with networking working:
#
#   git clone https://github.com/adarshsingh87/dotfiles ~/dotfiles && ~/dotfiles/install.sh
#   # or: curl -fsSL <raw url>/install.sh | bash
#
# Flags:
#   --no-dev     skip dev tools / editors / databases (VS Code, Cursor, Docker, Postgres, ...)
#   --no-apps    skip personal desktop apps (Teams, Slack, Mailspring, Zen, Heynote)
#   --no-gpu     skip GPU driver detection/installation
#
# Safe to re-run: pacman/yay use --needed, conflicting files are moved to a backup dir before stowing.

set -euo pipefail

DOTFILES_REPO="https://github.com/adarshsingh87/dotfiles.git"
DOTFILES="$HOME/dotfiles"

# Stow packages that are live on the current machine. waybar, swaync, wlogout, rio and rofi are
# HyDE-era leftovers that nothing launches any more; add them here if you want them back.
STOW_PACKAGES=(
	fastfetch fish ghostty hypr illogical-impulse Kde Dolphin Kvantum kitty mailspring matugen nvim
	pypr quickshell starship vicinae
)

# ---------------------------------------------------------------------------------------------
# Packages
# ---------------------------------------------------------------------------------------------

PACMAN_BASE=(
	base-devel git stow curl wget rsync jq go-yq ripgrep bc cmake meson cpio pkgconf unzip zip
	man-db xdg-user-dirs xdg-utils pciutils dconf polkit i2c-tools libnotify
)

PACMAN_DESKTOP=(
	# Hyprland
	hyprland hyprlock hypridle hyprpicker hyprsunset hyprshot hyprcursor
	xdg-desktop-portal xdg-desktop-portal-hyprland xdg-desktop-portal-gtk xdg-desktop-portal-kde
	# Wayland utilities used by keybinds / quickshell
	wl-clipboard cliphist slurp grim swappy wf-recorder tesseract tesseract-data-eng wtype ydotool
	upower brightnessctl ddcutil geoclue fuzzel imagemagick songrec translate-shell libqalculate glib2
	# Audio
	pipewire pipewire-pulse pipewire-alsa wireplumber pavucontrol-qt playerctl cava libdbusmenu-gtk3
	# Quickshell + the Qt modules illogical-impulse needs
	quickshell qt6-5compat qt6-imageformats qt6-multimedia qt6-multimedia-ffmpeg qt6-positioning
	qt6-quicktimeline qt6-sensors qt6-svg qt6-tools qt6-translations qt6-virtualkeyboard qt6-wayland
	kirigami kdialog syntax-highlighting
	# Build deps for the quickshell python venv
	clang uv gtk4 libadwaita libsoup3 libportal-gtk4 gobject-introspection cairo
	# KDE bits (dolphin, settings, network/bluetooth applets, theming)
	bluez bluez-utils bluedevil gnome-keyring networkmanager plasma-nm polkit-kde-agent dolphin
	systemsettings plasma-integration breeze kvantum kde-cli-tools ark ffmpegthumbnailer
	# Theming
	matugen
	# Login / power
	sddm power-profiles-daemon
	# Shell + terminal + CLI
	fish starship zoxide lsd fastfetch btop neovim ghostty
	# Dependencies of cachyos-fish-config (sourced from fish/config.fish)
	bat eza fzf pkgfile tealdeer expac fisher
	# Fonts
	noto-fonts noto-fonts-cjk noto-fonts-emoji ttf-jetbrains-mono-nerd ttf-meslo-nerd
	otf-monaspace-nerdfonts ttf-victor-mono-nerd ttf-fantasque-nerd
)

AUR_DESKTOP=(
	adw-gtk-theme-git breeze-plus darkly-bin bibata-cursor-theme-bin
	otf-space-grotesk ttf-material-symbols-variable-git ttf-readex-pro ttf-rubik-vf ttf-gabarito-git
	ttf-twemoji qt6-avif-image-plugin wlogout sddm-astronaut-theme
	vicinae-bin pyprland helium-browser-bin
)

# Launched from hypr/custom/execs.lua or pypr scratchpads
AUR_APPS=(heynote-bin teams-for-linux slack-desktop mailspring zen-browser-bin)

PACMAN_DEV=(
	github-cli opencode docker docker-buildx docker-compose mpv meld micro aws-cli postgresql valkey
	flatpak
)
AUR_DEV=(
	visual-studio-code-bin cursor-bin sublime-text-4 bun-bin postman-bin hoppscotch-bin
	mongodb-compass-bin t3code-nightly-bin
)

# Python packages for ~/.local/state/quickshell/.venv (illogical-impulse sdata/uv/requirements.in)
PY_REQUIREMENTS=(
	build pillow setuptools-scm wheel pywayland psutil kde-material-you-colors materialyoucolor
	libsass material-color-utilities setproctitle click loguru pycairo pygobject tqdm numpy
	opencv-contrib-python google-auth requests
)

# ---------------------------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------------------------

WITH_DEV=1 WITH_APPS=1 WITH_GPU=1
for arg in "$@"; do
	case "$arg" in
	--no-dev) WITH_DEV=0 ;;
	--no-apps) WITH_APPS=0 ;;
	--no-gpu) WITH_GPU=0 ;;
	-h | --help)
		sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'
		exit 0
		;;
	*)
		echo "Unknown flag: $arg" >&2
		exit 1
		;;
	esac
done

c_blue=$'\e[1;34m' c_yellow=$'\e[1;33m' c_red=$'\e[1;31m' c_reset=$'\e[0m'
step() { printf '\n%s==>%s %s\n' "$c_blue" "$c_reset" "$*"; }
warn() { printf '%s!! %s%s\n' "$c_yellow" "$*" "$c_reset"; WARNINGS+=("$*"); }
die() { printf '%sxx %s%s\n' "$c_red" "$*" "$c_reset" >&2; exit 1; }
WARNINGS=()
FAILED_AUR=()

pac() {
	# Drop anything an installed package already provides (e.g. CachyOS ships tuned-ppd, which
	# provides power-profiles-daemon). Asking for the real name would make pacman offer to remove
	# the provider, and --noconfirm answers "no" to that, which aborts the whole transaction.
	local p todo=()
	for p in "$@"; do
		pacman -T "$p" &>/dev/null || todo+=("$p")
	done
	((${#todo[@]})) || return 0
	sudo pacman -S --needed --noconfirm "${todo[@]}"
}

aur() {
	# One at a time so a single broken AUR package doesn't abort the whole run.
	local p
	for p in "$@"; do
		if pacman -Qq "$p" &>/dev/null; then continue; fi
		if ! yay -S --needed --noconfirm --answerdiff None --answerclean None --removemake "$p"; then
			FAILED_AUR+=("$p")
		fi
	done
}

# ---------------------------------------------------------------------------------------------
# Preflight
# ---------------------------------------------------------------------------------------------

[[ $EUID -eq 0 ]] && die "Run as your normal user, not root (sudo is used where needed)."
[[ -f /etc/arch-release ]] || die "This script targets Arch Linux."
command -v sudo &>/dev/null || die "sudo is not installed. As root: pacman -S sudo && EDITOR=nano visudo (enable %wheel)."
sudo -v || die "sudo failed; make sure $USER is in a sudoers group."
# Keep sudo alive for the duration of the script (AUR builds can take a while).
while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done 2>/dev/null &

# curl rather than ping: ICMP is often blocked (VirtualBox NAT, some routers) when HTTPS works fine.
curl -fsS --max-time 10 -o /dev/null https://archlinux.org ||
	die "No network. Connect first (e.g. iwctl / nmcli / systemd-networkd)."

if [[ "$HOME" != "/home/nokia3310" ]]; then
	warn "Several configs hardcode /home/nokia3310 (fish/config.fish, illogical-impulse/config.json, vicinae/settings.json, hyprlock/colors.conf, quickshell FirstRunExperience.qml). Fix those paths or use the same username."
fi

# ---------------------------------------------------------------------------------------------
# 1. Base system + AUR helper
# ---------------------------------------------------------------------------------------------

step "Updating system and installing base tools"
sudo pacman -Sy --needed --noconfirm archlinux-keyring
sudo pacman -Syu --noconfirm
pac "${PACMAN_BASE[@]}"

if ! command -v yay &>/dev/null; then
	step "Bootstrapping yay"
	tmp=$(mktemp -d)
	git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
	(cd "$tmp/yay-bin" && makepkg -si --noconfirm)
	rm -rf "$tmp"
fi

# ---------------------------------------------------------------------------------------------
# 2. Packages
# ---------------------------------------------------------------------------------------------

step "Installing desktop packages (repo)"
# Arch splits hyprpm out on some builds; grab it if it exists as its own package.
pacman -Si hyprpm &>/dev/null && PACMAN_DESKTOP+=(hyprpm)
pac "${PACMAN_DESKTOP[@]}"

step "Installing desktop packages (AUR)"
aur "${AUR_DESKTOP[@]}"

if ((WITH_APPS)); then
	step "Installing personal apps (AUR)"
	aur "${AUR_APPS[@]}"
fi

if ((WITH_DEV)); then
	step "Installing dev tools"
	pac "${PACMAN_DEV[@]}"
	aur "${AUR_DEV[@]}"
	sudo systemctl enable docker.service
	sudo usermod -aG docker "$USER"
fi

# ---------------------------------------------------------------------------------------------
# 3. GPU drivers
# ---------------------------------------------------------------------------------------------

HAS_NVIDIA=0
if ((WITH_GPU)); then
	step "Detecting GPU"
	gpus=$(lspci -nn | grep -Ei 'vga|3d|display' || true)
	echo "$gpus"
	gpu_pkgs=()
	# Match vendor names only: every line says "VGA compatible controller", and "compATIble"
	# used to match a bare 'ati' pattern, so every machine got vulkan-radeon.
	if grep -qi 'intel corporation' <<<"$gpus"; then gpu_pkgs+=(intel-media-driver vulkan-intel); fi
	if grep -qiE 'advanced micro devices|\bATI\b|\bAMD\b' <<<"$gpus"; then gpu_pkgs+=(vulkan-radeon); fi
	if grep -qi nvidia <<<"$gpus"; then
		HAS_NVIDIA=1
		if pacman -T NVIDIA-MODULE &>/dev/null; then
			# A kernel module is already installed (CachyOS's installer/chwd puts in
			# linux-cachyos-nvidia-open or nvidia-580xx-dkms). nvidia-open-dkms conflicts with it,
			# and pacman --noconfirm refuses to remove it, which used to kill the script here.
			echo "An NVIDIA kernel module is already installed, keeping it."
			pacman -T nvidia-utils &>/dev/null || gpu_pkgs+=(nvidia-utils)
		else
			gpu_pkgs+=(nvidia-open-dkms nvidia-utils)
			# DKMS needs headers for every installed kernel, including CachyOS's linux-cachyos*
			for k in $(cat /usr/lib/modules/*/pkgbase 2>/dev/null | sort -u); do
				pacman -Qq "$k" &>/dev/null && gpu_pkgs+=("$k-headers")
			done
		fi
		gpu_pkgs+=(libva-nvidia-driver egl-wayland)
		# Hybrid laptop (iGPU + NVIDIA)
		if grep -qiE 'intel|advanced micro devices|\bAMD\b' <<<"$(grep -vi nvidia <<<"$gpus")"; then
			gpu_pkgs+=(nvidia-prime)
		fi
	fi
	if ((${#gpu_pkgs[@]})); then pac "${gpu_pkgs[@]}"; fi
	if ((HAS_NVIDIA)); then
		sudo systemctl enable nvidia-suspend.service nvidia-resume.service nvidia-hibernate.service
	fi
fi

# ---------------------------------------------------------------------------------------------
# 4. cachyos-fish-config (fish/config.fish sources it; it's not packaged for plain Arch)
# ---------------------------------------------------------------------------------------------

if [[ ! -f /usr/share/cachyos-fish-config/cachyos-config.fish ]]; then
	step "Installing cachyos-fish-config from GitHub"
	base=https://raw.githubusercontent.com/CachyOS/cachyos-fish-config/master
	sudo install -d /usr/share/cachyos-fish-config/conf.d
	curl -fsSL "$base/cachyos-config.fish" | sudo tee /usr/share/cachyos-fish-config/cachyos-config.fish >/dev/null
	curl -fsSL "$base/conf.d/done.fish" | sudo tee /usr/share/cachyos-fish-config/conf.d/done.fish >/dev/null
fi

# ---------------------------------------------------------------------------------------------
# 5. Dotfiles
# ---------------------------------------------------------------------------------------------

step "Linking dotfiles"
script_dir=$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)
if [[ ! -d "$DOTFILES" ]]; then
	if [[ -n "$script_dir" && -d "$script_dir/.git" && "$script_dir" != "$DOTFILES" ]]; then
		# Repo was cloned elsewhere; scripts hardcode ~/dotfiles so point it there.
		ln -s "$script_dir" "$DOTFILES"
	else
		git clone "$DOTFILES_REPO" "$DOTFILES"
	fi
fi

backup_dir="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
for pkg in "${STOW_PACKAGES[@]}"; do
	[[ -d "$DOTFILES/$pkg" ]] || { warn "stow package '$pkg' missing from repo, skipped"; continue; }
	# Move anything that would block stow out of the way.
	while IFS= read -r -d '' rel; do
		rel=${rel#./}
		target="$HOME/$rel"
		src="$DOTFILES/$pkg/$rel"
		if [[ -e "$target" || -L "$target" ]] && [[ "$(readlink -f "$target")" != "$(readlink -f "$src")" ]]; then
			mkdir -p "$backup_dir/$(dirname "$rel")"
			mv "$target" "$backup_dir/$rel"
		fi
	done < <(cd "$DOTFILES/$pkg" && find . \( -type f -o -type l \) -print0)
	# --no-folding: link files, not whole dirs, so apps writing runtime state don't dump it in the repo.
	stow --no-folding -d "$DOTFILES" -t "$HOME" -R "$pkg"
done
[[ -d "$backup_dir" ]] && warn "Pre-existing files that conflicted with the dotfiles were moved to $backup_dir"

# fish/conf.d/omf.fish sources this; oh-my-fish itself was never installed, it's a stub.
if [[ ! -f "$HOME/.local/share/omf/init.fish" ]]; then
	mkdir -p "$HOME/.local/share/omf"
	echo "# Stub to silence missing-file error at fish startup (see ~/.config/fish/conf.d/omf.fish)." \
		>"$HOME/.local/share/omf/init.fish"
fi

chmod +x "$DOTFILES/custom-colors.sh" "$HOME"/.config/hypr/*.sh "$HOME"/.config/hypr/hyprland/scripts/*.sh \
	"$HOME"/.config/hypr/custom/scripts/*.sh 2>/dev/null || true

# ---------------------------------------------------------------------------------------------
# 6. Fonts
# ---------------------------------------------------------------------------------------------

step "Installing Google Sans Flex (illogical-impulse UI font)"
gsf="$HOME/.local/share/fonts/illogical-impulse-google-sans-flex"
if [[ ! -d "$gsf" ]]; then
	git clone --depth 1 https://github.com/end-4/google-sans-flex "$gsf"
fi
fc-cache -f >/dev/null

# ---------------------------------------------------------------------------------------------
# 7. Quickshell python venv
# ---------------------------------------------------------------------------------------------

step "Creating quickshell python venv"
venv="$HOME/.local/state/quickshell/.venv"
mkdir -p "$(dirname "$venv")"
export UV_NO_MODIFY_PATH=1
# Python 3.12 is required (https://github.com/python-pillow/Pillow/issues/8089); uv downloads it if needed.
[[ -x "$venv/bin/python" ]] || uv venv --prompt .venv "$venv" -p 3.12
uv pip install --python "$venv/bin/python" "${PY_REQUIREMENTS[@]}"

# ---------------------------------------------------------------------------------------------
# 8. System configuration
# ---------------------------------------------------------------------------------------------

step "Configuring groups, modules and services"
getent group i2c >/dev/null || sudo groupadd i2c
sudo usermod -aG video,i2c,input "$USER"
echo i2c-dev | sudo tee /etc/modules-load.d/i2c-dev.conf >/dev/null

# matugen writes the helium theme policy here as your user
sudo install -d -m755 /etc/chromium/policies/managed
if [[ ! -f /etc/chromium/policies/managed/helium-theme.json ]]; then
	echo '{}' | sudo tee /etc/chromium/policies/managed/helium-theme.json >/dev/null
fi
sudo chown "$USER:$(id -gn)" /etc/chromium/policies/managed/helium-theme.json

# Mailspring: transparent window (so Hyprland blurs behind the matugen theme) + select the theme
if ((WITH_APPS)); then
	sudo install -Dm755 "$DOTFILES/system/usr/local/bin/mailspring-transparent-patch" \
		/usr/local/bin/mailspring-transparent-patch
	# Re-applies the patch after every mailspring upgrade
	sudo install -Dm644 "$DOTFILES/system/etc/pacman.d/hooks/mailspring-transparent.hook" \
		/etc/pacman.d/hooks/mailspring-transparent.hook
	if [[ -f /opt/mailspring/resources/app.asar ]]; then
		sudo /usr/local/bin/mailspring-transparent-patch
	fi
	# Automatic mode follows the system dark/light setting between the two matugen themes
	# (stowed from mailspring/.config/Mailspring/packages)
	ms_cfg="$HOME/.config/Mailspring/config.json"
	mkdir -p "$(dirname "$ms_cfg")"
	[[ -s "$ms_cfg" ]] || echo '{}' >"$ms_cfg"
	jq '.["*"].core.theme = "ui-automatic"
		| .["*"].core.appearance.darkThemeName = "ui-matugen-dark"
		| .["*"].core.appearance.lightThemeName = "ui-matugen-light"' "$ms_cfg" >"$ms_cfg.tmp"
	mv "$ms_cfg.tmp" "$ms_cfg"
fi

# SDDM with the astronaut theme
sudo install -d /etc/sddm.conf.d
sudo tee /etc/sddm.conf.d/theme.conf >/dev/null <<'EOF'
[General]
InputMethod=qtvirtualkeyboard

[Theme]
Current=sddm-astronaut-theme
EOF

# Enabled (not started) so the TTY/network you're using now stays up until reboot.
sudo systemctl enable NetworkManager.service bluetooth.service systemd-timesyncd.service
# --force replaces an existing display-manager.service alias (plasmalogin, gdm, ly...), which
# otherwise makes `enable` fail with "File ... already exists".
sudo systemctl enable --force sddm.service
for other in systemd-networkd iwd dhcpcd; do
	if systemctl is-enabled "$other.service" &>/dev/null; then
		warn "$other.service is enabled and may fight NetworkManager. Disable it once NM works: sudo systemctl disable $other"
	fi
done

# User services (no user bus in a TTY-run script, so link them directly)
wants="$HOME/.config/systemd/user/default.target.wants"
mkdir -p "$wants"
ln -sf /usr/lib/systemd/user/ydotool.service "$wants/ydotool.service"

# Default shell
if [[ "$(getent passwd "$USER" | cut -d: -f7)" != "/usr/bin/fish" ]]; then
	sudo chsh -s /usr/bin/fish "$USER"
fi

step "Applying GTK / cursor / font settings"
dbus-run-session -- bash -c '
	gsettings set org.gnome.desktop.interface gtk-theme "adw-gtk3-dark"
	gsettings set org.gnome.desktop.interface icon-theme "Adwaita"
	gsettings set org.gnome.desktop.interface cursor-theme "Bibata-Modern-Amber"
	gsettings set org.gnome.desktop.interface cursor-size 22
	gsettings set org.gnome.desktop.interface font-name "Google Sans Flex Medium 11 @opsz=11,wght=500"
	gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"
'

xdg-user-dirs-update

# ---------------------------------------------------------------------------------------------
# Done
# ---------------------------------------------------------------------------------------------

step "Finished"
if ((${#FAILED_AUR[@]})); then
	# Appended directly: warn() would also print it here, before the loop prints it again.
	WARNINGS+=("These AUR packages failed to build: ${FAILED_AUR[*]} (retry with: yay -S ${FAILED_AUR[*]})")
fi
for w in "${WARNINGS[@]}"; do printf '%s!! %s%s\n' "$c_yellow" "$w" "$c_reset"; done

cat <<'EOF'

Next steps:
  1. Reboot. SDDM starts; pick the Hyprland session.
  2. On first login custom-colors.sh picks a wallpaper and runs matugen, which generates all the
     colour files (hyprland, quickshell, ghostty, fish, kvantum, gtk, ...).
  3. Optional: re-enable the dynamic-cursors plugin from inside Hyprland:
       hyprpm update && hyprpm add https://github.com/VirtCode/hypr-dynamic-cursors && hyprpm enable dynamic-cursors
  4. Monitors: unknown displays get preferred mode / auto position. To pin a layout, add a
     `desc:` rule to ~/.config/hypr/monitors.lua (see the comments in that file).
  5. Not installed: illogical-impulse-microtex-git (LaTeX rendering in the AI sidebar). Build it from
     https://github.com/end-4/dots-hyprland/tree/main/sdata/dist-arch if you want it.
EOF
