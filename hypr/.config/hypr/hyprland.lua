-- Hyprland config (Lua). Hyprland 0.57 reads only hyprland.lua; this is a
-- port of the old hyprland.conf (hyprlang), kept behaviourally identical.
-- API reference: /usr/share/hypr/stubs/hl.meta.lua and https://wiki.hypr.land/configuring/
-- Check before reloading: Hyprland --verify-config -c ~/.config/hypr/hyprland.lua

------------------
---- MONITORS ----
------------------

-- Auto-detect monitors (works on any system)
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "foot"
local fileManager = "thunar"
local menu        = "rofi -show drun"

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar & hyprpaper & mako & hypridle")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")

    -- Workspace presets (firefox and discord are placed by the window rules below)
    hl.exec_cmd(terminal, { workspace = "1" })
    hl.exec_cmd("firefox")
    hl.exec_cmd("discord")
    hl.exec_cmd(terminal .. " --title btop -e btop", { workspace = "3" }) -- titled for waybar's icon
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_THEME", "Nordzy-cursors")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
-- JetBrains IDE workarounds for Wayland/VM
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1")
hl.env("_JAVA_OPTIONS", "-Dsun.java2d.opengl=false")

-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    -- XWayland for X11 apps (JetBrains IDEs, etc.)
    xwayland = {
        force_zero_scaling = true,
    },

    general = {
        gaps_in  = 5,
        gaps_out = 20,

        border_size = 2,

        col = {
            active_border   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },

        resize_on_border = false,
        allow_tearing    = false,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled  = true,
            size     = 3,
            passes   = 1,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },

    -- dwindle.pseudotile no longer exists in 0.57; pseudo (SUPER+P) works without it
    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo   = false,
        focus_on_activate       = false, -- Don't steal focus when apps request it
    },
})

