-- Avela's windows: how they look, move and answer to the keyboard.
-- Started by the Avela session. Your own changes go in ~/.config/avela/windows.lua, which is read last.

-- the title bars come first: loading them further down crashed Hyprland 0.57.2
local plugin = os.getenv("AVELA_TITLEBAR")
if plugin then hl.plugin.load(plugin) end

local home   = os.getenv("HOME")
local avela  = os.getenv("AVELA_DIR") or (home .. "/.local/share/avela")
local shell  = "quickshell ipc -p " .. avela .. "/desktop/shell.qml call ui "

-- the same dark surface and thin line as the bar and the menus
local surface, line = "1a1915", "rgba(f6f4ed21)"
local maximize = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']]

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = os.getenv("AVELA_WINDOW") and 1 or "auto" })
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")      -- the title bars are ours
hl.env("XCURSOR_SIZE", "24")

-- the keyboard you chose: from Plasma's settings, else the one of the whole system
local function keyboard(file)
    local got, f = {}, file and io.open(file)
    if f then for l in f:lines() do local k, v = l:match("^(%w+)=([%w,_:()%-]*)$"); if k then got[k] = v end end f:close() end
    return got
end
local mine, all = keyboard(home .. "/.config/kxkbrc"), keyboard("/etc/vconsole.conf")
local own = mine.Use == "true" and mine.LayoutList or ""
local has = own ~= ""

---- look
hl.config({
    general = {
        gaps_in = 5, gaps_out = 10, border_size = 1, layout = "dwindle",
        col = { active_border = line, inactive_border = line },
        resize_on_border = true, extend_border_grab_area = 12, hover_icon_on_border = true,
        snap = { enabled = true, window_gap = 12, monitor_gap = 12 },
    },
    decoration = {
        rounding = 12, rounding_power = 2,
        shadow = { enabled = true, range = 30, render_power = 3, color = "rgba(00000066)", color_inactive = "rgba(00000033)", offset = { 0, 6 } },
        blur = { enabled = true, size = 8, passes = 3, noise = 0.02, vibrancy = 0.15, popups = true },
    },
    animations = { enabled = true },
    input = { kb_layout = has and own or all.XKBLAYOUT or "us", kb_variant = has and (mine.VariantList or "") or all.XKBVARIANT or "", kb_options = has and (mine.Options or "") or all.XKBOPTIONS or "",
        follow_mouse = 2, touchpad = { natural_scroll = true } },      -- a click gives focus, not the pointer passing by
    misc = { disable_hyprland_logo = true, disable_splash_rendering = true, force_default_wallpaper = 0, background_color = "rgb(1b1a19)", focus_on_activate = true, key_press_enables_dpms = true, mouse_move_enables_dpms = true, allow_session_lock_restore = true },
    ecosystem = { no_update_news = true, no_donation_nag = true },
})

---- movement: short and soft
hl.curve("calm", { type = "bezier", points = { { 0.22, 1 }, { 0.36, 1 } } })
hl.animation({ leaf = "global",     enabled = true, speed = 3, bezier = "calm" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 3, bezier = "calm", style = "popin 94%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "calm", style = "popin 96%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "calm", style = "slide" })

---- title bars: program icon and title on the left, thin signs on the right (the plugin in titlebar/)
if hl.plugin.hyprbars then
    hl.config({ plugin = { hyprbars = {
        bar_height = 36, bar_color = "rgba(" .. surface .. "e6)", bar_blur = true, bar_part_of_window = true, bar_precedence_over_border = true,
        ["col.text"] = "rgb(f6f4ed)", bar_text_size = 13, bar_text_weight = "normal", bar_text_font = "Noto Sans", bar_text_align = "left",
        bar_padding = 9, bar_button_padding = 6, on_double_click = maximize,
    } } })
    local button = function(sign, action) hl.plugin.hyprbars.add_button({ bg_color = "rgba(00000000)", fg_color = "rgb(f6f4ed)", size = 18, icon = sign, action = action }) end
    button("close", "hyprctl dispatch 'hl.dsp.window.close()'")
    button("max",   maximize)
    button("min",   [[hyprctl dispatch 'hl.dsp.window.move({ workspace = "special:minimized", follow = false })']])
end

