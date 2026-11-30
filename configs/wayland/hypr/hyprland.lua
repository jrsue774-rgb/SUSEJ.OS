-- SUSEJ OS — Hyprland (config mínima, sin adornos)
-- VMware SVGA sin 3D: Hyprland necesita kms_swrast para inicializar EGL.
-- Kitty hereda ese override y hace segfault en dri2_query_image,
-- así que se lanza con llvmpipe.
hl.env("MESA_LOADER_DRIVER_OVERRIDE", "llvmpipe")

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
    hl.exec_cmd("sh ~/.config/quickshell/sea-shell/sea-wallpaper-restore.sh &") -- SUSEJ: fondo guardado (awww; si falla, hyprpaper)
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
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(sea .. "wallpaper panel")) -- SUSEJ: panel de fondos (baja desde arriba)
hl.bind(mainMod .. " + ALT + W", hl.dsp.exec_cmd("~/.config/quickshell/sea-shell/sea-toggle.sh wallpaper")) -- SUSEJ: selector completo
hl.bind(mainMod .. " + CTRL + W", hl.dsp.exec_cmd(sea .. "wallpaper next")) -- SUSEJ: siguiente fondo
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("waybar &")) -- SUSEJ: escape — barra de emergencia
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd(launcher))
