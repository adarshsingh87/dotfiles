-- Ported from dotfiles/hypr/.config/hypr/nvidia.conf:9-10,28
-- GTX 1650 present, nvidia-drm backend active
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("GBM_BACKEND", "nvidia-drm")
-- NVD_BACKEND direct intentionally skipped (needs libva-nvidia-driver, commented in old nvidia.conf:24)

-- Kvantum: old themes used Kvantum (matugen/Colloid in ~/.config/Kvantum, qt6ct style=kvantum)
-- but QT_QPA_PLATFORMTHEME=kde bypasses qt6ct, so Qt apps (dolphin) never read the Kvantum theme.
-- Force the Kvantum style while keeping kde platform integration (dialogs/icons).
-- Applies to apps launched after reload; reopen dolphin to see it.
hl.env("QT_STYLE_OVERRIDE", "kvantum")
