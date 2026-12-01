-- SUSEJ — config de PRUEBA para Hyprland real lanzado a mano desde una TTY
-- de la VM de desarrollo (no toca KDE ni el login). No es la config de la ISO.
--   Ctrl+Alt+F3 → login → Hyprland -c ~/Projects/susej/configs/hypr/dev-tty.lua
--   Salir: Super+Shift+E   ·   Volver a KDE: Ctrl+Alt+F1 (o F2)
local shell = os.getenv("HOME") .. "/Projects/susej/configs/quickshell/susej"

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "1" })
hl.config({
    general = { gaps_in = 5, gaps_out = 10, border_size = 2,
                col = { active_border = { colors = { "rgba(2f7bffff)", "rgba(8a3dffff)" }, angle = 45 } } },
    decoration = { rounding = 12, blur = { enabled = false }, shadow = { enabled = false } },
    animations = { enabled = false },
    cursor = { no_hardware_cursors = 1 },
    misc = { disable_hyprland_logo = true, disable_splash_rendering = true, force_default_wallpaper = 0 },
    ecosystem = { no_update_news = true, no_donation_nag = true },
})
hl.bind("SUPER + Return",    hl.dsp.exec_cmd("kitty"))
hl.bind("SUPER + D",         hl.dsp.exec_cmd("qs ipc -p " .. shell .. " call launcher toggle"))
hl.bind("SUPER + Q",         hl.dsp.window.close())
hl.bind("SUPER + SHIFT + E", hl.dsp.exit())
hl.bind("SUPER + SHIFT + R", hl.dsp.exec_cmd("pkill -x qs; qs -p " .. shell))
for i = 1, 9 do
    hl.bind("SUPER + " .. i,         hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end
hl.on("hyprland.start", function() hl.exec_cmd("qs -p " .. shell .. " > /tmp/susej-shell.log 2>&1") end)
