-- Avela's windows: how they look, move and answer to the keyboard.
-- Started by the Avela session. Your own changes go in ~/.config/avela/windows.lua, which is read last.
local home   = os.getenv("HOME")
local avela  = os.getenv("AVELA_DIR") or (home .. "/.local/share/avela")
local shell  = "quickshell ipc -p " .. avela .. "/desktop/shell.qml call ui "

-- the accent the colour engine chose
local accent = "c6c452"
local f = io.open(home .. "/.config/avela-color.json")
if f then accent = f:read("a"):match('"accent":%s*"#(%x%x%x%x%x%x)"') or accent; f:close() end

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")      -- the title bars are ours
hl.env("XCURSOR_SIZE", "24")

---- look
hl.config({
    general = {
        gaps_in = 5, gaps_out = 10, border_size = 1, layout = "dwindle",
        col = { active_border = "rgba(" .. accent .. "88)", inactive_border = "rgba(f7f5f11a)" },
        resize_on_border = true, extend_border_grab_area = 12, hover_icon_on_border = true,
        snap = { enabled = true, window_gap = 12, monitor_gap = 12 },
    },
    decoration = {
        rounding = 14, rounding_power = 2.4,
        shadow = { enabled = true, range = 30, render_power = 3, color = "rgba(00000066)", color_inactive = "rgba(00000033)", offset = { 0, 6 } },
        blur = { enabled = true, size = 8, passes = 3, noise = 0.02, vibrancy = 0.15, popups = true },
    },
    animations = { enabled = true },
    input = { follow_mouse = 2, touchpad = { natural_scroll = true } },      -- a click gives focus, not the pointer passing by
    misc = { disable_hyprland_logo = true, disable_splash_rendering = true, force_default_wallpaper = 0, background_color = "rgb(1b1a19)", focus_on_activate = true },
    ecosystem = { no_update_news = true, no_donation_nag = true },
})

---- movement: short and soft
hl.curve("calm", { type = "bezier", points = { { 0.22, 1 }, { 0.36, 1 } } })
hl.animation({ leaf = "global",     enabled = true, speed = 3, bezier = "calm" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 3, bezier = "calm", style = "popin 94%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "calm", style = "popin 96%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "calm", style = "slide" })

---- title bars
if hl.plugin.hyprbars then
    hl.config({ plugin = { hyprbars = {
        bar_height = 34, bar_color = "rgba(1b1a19e6)", bar_blur = true, bar_part_of_window = true, bar_precedence_over_border = true,
        ["col.text"] = "rgb(f7f5f1)", bar_text_size = 10, bar_text_weight = "semibold", bar_text_font = "Noto Sans", bar_text_align = "center",
        bar_padding = 13, bar_button_padding = 9, icon_on_hover = true, inactive_button_color = "rgb(57524b)",
        on_double_click = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']],
    } } })
    local button = function(color, icon, action) hl.plugin.hyprbars.add_button({ bg_color = "rgb(" .. color .. ")", fg_color = "rgb(1f1a16)", size = 13, icon = icon, action = "hyprctl dispatch '" .. action .. "'" }) end
    button("d98a78", "×", "hl.dsp.window.close()")
    button(accent,   "+", [[hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })]])
    button("e7d199", "–", [[hl.dsp.window.move({ workspace = "special:minimized", follow = false })]])
end

---- windows float like on any desktop; Super+T puts one in the grid
hl.window_rule({ name = "avela-float", match = { class = ".*" }, float = true })
for _, n in ipairs({ "bar", "dock", "start", "notifications" }) do
    hl.layer_rule({ name = "avela-" .. n, match = { namespace = "^avela-" .. n .. "$" }, blur = true, ignore_alpha = 0.4 })
end

---- keyboard and mouse
local key = function(k, what, opt) hl.bind("SUPER + " .. k, what, opt) end
hl.bind("SUPER + SUPER_L", hl.dsp.exec_cmd(shell .. "toggle start"), { release = true })
key("Q", hl.dsp.window.close())
key("T", hl.dsp.window.float({ action = "toggle" }))
key("M", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
key("F", hl.dsp.window.fullscreen({ action = "toggle" }))
key("Return", hl.dsp.exec_cmd("konsole"))
key("E", hl.dsp.exec_cmd("dolphin"))
hl.bind("ALT + Tab", hl.dsp.window.cycle_next())
hl.bind("ALT + F4", hl.dsp.window.close())
for _, d in ipairs({ "left", "right", "up", "down" }) do key(d, hl.dsp.focus({ direction = d })) end
for i = 1, 9 do
    key(tostring(i), hl.dsp.focus({ workspace = i }))
    key("SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end
key("mouse:272", hl.dsp.window.drag(), { mouse = true })
key("mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })

hl.on("hyprland.start", function() hl.exec_cmd("quickshell -p " .. avela .. "/desktop/shell.qml") end)

local own = home .. "/.config/avela/windows.lua"
local o = io.open(own); if o then o:close(); dofile(own) end