-- Curves and animations (same values as the old hyprland.conf)
hl.curve("easeOutQuint",   { type = "bezier", points = { { 0.23, 1 },    { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear",         { type = "bezier", points = { { 0, 0 },       { 1, 1 } } })
hl.curve("almostLinear",   { type = "bezier", points = { { 0.5, 0.5 },   { 0.75, 1 } } })
hl.curve("quick",          { type = "bezier", points = { { 0.15, 0 },    { 0.1, 1 } } })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" })

---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "dk,us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "grp:alt_shift_toggle,ctrl:nocaps",
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity  = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"
local function key(k) return mainMod .. " + " .. k end
local function exec(cmd) return hl.dsp.exec_cmd(cmd) end

hl.bind(key("Q"),         exec(terminal))
hl.bind(key("C"),         hl.dsp.window.close())
hl.bind(key("M"),         hl.dsp.exit())
hl.bind(key("E"),         exec(fileManager))
hl.bind(key("SHIFT + E"), exec(terminal .. " -e mc")) -- Midnight Commander
hl.bind(key("V"),         hl.dsp.window.float({ action = "toggle" }))
hl.bind(key("R"),         exec(menu))
hl.bind(key("P"),         hl.dsp.window.pseudo())
-- SUPER+T, not SUPER+J: J is focus-down, to match AeroSpace/GlazeWM hjkl
hl.bind(key("T"),         hl.dsp.layout("togglesplit"))
hl.bind(key("B"),         hl.dsp.layout("preselect d")) -- next window below (vertical)
hl.bind(key("N"),         hl.dsp.layout("preselect r")) -- next window right (horizontal)

-- Window groups (tabbed stacking); arrows move into/out of groups
hl.bind(key("G"),             hl.dsp.group.toggle())
hl.bind(key("SHIFT + left"),  hl.dsp.window.move({ direction = "left",  group_aware = true }))
hl.bind(key("SHIFT + right"), hl.dsp.window.move({ direction = "right", group_aware = true }))
hl.bind(key("SHIFT + up"),    hl.dsp.window.move({ direction = "up",    group_aware = true }))
hl.bind(key("SHIFT + down"),  hl.dsp.window.move({ direction = "down",  group_aware = true }))
hl.bind(key("tab"),           hl.dsp.group.next()) -- next tab in group
hl.bind(key("SHIFT + tab"),   hl.dsp.group.prev()) -- previous tab in group

-- Clipboard history
hl.bind(key("SHIFT + V"), exec('cliphist list | rofi -dmenu -p "Clipboard" | cliphist decode | wl-copy && notify-send "Clipboard" "Copied to clipboard"'))
-- Lock screen (SUPER+CTRL+L; plain SUPER+L is focus-right)
hl.bind(key("CTRL + L"), exec("hyprlock"))
-- Logout menu
hl.bind(key("Escape"), exec("wlogout"))

-- Screenshots
local shot = "~/Pictures/Screenshots/$(date +%Y%m%d_%H%M%S).png"
hl.bind("Print",          exec("grim " .. shot .. ' && notify-send "Screenshot" "Saved to ~/Pictures/Screenshots"'))
hl.bind(key("SHIFT + S"), exec('grim -g "$(slurp)" ' .. shot .. ' && notify-send "Screenshot" "Saved to ~/Pictures/Screenshots"'))
hl.bind(key("SHIFT + A"), exec('grim -g "$(slurp)" - | satty --filename - --fullscreen --output-filename ' .. shot))
hl.bind(key("SHIFT + C"), exec('grim -g "$(slurp)" - | wl-copy && notify-send "Screenshot" "Copied to clipboard"'))

-- Screen recording (wf-recorder)
hl.bind(key("SHIFT + R"), exec("~/.config/hypr/record.sh toggle"))
hl.bind(key("CTRL + R"),  exec("~/.config/hypr/record.sh toggle region"))

-- Cheatsheets and menus
hl.bind(key("F1"),         exec('hyprctl binds | rofi -dmenu -p "Keybinds"'))
hl.bind(key("F2"),         exec("~/.config/hypr/commands-menu.sh"))
hl.bind(key("F3"),         exec("~/.config/hypr/nvim-keys.sh"))
hl.bind(key("SHIFT + F3"), exec("~/.config/hypr/restart-hyprlock.sh")) -- restart hyprlock if crashed

-- Resize window to 1:1 (square)
hl.bind(key("equal"), hl.dsp.window.resize({ x = 1080, y = 1080 }))

-- Move focus with hjkl (matches AeroSpace and GlazeWM) or arrow keys
local dirs = { H = "left", J = "down", K = "up", L = "right",
               left = "left", right = "right", up = "up", down = "down" }
for k, dir in pairs(dirs) do
    hl.bind(key(k), hl.dsp.focus({ direction = dir }))
end

-- Move the focused window with SHIFT + hjkl (arrows are group-aware, above)
for _, k in ipairs({ "H", "J", "K", "L" }) do
    hl.bind(key("SHIFT + " .. k), hl.dsp.window.move({ direction = dirs[k] }))
end

-- Workspaces 1-10: switch with mainMod + [0-9], move window with SHIFT
for i = 1, 10 do
    local k = i % 10 -- 10 maps to key 0
    hl.bind(key(k),               hl.dsp.focus({ workspace = i }))
    hl.bind(key("SHIFT + " .. k), hl.dsp.window.move({ workspace = i }))
end

-- Jump to the first empty workspace (a new one, without picking a number)
hl.bind(key("SHIFT + N"), hl.dsp.focus({ workspace = "empty" }))

-- Special workspace (scratchpad)
hl.bind(key("S"),         hl.dsp.workspace.toggle_special("magic"))
hl.bind(key("SHIFT + W"), hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(key("mouse_down"), hl.dsp.focus({ workspace = "e+1" }))
hl.bind(key("mouse_up"),   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(key("mouse:272"), hl.dsp.window.drag(),   { mouse = true })
hl.bind(key("mouse:273"), hl.dsp.window.resize(), { mouse = true })

-- Fullscreen
hl.bind(key("F"), hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))

-- Screen off (mouse/key wakes). Delayed so the key release doesn't wake it at once.
hl.bind(key("F10"), exec([[sleep 0.5 && hyprctl dispatch 'hl.dsp.dpms({ action = "toggle" })']]))

-- Multimedia keys for volume and brightness (old bindel: locked + repeating)
local el = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume",  exec("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), el)
hl.bind("XF86AudioLowerVolume",  exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      el)
hl.bind("XF86AudioMute",         exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     el)
hl.bind("XF86AudioMicMute",      exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   el)
hl.bind("XF86MonBrightnessUp",   exec("brightnessctl -e4 -n2 set 5%+"),                  el)
hl.bind("XF86MonBrightnessDown", exec("brightnessctl -e4 -n2 set 5%-"),                  el)

-- Requires playerctl (old bindl: locked)
hl.bind("XF86AudioNext",  exec("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  exec("playerctl previous"),   { locked = true })

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- Workspace assignments (apps always open on their workspace)
hl.window_rule({ name = "firefox-ws2", match = { class = "^(firefox)$" }, workspace = "2" })
hl.window_rule({ name = "discord-ws3", match = { class = "^(discord)$" }, workspace = "3" })

-- Ignore maximize requests from apps
hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

-- Fix some dragging issues with XWayland
hl.window_rule({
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
