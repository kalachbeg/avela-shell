-- Avela: the held middle button scrolls by itself, faster the further the mouse is moved, until it is let go. Runs inside KWin (libinput 1.30 and newer).
-- It sleeps until session/scroll/tell says "on", by a short-lived device that carries the word in its name, and lets go of the mouse at "off".
if libinput:register({1}) ~= 1 then return end
local STILL, STEP, POWER, GAIN, MOST = 10, 8000, 1.25, 3.2, 9000      -- counts of the mouse that do nothing; microseconds between steps; the curve; 120 are one notch of the wheel
local WY, WX = evdev.REL_WHEEL_HI_RES, evdev.REL_HWHEEL_HI_RES
local mice, on = {}, false
local held, x, y, moved, last, ry, rx = nil, 0, 0, false, 0, 0, 0

local function rest() held = nil; libinput:timer_cancel() end
local function speed(d) local a = math.abs(d) - STILL; if a <= 0 then return 0 end; a = math.min(MOST, GAIN * a ^ POWER); return d < 0 and -a or a end

local function frame(device, events, time)
    local out, hit = {}, false
    for _, e in ipairs(events) do
        if e.usage == evdev.BTN_MIDDLE then
            hit = true
            if e.value == 1 and not held then held, x, y, moved, ry, rx = device, 0, 0, false, 0, 0
            elseif e.value == 0 and held == device then
                local click = not moved; rest()
                if click then device:prepend_frame({ { usage = evdev.BTN_MIDDLE, value = 1 } }); out[#out + 1] = e end      -- nothing was moved: an ordinary click
            else out[#out + 1] = e end
        elseif held == device and (e.usage == evdev.REL_X or e.usage == evdev.REL_Y) then
            hit = true
            if e.usage == evdev.REL_X then x = x + e.value else y = y + e.value end
        else out[#out + 1] = e end
    end
    if not hit then return nil end
    if held and not moved and math.max(math.abs(x), math.abs(y)) > STILL then moved = true; last = time; libinput:timer_set_relative(STEP) end
    return out
end

libinput:connect("timer-expired", function(now)
    if not held then return end
    local t = math.min(.05, math.max(0, now - last) / 1000000); last = now
    -- sideways only when it is clearly meant
    local across = math.abs(x) > 2 * math.abs(y)
    ry = ry - (across and 0 or speed(y)) * t; rx = rx + (across and speed(x) or 0) * t
    local ny, nx = ry < 0 and math.ceil(ry) or math.floor(ry), rx < 0 and math.ceil(rx) or math.floor(rx)
    ry = ry - ny; rx = rx - nx
    local out = {}
    if ny ~= 0 then out[#out + 1] = { usage = WY, value = math.tointeger(ny) } end
    if nx ~= 0 then out[#out + 1] = { usage = WX, value = math.tointeger(nx) } end
    if #out > 0 then held:append_frame(out) end
    libinput:timer_set_relative(STEP)
end)

local function turn(to)
    if to == on then return end
    on = to; if not on then rest() end
    for d in pairs(mice) do if on then d:connect("evdev-frame", frame) else d:disconnect("evdev-frame") end end
end

libinput:connect("new-evdev-device", function(device)
    local word = device:name():match("^Avela scroll (%a+)$")
    if word then turn(word == "on"); return end
    local has, is = device:usages(), device:udev_properties()
    if not (has[evdev.REL_X] and has[evdev.REL_Y] and has[evdev.BTN_MIDDLE] and has[evdev.REL_WHEEL]) or is.ID_INPUT_TOUCHPAD or is.ID_INPUT_POINTINGSTICK then return end
    device:enable_evdev_usage(WY); device:enable_evdev_usage(WX)
    mice[device] = true
    device:connect("device-removed", function(d) mice[d] = nil; if held == d then rest() end end)
    if on then device:connect("evdev-frame", frame) end
end)
