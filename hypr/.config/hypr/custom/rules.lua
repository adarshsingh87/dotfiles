-- Ported windowrules from dotfiles/hypr/.config/hypr/windowrules.conf
-- Old wins: opacity/float/PiP/screenshare/jetbrains + layerrules
-- Stock hyprland/rules.lua already handles PiP/screenshare generically; these add OLD specifics

-- Re-enable blur: stock hyprland/rules.lua:7 sets no_blur=true for class .* which kills all window blur
-- Old themes/theme.conf:18-29 has blur enabled, so override it back on (custom loads after stock)

-- Scratchpad: match default workspace padding (gaps 2/4 from old borders.conf)
hl.workspace_rule({ workspace = "special:special", gaps_out = 4, gaps_in = 2 })

-- idle_inhibit fullscreen (windowrules.conf:11-13)
hl.window_rule({ match = { class = "^(.*celluloid.*)$|^(.*mpv.*)$|^(.*vlc.*)$" }, idle_inhibit = "fullscreen" })
hl.window_rule({
	match = {
		class = "^(.*LibreWolf.*)$|^(.*floorp.*)$|^(.*brave-browser.*)$|^(.*firefox.*)$|^(.*chromium.*)$|^(.*zen.*)$|^(.*vivaldi.*)$|^(.*helium.*)$",
	},
	idle_inhibit = "fullscreen",
})

