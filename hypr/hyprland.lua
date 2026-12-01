-- This is an example Hyprland Lua config file.
-- Refer to the wiki for more information.
-- https://wiki.hypr.land/Configuring/Start/

-- Please note not all available settings / options are set here.
-- For a full list, see the wiki

-- You can (and should!!) split this configuration into multiple files
-- Create your files separately and then require them like this:
-- require("myColors")


------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})


---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal    = "kitty"
local fileManager = "dolphin"
local menu        = "rofi -show combi -modes \"combi,drun,window\" -combi-modes \"drun,run\""



-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
hl.on("hyprland.start", function ()
			    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE HYPRLAND_INSTANCE_SIGNATURE && systemctl --user start wallpaper.service")
			    hl.exec_cmd("hyprpaper")
			    hl.exec_cmd("blueman-applet")
			    hl.exec_cmd("qs")
			    hl.exec_cmd("hyprctl plugin load \"$HYPR_PLUGIN_DIR/lib/libhyprbars.so\"")
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

-- hl.env("XCURSOR_SIZE", "24")
-- hl.env("XCURSOR_THEME", "capitaine-cursors")
hl.env("HYPRCURSOR_SIZE", "36")
hl.env("HYPRCURSOR_THEME", "capitaine-cursors")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
-- Qt's built-in KDE theme (no Plasma needed; it activates on KDE_SESSION_VERSION)
-- reloads ~/.config/kdeglobals on a change signal, so running Qt and KDE apps
-- repaint when the wallpaper script swaps BreezeLight/BreezeDark into it.
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("KDE_SESSION_VERSION", "6")
-- Breeze (installed for its color schemes) caches toolbar colours that plain Qt
-- apps never reload; Fusion draws everything from the live palette.
hl.env("QT_STYLE_OVERRIDE", "Fusion")
-- hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme 'capitaine-cursors'")
-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
-- Colors generated from the wallpaper palette by ~/.dotfiles/wallpaper/wallpaper.py
local ok, wp = pcall(dofile, os.getenv("HOME") .. "/.cache/wallpaper/hyprland-colors.lua")
if not ok or type(wp) ~= "table" then
    wp = {}
end

hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 10,

        border_size = 1,

        col = {
            -- active_border   = { colors = {"rgba(33ccffee)", "rgba(00ff99ee)"}, angle = 45 },
	    active_border = wp.active_border or "rgba(33ccffee)",
            inactive_border = wp.inactive_border or "rgba(595959aa)",
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = true,
	extend_border_grab_area = 8,

        -- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
        allow_tearing = false,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = wp.shadow or 0xee1a1a1a,
        },

        blur = {
            enabled   = true,
            size      = 3,
            passes    = 1,
            vibrancy  = 0.1696,
        },
	-- glow = {
	--     enabled = true,
	-- },
    },

    animations = {
        enabled = true,
    },
})

-- Default curves and animations, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- Default springs
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 71.2633, dampening = 15.8273644 })

hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
-- Not using springs, because they appear not to be working correctly.
-- hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, spring = "easy" })
-- hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 2.59, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  bezier = "easeInOutCubic", style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.49, bezier = "linear",         style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint",   style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",         style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 1.94, bezier = "almostLinear",   style = "slidefade 20%" })
-- hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 1.21, bezier = "almostLinear", style = "fade" })
-- hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 1.94, bezier = "almostLinear", style = "slidefade" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })

-- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
hl.window_rule({
    name  = "no-gaps-wtv1",
    match = { float = false, workspace = "w[tv1]" },
    border_size = 0,
    rounding    = 0,
})
hl.window_rule({
    name  = "no-gaps-f1",
    match = { float = false, workspace = "f[1]" },
    border_size = 2,
    rounding    = 0,
})
hl.window_rule({
    name  = "hide-border-if-only",
    match = { float = false, workspace = "f[1] w[1]" },
    border_size = 0,
})

hl.window_rule({
    match = { workspace = "1" },
    float = true,
    no_follow_mouse = true,
    size = { 800, 500 },
})
hl.layer_rule({
    match = { namespace = "quickshell" },
    blur = true,
    -- Only blur behind painted pixels, not the transparent corners around the floating bar.
    ignore_alpha = 0.2,
})

-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper = 1,
        disable_hyprland_logo   = false,
	disable_splash_rendering = true,
	-- Let a restarted quickshell re-lock a session whose lock client died
	-- (instead of the permanent "lockscreen died" screen).
	allow_session_lock_restore = true,
    },
})

---------------
--- CURSORS ---
---------------
hl.config({
    cursor = {
        enable_hyprcursor = true,
	hide_on_key_press = true,
    },
})

