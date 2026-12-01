-- SUSEJ — config de PRUEBA para Hyprland anidado dentro de KDE.
-- Modificador ALT (KDE captura SUPER). No es la config de la ISO.
hl.monitor({ output = "", mode = "1280x720", position = "auto", scale = "1" })
hl.config({
    general = { gaps_in = 4, gaps_out = 8, border_size = 2 },
    misc = { disable_hyprland_logo = true, disable_splash_rendering = true },
    ecosystem = { no_update_news = true, no_donation_nag = true },
})
hl.bind("ALT + Return", hl.dsp.exec_cmd("kitty"))
hl.bind("ALT + Q", hl.dsp.window.close())
hl.bind("ALT + SHIFT + E", hl.dsp.exit())
