-- nagi on Hyprland (0.55+, Lua config). Your own tweaks go in ~/.config/hypr/user.lua
local state = (os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/nagi"

-- written by nagi-theme
local ok, theme = pcall(dofile, state .. "/hypr.lua")
if not ok or type(theme) ~= "table" then
    theme = { radius = 18, gap = 12, speed = 4.5, active = "rgb(f49f71)", active2 = "rgb(e2ea86)", inactive = "rgba(32231baa)",
        layout = "dwindle", orientation = "left", direction = "right", winStyle = "popin 70%",
        wsStyle = "slidefade 30%", curve = "bounce", border = 2, opacity = 0.94 }
end

-- the theme picks the layout unless you chose one with Super+Y or the wizard
local layout = theme.layout or "dwindle"
local f = io.open(state .. "/layout")
if f then
    layout = f:read("l") or layout
    f:close()
end

require("nagi/look")(theme, layout)
require("nagi/binds")
require("nagi/start")

local user = os.getenv("HOME") .. "/.config/hypr/user.lua"
local u = io.open(user)
if u then
    u:close()
    dofile(user)
end