-- Picture-in-Picture (windowrules.conf:16-27) + no_initial_focus (38)
hl.window_rule({
	match = { initial_title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$" },
	tag = "+picture-in-picture",
	float = true,
	keep_aspect_ratio = true,
	move = { "(monitor_w*0.73)", "(monitor_h*0.72)" },
	size = { "(monitor_w*0.25)", "(monitor_h*0.25)" },
	pin = true,
	no_initial_focus = true,
})
hl.window_rule({ match = { tag = "picture-in-picture" }, no_initial_focus = true })

-- Screen-share (windowrules.conf:29-36)
hl.window_rule({
	name = "screen_share",
	match = { title = "^.*sharing your screen\\.$" },
	tag = "+screen_share",
	opacity = 0.6,
	no_initial_focus = true,
	workspace = "special silent",
})
-- Teams for Linux screen-share indicator window
hl.window_rule({
	name = "teams_screen_share",
	match = { class = "^(teams-for-linux)$", initial_title = "^Teams for Linux - Screen is being shared$" },
	no_initial_focus = true,
	workspace = "special silent",
})

-- Opacity (windowrules.conf:40-89) - single active value, override implied
hl.window_rule({ match = { class = "^(firefox)$" }, opacity = 0.9 })
hl.window_rule({ match = { class = "^(helium)$" }, opacity = 0.9 })
hl.window_rule({ match = { class = "^(zen)$" }, opacity = 1.0 })
hl.window_rule({ match = { class = "^(brave-browser)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(code-oss)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^([Kk]iro)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^([Cc]ode)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(code-url-handler)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(code-insiders-url-handler)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(kitty)$" }, opacity = 0.8 })
-- T3 Code: window is patched transparent (/usr/local/bin/t3code-transparent-patch); theme CSS sets the see-through backgrounds
hl.window_rule({ match = { class = "^(com.t3tools.T3Code)$" }, opacity = 1.0 })
-- hl.window_rule({ match = { class = "^(com.mitchellh.ghostty)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(org.gnome.Nautilus)$" }, opacity = 0.6 })
hl.window_rule({ match = { class = "^(org.kde.ark)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(nwg-look)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(qt5ct)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(qt6ct)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(kvantummanager)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(org.pulseaudio.pavucontrol)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(blueman-manager)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(nm-applet)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(nm-connection-editor)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(org.kde.polkit-kde-authentication-agent-1)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(polkit-gnome-authentication-agent-1)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(org.freedesktop.impl.portal.desktop.gtk)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(org.freedesktop.impl.portal.desktop.hyprland)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^([Ss]team)$" }, opacity = 0.7 })
hl.window_rule({ match = { class = "^(steamwebhelper)$" }, opacity = 0.7 })
hl.window_rule({ match = { class = "^([Ss]potify)$" }, opacity = 0.7 })
hl.window_rule({ match = { initial_title = "^(Spotify Free)$" }, opacity = 0.7 })
hl.window_rule({ match = { initial_title = "^(Spotify Premium)$" }, opacity = 0.7 })
hl.window_rule({ match = { class = "^(com.github.rafostar.Clapper)$" }, opacity = 0.9 })
hl.window_rule({ match = { class = "^(com.github.tchx84.Flatseal)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(hu.kramo.Cartridges)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(com.obsproject.Studio)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(gnome-boxes)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(vesktop)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(discord)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(WebCord)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(ArmCord)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(app.drey.Warp)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(net.davidotek.pupgui2)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(yad)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(Signal)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(io.github.alainm23.planify)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(io.gitlab.theevilskeleton.Upscaler)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(com.github.unrud.VideoDownloader)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(io.gitlab.adhami3310.Impression)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(io.missioncenter.MissionCenter)$" }, opacity = 0.8 })
hl.window_rule({ match = { class = "^(io.github.flattool.Warehouse)$" }, opacity = 0.8 })

-- Float (windowrules.conf:91-101)
hl.window_rule({ match = { class = "^(Signal)$" }, float = true })
hl.window_rule({ match = { class = "^(com.github.rafostar.Clapper)$" }, float = true })
hl.window_rule({ match = { class = "^(app.drey.Warp)$" }, float = true })
hl.window_rule({ match = { class = "^(net.davidotek.pupgui2)$" }, float = true })
hl.window_rule({ match = { class = "^(yad)$" }, float = true })
hl.window_rule({ match = { class = "^(org.gnome.eog)$" }, float = true })
hl.window_rule({ match = { class = "^(io.github.alainm23.planify)$" }, float = true })
hl.window_rule({ match = { class = "^(io.gitlab.theevilskeleton.Upscaler)$" }, float = true })
hl.window_rule({ match = { class = "^(com.github.unrud.VideoDownloader)$" }, float = true })
hl.window_rule({ match = { class = "^(io.gitlab.adhami3310.Impression)$" }, float = true })
hl.window_rule({ match = { class = "^(io.missioncenter.MissionCenter)$" }, float = true })

-- Jetbrains flicker workaround (windowrules.conf:104)
hl.window_rule({ match = { class = "^(.*jetbrains.*)$", title = "^(win[0-9]+)$" }, no_initial_focus = true })
hl.window_rule({
	match = { class = "^(org.freedesktop.impl.portal.desktop.kde)$" },
	float = true,
	center = true,
	size = { "(monitor_w*0.5)", "(monitor_h*0.5)" },
})

-- Dolphin file manager: float the main window (user's old setup behavior).
-- HyDE base floated it via its floating-class regex; keep dialogs floating too.
hl.window_rule({
	match = { class = "^(org.kde.dolphin)$" },
	float = true,
	center = true,
	size = { "(monitor_w*0.5)", "(monitor_h*0.5)" },
})
hl.window_rule({
	match = { class = "^(org.kde.dolphin)$", title = "^(Progress Dialog — Dolphin)$" },
	float = true,
	center = true,
})
hl.window_rule({
	match = { class = "^(org.kde.dolphin)$", title = "^(Copying — Dolphin)$" },
	float = true,
	center = true,
})
hl.window_rule({ match = { title = "^(File Already Exists — Dolphin)$" }, float = true, center = true })
hl.window_rule({ match = { title = "^(Confirm to replace files)$" }, float = true, center = true })
hl.window_rule({ match = { title = "^(File Operation Progress)$" }, float = true, center = true })
hl.window_rule({ match = { title = "^(Properties for.*)$" }, float = true, center = true })

-- Layerrules (windowrules.conf:109-118)

-- Quickshell frost: stock sets quickshell:* ignore_alpha 0.79, which makes blur
-- ignore pixels below 79% opacity. With bar transparency at 0.45 (alpha ~0.55)
-- the bar's own pixels were ignored -> transparency without frost.
-- Lower it so translucent shell surfaces actually blur (old HyDE used 0 for rofi/swaync).
-- hl.layer_rule({ match = { namespace = "quickshell:.*" }, ignore_alpha = 0.3 })

-- Right sidebar slides in from the screen edge instead of the default layer popin
hl.layer_rule({ match = { namespace = "^quickshell:sidebarRight$" }, animation = "slide right" })
