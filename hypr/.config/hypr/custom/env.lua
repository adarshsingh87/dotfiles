-- Ported from dotfiles/hypr/.config/hypr/nvidia.conf:9-10,28
-- GTX 1650 present, nvidia-drm backend active
-- Only when the nvidia module is loaded: on a machine without it (VM, AMD/Intel-only box) these
-- point Hyprland at a GBM backend that doesn't exist and it fails to start.
if is_file_exists("/proc/driver/nvidia/version") then
	hl.env("LIBVA_DRIVER_NAME", "nvidia")
	hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
	hl.env("GBM_BACKEND", "nvidia-drm")
end

-- Docked (on AC + an external monitor on the NVIDIA ports): make the GTX 1650 the primary
-- renderer. Otherwise the UHD 630 composites everything and copies each frame of the
-- 1440p screen across to NVIDIA, which saturates the iGPU and adds input lag.
-- Decided once at login; re-login after docking/undocking.
-- Escape hatch (e.g. from a TTY): touch ~/.config/hypr/custom/no-dgpu-primary
local function sh(cmd)
	local p = io.popen(cmd)
	if not p then return "" end
	local out = p:read("*a") or ""
	p:close()
	return out
end
local nvidia_pci = "/sys/bus/pci/devices/0000:01:00.0"
local on_ac = sh("cat /sys/class/power_supply/ADP0/online 2>/dev/null"):match("^1") ~= nil
-- %f frontier so "disconnected" doesn't match
local external = sh("cat " .. nvidia_pci .. "/drm/card*/card*-*/status 2>/dev/null"):match("%f[%w]connected") ~= nil
if on_ac and external and not is_file_exists(HOME .. "/.config/hypr/custom/no-dgpu-primary") then
	-- Resolve via by-path: cardN numbering can swap between boots
	local dgpu = sh("readlink -f /dev/dri/by-path/pci-0000:01:00.0-card"):gsub("%s+$", "")
	local igpu = sh("readlink -f /dev/dri/by-path/pci-0000:00:02.0-card"):gsub("%s+$", "")
	if dgpu ~= "" and igpu ~= "" then
		hl.env("AQ_DRM_DEVICES", dgpu .. ":" .. igpu)
	end
end
-- NVD_BACKEND direct intentionally skipped (needs libva-nvidia-driver, commented in old nvidia.conf:24)

-- Kvantum: old themes used Kvantum (matugen/Colloid in ~/.config/Kvantum, qt6ct style=kvantum)
-- but QT_QPA_PLATFORMTHEME=kde bypasses qt6ct, so Qt apps (dolphin) never read the Kvantum theme.
-- Force the Kvantum style while keeping kde platform integration (dialogs/icons).
-- Applies to apps launched after reload; reopen dolphin to see it.
hl.env("QT_STYLE_OVERRIDE", "kvantum")
