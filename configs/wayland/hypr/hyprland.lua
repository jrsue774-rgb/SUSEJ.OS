-- SUSEJ OS — Hyprland (config mínima, sin adornos)
-- VMware SVGA sin 3D: Hyprland necesita kms_swrast para inicializar EGL.
-- Kitty hereda ese override y hace segfault en dri2_query_image,
-- así que se lanza con llvmpipe.
hl.env("MESA_LOADER_DRIVER_OVERRIDE", "kms_swrast")

local terminal = "env MESA_LOADER_DRIVER_OVERRIDE=llvmpipe kitty"
local launcher = "wofi --show drun"
local mainMod = "SUPER"

hl.config({
    input = {
        kb_layout = "us",
        kb_variant = "intl",
    },
})

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprpaper &")
    hl.exec_cmd("waybar &")
    hl.exec_cmd("mako &")
    hl.exec_cmd("hypridle &")
end)

hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(launcher))