---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "compose:ralt",
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = true,
	    tap_and_drag = false,
	    drag_3fg = 2,
	    scroll_factor = 0.4,
	    clickfinger_behavior = true,
	    disable_while_typing = false,
        },
    },

    gestures = {
	workspace_swipe_use_r = true,
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- Example per-device config
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Example binds, see https://wiki.hypr.land/Configuring/Basics/Binds/ for more
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal), { description = "Apps: Terminal" })
local closeWindowBind = hl.bind(mainMod .. " + C", hl.dsp.window.close(), { description = "Windows: Close window" })
-- closeWindowBind:set_enabled(false)
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"), { description = "Session: Exit Hyprland" })
-- Quickshell lock screen (quickshell/lock). `locked` so it also works while the
-- session is locked, e.g. to re-lock after restarting a crashed quickshell.
hl.bind(mainMod .. " + Escape", hl.dsp.global("quickshell:lock"), { locked = true, description = "Session: Lock screen" })
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(fileManager), { description = "Apps: File manager" })
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("emacsclient -c"), { description = "Apps: Emacs (client)" })
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("emacs"), { description = "Apps: Emacs (new instance)" })
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }), { description = "Windows: Toggle floating" })
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd(menu), { description = "Apps: App launcher" })
-- hl.bind(mainMod .. " + P", hl.dsp.window.pseudo(), { description = "Windows: Toggle pseudo-tiling" })
hl.bind(mainMod .. " + I", hl.dsp.layout("togglesplit"), { description = "Layout: Toggle split direction" })    -- dwindle only
hl.bind(mainMod .. " + O", hl.dsp.layout("movetoroot active"), { description = "Layout: Move window to root" })
hl.bind(mainMod .. " + U", hl.dsp.layout("swapsplit"), { description = "Layout: Swap split" })
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen(), { description = "Windows: Fullscreen" })
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized" }), { description = "Windows: Maximize" })

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }), { description = "Focus: Window left" })
hl.bind(mainMod .. " + H",  hl.dsp.focus({ direction = "left" }), { description = "Focus: Window left" })
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }), { description = "Focus: Window right" })
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }), { description = "Focus: Window right" })
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }), { description = "Focus: Window above" })
hl.bind(mainMod .. " + K",    hl.dsp.focus({ direction = "up" }), { description = "Focus: Window above" })
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }), { description = "Focus: Window below" })
hl.bind(mainMod .. " + J",  hl.dsp.focus({ direction = "down" }), { description = "Focus: Window below" })

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}), { description = "Workspaces: Go to workspace 1–10" })
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }), { description = "Workspaces: Move window to workspace 1–10" })
end

-- Resizing
hl.bind(mainMod .. " + M", hl.dsp.layout("splitratio 2 exact"), { description = "Layout: Maximize split ratio" })
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.layout("splitratio 1 exact"), { description = "Layout: Even split ratio" })
hl.bind(mainMod .. " + bracketleft", hl.dsp.layout("splitratio -0.5"), { description = "Layout: Shrink split" })
hl.bind(mainMod .. " + bracketright", hl.dsp.layout("splitratio 0.5"), { description = "Layout: Grow split" })

-- Example special workspace (scratchpad)
-- hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
-- hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), { description = "Workspaces: Next workspace" })
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.focus({ workspace = "e+1" }), { description = "Workspaces: Next workspace" })
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }), { description = "Workspaces: Previous workspace" })
hl.bind(mainMod .. " + SHIFT + H",   hl.dsp.focus({ workspace = "e-1" }), { description = "Workspaces: Previous workspace" })

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true, description = "Windows: Move (drag)" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Windows: Resize (drag)" })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true, description = "Media: Volume up 5%" })
hl.bind("SHIFT + XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 1%+"), { locked = true, repeating = true, description = "Media: Volume up 1%" })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true, description = "Media: Volume down 5%" })
hl.bind("SHIFT + XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%-"),      { locked = true, repeating = true, description = "Media: Volume down 1%" })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true, description = "Media: Mute output" })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true, description = "Media: Mute microphone" })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true, description = "Hardware: Brightness up" })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true, description = "Hardware: Brightness down" })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true, description = "Media: Next track" })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Media: Play / pause" })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Media: Play / pause" })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true, description = "Media: Previous track" })

-- Screenshots
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("grimblast copy area"), { description = "Screenshots: Copy area" })
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("GRIMBLAST_EDITOR=\"satty --filename\" grimblast edit area"), { description = "Screenshots: Annotate area" })

-- Custom
hl.bind(mainMod .. " + slash", hl.dsp.global("quickshell:toggle-launcher"), { description = "Shell: Launcher / keybinding help" })
hl.bind(mainMod .. " + B", hl.dsp.global("quickshell:toggle-bluetooth"), { description = "Shell: Bluetooth" })
hl.bind(mainMod .. " + T", hl.dsp.global("quickshell:toggle-tray"), { description = "Shell: System tray" })
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("rofi -show window"), { description = "Apps: Window switcher" })
hl.bind(mainMod .. " + R", hl.dsp.global("quickshell:toggle-calculator"), { description = "Shell: Calculator" })
hl.bind(mainMod .. " + A", hl.dsp.global("quickshell:toggle-audio"), { description = "Shell: Audio" })
hl.bind(mainMod .. " + N", hl.dsp.global("quickshell:toggle-network"), { description = "Shell: Network" })
hl.bind(mainMod .. " + G", hl.dsp.global("quickshell:toggle-media"), { description = "Shell: Media player" })
hl.bind(mainMod .. " + Y", hl.dsp.global("quickshell:toggle-calendar"), { description = "Shell: Calendar" })
hl.bind(mainMod .. " + Z", hl.dsp.global("quickshell:toggle-system"), { description = "Shell: System" })
hl.bind(mainMod .. " + P", hl.dsp.global("quickshell:toggle-battery"), { description = "Shell: Battery" })
hl.bind(mainMod .. " + X", hl.dsp.global("quickshell:toggle-power"), { description = "Shell: Power menu" })
hl.bind(mainMod .. " + MINUS", hl.dsp.global("quickshell:toggle-bar"), { description = "Shell: Toggle bar" })
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.global("quickshell:toggle-wallpaper"), { description = "Shell: New wallpaper" })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

hl.config({
    xwayland = {
        force_zero_scaling = true
    }
})

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})
