-- Ported look from old HyDE setup (old wins):
--   borders.conf:1-9 gaps 2/4 border 2
--   Border colors come from matugen (templates/hyprland-colors.lua -> hyprland/colors.lua)
--   themes/theme.conf:18-29 rounding 2 blur size10 passes3
--   nvidia.conf:17 cursor no_hardware_cursors
--   userprefs.conf:23-37 touchpad natural_scroll
--   animations/fast.conf:8-26

hl.config({
	general = {
		gaps_in = 0,
		gaps_out = 2,
		border_size = 2,
		layout = "dwindle",
		resize_on_border = true,
	},
	decoration = {
		shadow = {
			enabled = true,
			range = 20,
			offset = { 0, 2 },
			render_power = 4,
			color = "rgba(00000020)",
		},
		rounding = 2,
		blur = {
			enabled = true,
			size = 10,
			passes = 3,
			new_optimizations = true,
			-- true: Electron/Chromium windows mark their surface opaque, so with false
			-- an opacity window rule makes them translucent but never blurred
			ignore_opacity = true,
			xray = false,
			special = true,
			-- vibrancy = 0.5,
			-- vibrancy_darkness = 0.25,
			-- variant = "drops",
			-- drops = {
			-- 	speed = 1,
			-- },
			-- glass = {
			-- 	size = 20,
			-- },
		},
		wobble = {
			enabled = true,
			mesh = 6,
		},
	},
	cursor = {
		no_hardware_cursors = true,
	},
	input = {
		touchpad = {
			natural_scroll = true,
			disable_while_typing = true,
		},
	},
	animations = {
		enabled = true,
	},
})

-- Fast curves from animations/fast.conf
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("md3_standard", { type = "bezier", points = { { 0.2, 0 }, { 0, 1 } } })
hl.curve("md3_decel", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("md3_accel", { type = "bezier", points = { { 0.3, 0 }, { 0.8, 0.15 } } })
hl.curve("overshot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.1 } } })
hl.curve("crazyshot", { type = "bezier", points = { { 0.1, 1.5 }, { 0.76, 0.92 } } })
hl.curve("hyprnostretch", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.0 } } })
hl.curve("fluent_decel", { type = "bezier", points = { { 0.1, 1 }, { 0, 1 } } })
hl.curve("easeInOutCirc", { type = "bezier", points = { { 0.85, 0 }, { 0.15, 1 } } })
hl.curve("easeOutCirc", { type = "bezier", points = { { 0, 0.55 }, { 0.45, 1 } } })
hl.curve("easeOutExpo", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })

-- Fast animations from animations/fast.conf:21-25
hl.animation({ leaf = "windows", enabled = true, speed = 3, bezier = "md3_decel", style = "popin 60%" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "md3_decel", style = "popin 60%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "md3_decel", style = "popin 60%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3, bezier = "md3_decel", style = "slide" })
hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3.5, bezier = "easeOutExpo", style = "slide" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 3.5, bezier = "easeOutExpo", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 3.5, bezier = "easeOutExpo", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "md3_decel", style = "slidevert" })
hl.animation({ leaf = "specialWorkspaceIn", enabled = true, speed = 3, bezier = "md3_decel", style = "slidevert" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 3, bezier = "md3_decel", style = "slidevert" })
