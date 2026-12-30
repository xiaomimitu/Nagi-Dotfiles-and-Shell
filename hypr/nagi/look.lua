return function(theme, layout)
    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

    hl.env("XCURSOR_SIZE", "24")
    hl.env("HYPRCURSOR_SIZE", "24")
    hl.env("PATH", os.getenv("HOME") .. "/.local/bin:" .. os.getenv("PATH"))

    hl.config({
        general = {
            gaps_in = math.floor(theme.gap / 2),
            gaps_out = theme.gap,
            border_size = theme.border or 2,
            layout = layout,
            col = {
                active_border = { colors = { theme.active, theme.active2, theme.active, theme.active2 }, angle = 45 },
                inactive_border = theme.inactive,
            },
            resize_on_border = true,
        },
        decoration = {
            rounding = theme.radius,
            inactive_opacity = theme.opacity or 0.94,
            blur = { enabled = true, size = 8, passes = 3, vibrancy = 0.2, popups = true },
            -- the focused window glows in the theme colour
            shadow = { enabled = true, range = 40, render_power = 3, color = theme.glow or 0x66000000,
                       color_inactive = 0x66000000 },
        },
        animations = { enabled = true },
        dwindle = { preserve_split = true },
        scrolling = { column_width = 0.5, direction = theme.direction or "right" },
        master = { new_status = "master", orientation = theme.orientation or "left" },
        misc = { force_default_wallpaper = 0, disable_hyprland_logo = true },
        input = { kb_layout = "us", follow_mouse = 1, touchpad = { natural_scroll = true } },
    })

    hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
    hl.curve("bounce", { type = "bezier", points = { { 0.3, 1.7 }, { 0.5, 1 } } })
    hl.curve("glide", { type = "bezier", points = { { 0.22, 1 }, { 0.36, 1 } } })
    hl.curve("snap", { type = "bezier", points = { { 0.1, 0.9 }, { 0.2, 1 } } })
    local s, curve = theme.speed, theme.curve or "bounce"
    local win, ws = theme.winStyle or "popin 40%", theme.wsStyle or "slidefade 60%"
    hl.animation({ leaf = "global", enabled = true, speed = s, bezier = "glide" })
    hl.animation({ leaf = "windows", enabled = true, speed = s, bezier = curve })
    hl.animation({ leaf = "windowsIn", enabled = true, speed = s, bezier = curve, style = win })
    hl.animation({ leaf = "windowsOut", enabled = true, speed = s * 0.6, bezier = "glide", style = win })
    hl.animation({ leaf = "border", enabled = true, speed = s * 1.5, bezier = "glide" })
    hl.animation({ leaf = "borderangle", enabled = true, speed = 60, bezier = "linear", style = "loop" })
    hl.animation({ leaf = "specialWorkspace", enabled = true, speed = s, bezier = curve, style = "slidefadevert -60%" })
    hl.animation({ leaf = "fade", enabled = true, speed = s * 0.7, bezier = "glide" })
    hl.animation({ leaf = "workspaces", enabled = true, speed = s, bezier = "glide", style = ws })

    hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

    -- apps that ask to be maximized would cover every other window
    hl.window_rule({ name = "nagi-no-maximize", match = { class = ".*" }, suppress_event = "maximize" })

    -- drop-down terminal (Super + `)
    hl.window_rule({ name = "nagi-term", match = { class = "nagi-term" }, workspace = "special:term" })

    -- blur behind the shell; the shell animates itself
    for _, ns in ipairs({ "nagi-bar", "nagi-popup", "nagi-dialog" }) do
        hl.layer_rule({ match = { namespace = ns }, blur = true, ignore_alpha = 0.3 })
        hl.layer_rule({ match = { namespace = ns }, no_anim = true })
    end
    -- never animate the screenshot overlay, or it ends up in the picture
    hl.layer_rule({ match = { namespace = "nagi-shot" }, no_anim = true })
    hl.layer_rule({ match = { namespace = "nagi-logout" }, no_anim = true })
    hl.layer_rule({ match = { namespace = "nagi-intro" }, no_anim = true })
end
