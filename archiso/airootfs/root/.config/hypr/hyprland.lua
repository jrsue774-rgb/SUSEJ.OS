-- SUSEJ — configuración base de Hyprland (Lua, Hyprland 0.57+)
local mod = "SUPER"
local vm  = os.getenv("SUSEJ_VM") == "1"

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

hl.env("XCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")

hl.config({
    input   = { kb_layout = "us", follow_mouse = 1, touchpad = { natural_scroll = true, tap_to_click = true } },
    general = {
        gaps_in = 5, gaps_out = 10, border_size = 2, layout = "dwindle",
        col = { active_border = { colors = { "rgba(2f7bffff)", "rgba(8a3dffff)" }, angle = 45 },
                inactive_border = "rgba(0b1430cc)" },
    },
    decoration = {
        rounding = 12,
        blur   = { enabled = not vm, size = 6, passes = 2 },
        shadow = { enabled = not vm, range = 12, render_power = 3, color = "rgba(00000099)" },
    },
    animations = { enabled = not vm },
    cursor  = { no_hardware_cursors = vm and 1 or 0 },
    misc    = { disable_hyprland_logo = true, disable_splash_rendering = true, force_default_wallpaper = 0 },
    ecosystem = { no_update_news = true, no_donation_nag = true },
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

hl.bind(mod .. " + Return",    hl.dsp.exec_cmd("kitty"))
hl.bind(mod .. " + Q",         hl.dsp.window.close())
hl.bind(mod .. " + F",         hl.dsp.window.fullscreen({ state = 2 }))
hl.bind(mod .. " + T",         hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + SHIFT + E", hl.dsp.exit())
for i = 1, 9 do
    hl.bind(mod .. " + " .. i,           hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. i,   hl.dsp.window.move({ workspace = i }))
end

hl.on("hyprland.start", function() hl.exec_cmd("kitty") end)
