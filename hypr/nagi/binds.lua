local mod = "SUPER"
local function ipc(call)
    return hl.dsp.exec_cmd("qs -c nagi ipc call " .. call)
end
local function panel(name)
    return ipc("nagi toggle " .. name)
end

hl.bind(mod .. " + Return", hl.dsp.exec_cmd("kitty"))
hl.bind(mod .. " + Space", panel("launcher"))
hl.bind(mod .. " + T", panel("themes"))
hl.bind(mod .. " + Tab", panel("overview"))
hl.bind(mod .. " + V", panel("clipboard"))
hl.bind(mod .. " + N", panel("notifications"))
hl.bind(mod .. " + C", panel("control"))
hl.bind(mod .. " + M", panel("media"))
hl.bind(mod .. " + comma", panel("welcome"))
hl.bind(mod .. " + SHIFT + E", panel("logout"))
hl.bind(mod .. " + Escape", ipc("nagi lock"))
hl.bind(mod .. " + SHIFT + S", ipc("nagi screenshot"))
hl.bind("Print", ipc("nagi screenshot"))

hl.bind(mod .. " + slash", panel("keys"))
hl.bind(mod .. " + I", ipc("nagi intro"))
-- restart the shell if it freezes or disappears
hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd("sh -c 'qs kill -c nagi; sleep 0.3; exec qs -c nagi'"))
hl.bind(mod .. " + grave", hl.dsp.exec_cmd("$HOME/.local/bin/nagi-term"))
hl.bind(mod .. " + Y", hl.dsp.exec_cmd("$HOME/.local/bin/nagi-layout next"))
hl.bind("ALT + Tab", hl.dsp.window.cycle_next())
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
for key, d in pairs({ H = { -60, 0 }, J = { 0, 60 }, K = { 0, -60 }, L = { 60, 0 } }) do
    hl.bind(mod .. " + CTRL + " .. key, hl.dsp.window.resize({ x = d[1], y = d[2], relative = true }), { repeating = true })
end

hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mod .. " + SHIFT + Space", hl.dsp.window.float({ action = "toggle" }))

for key, dir in pairs({ H = "left", J = "down", K = "up", L = "right", left = "left", down = "down", up = "up", right = "right" }) do
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = dir }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
end
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), held)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), held)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+ && qs -c nagi ipc call osd brightness"), held)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%- && qs -c nagi ipc call osd brightness"), held)
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
