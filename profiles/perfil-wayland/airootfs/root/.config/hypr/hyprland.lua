-- SUSEJ OS — Hyprland (config mínima, sin adornos)
-- VMware SVGA sin 3D: Hyprland necesita kms_swrast para inicializar EGL.
-- Kitty hereda ese override y hace segfault en dri2_query_image,
-- así que se lanza con llvmpipe.
hl.env("MESA_LOADER_DRIVER_OVERRIDE", "kms_swrast")

local terminal = "env MESA_LOADER_DRIVER_OVERRIDE=llvmpipe kitty"
local launcher = "wofi --show drun"
local sea = "qs -c sea-shell ipc call "
local mainMod = "SUPER"

hl.config({
    input = {
        kb_layout = "us",
        kb_variant = "intl",
    },
})

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprpaper &")
    -- hl.exec_cmd("waybar &")  -- SUSEJ: Waybar OFF (Sea Shell dibuja la barra). Para volver: quita el "--" o usa Super+Shift+B.
    -- hl.exec_cmd("mako &")    -- SUSEJ: Sea Shell trae sus propias notificaciones; dos servicios chocan.
    hl.exec_cmd("qs -c sea-shell &")
    hl.exec_cmd("hypridle &")
end)

hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(sea .. "launcher toggle"))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd(sea .. "settings toggle"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd(sea .. "shell openWidget notif"))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(sea .. "widgets toggle"))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd(sea .. "dashboard toggle"))
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd(sea .. "clipboard toggle"))
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd(sea .. "power toggle"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd(sea .. "screenshot toggle"))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(sea .. "wallpaper next"))
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("waybar &")) -- SUSEJ: escape — barra de emergencia
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd(launcher))
