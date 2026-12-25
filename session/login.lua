-- The window manager under the login screen: one full-screen face, no shortcuts, nothing to start.
-- with no key bound at all Hyprland would bind its emergency keys (a terminal, among others) after an error further down
hl.bind("XF86Launch9", hl.dsp.exec_cmd("true"))

-- the keyboard: a password typed in the wrong layout never fits
local all, who, f = {}, "", io.open("/etc/vconsole.conf")
if f then for l in f:lines() do local k, v = l:match("^(%w+)=([%w,_:()%-]*)$"); if k then all[k] = v end end f:close() end
f = io.open((os.getenv("AVELA_LOGIN") or "/var/lib/avela-login/look") .. "/who.json")
if f then who = f:read("a"); f:close() end
local function mine(k) return who:match('"' .. k .. '": "([%w,_:()%-]*)"') or "" end
local has = mine("layout") ~= ""

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = os.getenv("AVELA_WINDOW") and 1 or "auto" })
hl.config({
    input = { kb_layout = has and mine("layout") or all.XKBLAYOUT or "us", kb_variant = has and mine("variant") or all.XKBVARIANT or "", kb_options = has and mine("options") or all.XKBOPTIONS or "" },
    misc = { disable_watchdog_warning = true, disable_hyprland_logo = true, disable_splash_rendering = true, force_default_wallpaper = 0, background_color = "rgb(1b1a19)" },
    animations = { enabled = false },
    ecosystem = { no_update_news = true, no_donation_nag = true },
})
hl.env("XCURSOR_SIZE", "24")
hl.on("hyprland.start", function() hl.exec_cmd("quickshell -p " .. os.getenv("AVELA_DIR") .. "/desktop/login.qml; hyprctl dispatch 'hl.dsp.exit()'") end)