---- windows float like on any desktop; Super+T puts one in the grid
hl.window_rule({ name = "avela-float", match = { class = ".*" }, float = true })
for _, n in ipairs({ "bar", "dock", "system", "welcome", "control", "hint", "notifications", "history", "switcher", "tray" }) do
    hl.layer_rule({ name = "avela-" .. n, match = { namespace = "^avela-" .. n .. "$" }, blur = true, ignore_alpha = 0.4 })
end

hl.layer_rule({ name = "avela-launchpad", match = { namespace = "^avela-launchpad$" }, no_anim = true })      -- it moves and blurs by itself

---- keyboard and mouse
local key = function(k, what, opt) hl.bind("SUPER + " .. k, what, opt) end
-- a tap alone opens the launchpad; a key, click or wheel in between cancels it
for _, k in ipairs({ "SUPER_L", "SUPER_R" }) do hl.bind("SUPER + " .. k, hl.dsp.exec_cmd(shell .. "toggle launchpad"), { release = true }) end
key("A", hl.dsp.exec_cmd(shell .. "toggle launchpad"))
key("L", hl.dsp.exec_cmd(shell .. "lock"), { locked = true })
key("Q", hl.dsp.window.close())
key("T", hl.dsp.window.float({ action = "toggle" }))
key("M", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
key("F", hl.dsp.window.fullscreen({ action = "toggle" }))
key("Return", hl.dsp.exec_cmd("konsole"))
key("E", hl.dsp.exec_cmd("dolphin"))
-- the switcher: the shell hears Tab and the release of Alt; programs hear the release too
hl.bind("ALT + Tab", hl.dsp.global("avela:next"), { repeating = true })
hl.bind("ALT + SHIFT + Tab", hl.dsp.global("avela:previous"), { repeating = true })
for _, k in ipairs({ "ALT_L", "ALT_R" }) do hl.bind("ALT + " .. k, hl.dsp.global("avela:switch"), { release = true, transparent = true, non_consuming = true, ignore_mods = true }) end
hl.bind("ALT + F4", hl.dsp.window.close())
for _, d in ipairs({ "left", "right", "up", "down" }) do key(d, hl.dsp.focus({ direction = d })) end
for i = 1, 9 do
    key(tostring(i), hl.dsp.focus({ workspace = i }))
    key("SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end
key("mouse:272", hl.dsp.window.drag(), { mouse = true })
key("mouse:273", hl.dsp.window.resize(), { mouse = true })
key("mouse_down", hl.dsp.focus({ workspace = "e+1" }))
key("mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })

for k, what in pairs({ XF86AudioPlay = "play", XF86AudioPause = "play", XF86AudioNext = "next", XF86AudioPrev = "previous", XF86AudioStop = "stop" }) do hl.bind(k, hl.dsp.global("avela:media-" .. what), { locked = true }) end
for k, what in pairs({ XF86MonBrightnessUp = "brighter", XF86MonBrightnessDown = "darker" }) do hl.bind(k, hl.dsp.global("avela:" .. what), { locked = true, repeating = true }) end
-- pictures of the screen, and what was copied before
hl.bind("Print", hl.dsp.global("avela:shot"))
hl.bind("SHIFT + Print", hl.dsp.global("avela:shot-screen"))
hl.bind("ALT + Print", hl.dsp.global("avela:shot-window"))
key("SHIFT + S", hl.dsp.global("avela:shot"))
key("V", hl.dsp.global("avela:clipboard"))

hl.on("hyprland.start", function() hl.exec_cmd("until quickshell -p " .. avela .. "/desktop/shell.qml; do sleep 1; done") end)      -- comes back after a crash, also while locked

-- a real login also needs the window that asks for your password, and the wallet your login opened; in a window the desktop outside has both
if not os.getenv("AVELA_WINDOW") then
    hl.on("hyprland.start", function()
        hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
        hl.exec_cmd("sleep 3; exec python3 -I " .. avela .. "/session/autostart.py run")      -- the bar is there by then
        hl.exec_cmd("[ ! -x /usr/lib/pam_kwallet_init ] || /usr/lib/pam_kwallet_init")
    end)
end

-- title bars in the colours you chose; the colour engine writes this file
local painted = home .. "/.local/state/avela/titlebar.lua"
local t = io.open(painted); if t then t:close(); pcall(dofile, painted) end

-- what you chose in the settings app
local set = home .. "/.config/avela/settings.lua"
local s = io.open(set); if s then s:close(); dofile(set) end

local mywindows = home .. "/.config/avela/windows.lua"
local o = io.open(mywindows); if o then o:close(); dofile(mywindows) end
