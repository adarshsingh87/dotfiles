-- Ported from dotfiles/hypr/.config/hypr/monitors.conf:9
-- Laptop-only per grill decision (HDMI-A-1 disconnected, skipped)
-- Add HDMI back when plugged: eDP-1 1920x1080@60 0x0 1 + HDMI-A-1 2560x1440@60 1920x0 1
hl.monitor({
    output = "eDP-1",
    mode = "1920x1080@60",
    position = "0x0",
    scale = 1,
})
