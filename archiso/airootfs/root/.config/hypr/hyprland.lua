-- SUSEJ — configuración de Hyprland (Lua, Hyprland 0.57+)
-- VM (SUSEJ_VM=1, lo pone ~/.zprofile con systemd-detect-virt):
--   cursor por software, sin blur, sombras ni animaciones.
-- PC real: todo encendido.
local mod   = "SUPER"
local vm    = os.getenv("SUSEJ_VM") == "1"
local shelldir = os.getenv("HOME") .. "/.config/quickshell/susej"
local shell = "qs -p " .. shelldir
local launcher = "qs ipc -p " .. shelldir .. " call launcher toggle"   -- lanzador de susej-shell
local panel = "qs ipc -p " .. shelldir .. " call panel toggle "          -- otros paneles

-- Escala: en VM siempre 1. VirtualBox (VMSVGA) envía un EDID con tamaño físico
-- falso y «auto» puede elegir una escala fraccionaria: las apps calculan mal su
-- tamaño inicial y las ventanas salen más grandes que la pantalla visible.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "1" })   -- escala fija: «auto» agrandaba todo en laptops 1080p y dejaba poco espacio

-- VM: una sola pantalla. VirtualBox ofrece hasta 8 (Virtual-1…8); si aparece otra conectada que
-- no se ve, el puntero se va a ella al cruzar el borde: la barra pasa al escritorio 2, el cursor
-- «desaparece» y los clics caen donde no se mira. Solo si Virtual-1 está conectada.
-- Para usar dos pantallas en una VM, quita este bloque.
if vm then
    local function connected(name)
        for card = 0, 3 do
            local f = io.open("/sys/class/drm/card" .. card .. "-" .. name .. "/status")
            if f then
                local st = f:read("l"); f:close()
                if st == "connected" then return true end
            end
        end
        return false
    end
    if connected("Virtual-1") then
        for i = 2, 8 do hl.monitor({ output = "Virtual-" .. i, disabled = true }) end
    end
end

hl.env("XCURSOR_THEME", "Adwaita")         -- incluido en la ISO (adwaita-cursors)
hl.env("XCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("MOZ_ENABLE_WAYLAND", "1")          -- Firefox nativo en Wayland (no XWayland)
hl.env("GDK_BACKEND", "wayland,x11")

hl.config({
    input   = { kb_layout = "us", follow_mouse = 1, touchpad = { natural_scroll = true, tap_to_click = true } },
    general = {
        gaps_in = 3, gaps_out = 4, border_size = 2, layout = "dwindle",
        col = { active_border = { colors = { "rgba(2f7bffff)", "rgba(8a3dffff)" }, angle = 45 },
                inactive_border = "rgba(0b1430cc)" },
    },
    decoration = {
        rounding = 12,
        blur   = { enabled = not vm, size = 6, passes = 2 },
        shadow = { enabled = not vm, range = 12, render_power = 3, color = "rgba(00000099)" },
    },
    animations = { enabled = not vm },
    -- Cursor siempre visible. En VM lo dibuja Hyprland (no_hardware_cursors = 1) y no salta solo
    -- (no_warps): con la integración del ratón, VirtualBox da posiciones absolutas y cada salto
    -- descoloca el puntero. hide_on_touch/tablet lo ocultan por defecto si VirtualBox usa una
    -- «tableta USB» o «multitáctil» como ratón.
    cursor  = { no_hardware_cursors = vm and 1 or 0, no_warps = vm, enable_hyprcursor = false,
                inactive_timeout = 0, hide_on_key_press = false, hide_on_touch = not vm, hide_on_tablet = false,
                zoom_rigid = false, zoom_detached_camera = false },   -- lupa: la vista sigue al cursor
    -- size_limits_tiled = false: una ventana en mosaico nunca crece más que su hueco
    -- aunque la app pida un tamaño mínimo mayor.
    misc    = { disable_hyprland_logo = true, disable_splash_rendering = true, force_default_wallpaper = 0,
                size_limits_tiled = false,
                mouse_move_focuses_monitor = not vm },      -- VM: mover el puntero nunca cambia de pantalla
    gestures = { workspace_swipe_touch = false },           -- deslizar desde el borde (táctil): nunca
    xwayland = { force_zero_scaling = true },
    ecosystem = { no_update_news = true, no_donation_nag = true },
})

-- capas de susej-shell: desenfoque detrás de barra, docks y paneles (solo PC real)
if not vm then
    hl.layer_rule({ name = "susej-blur", match = { namespace = "^susej-(bar|dock|rail|sysmon|wallpaper|notif|notifcenter|launcher|quick|calendar|overlay)$" }, blur = true, ignore_alpha = 0.3 })
end

-- ventanas flotantes (diálogos, ventanas que piden tamaño propio): nunca más grandes
-- que el área visible y centradas, para que no tapen la barra ni se corten.
hl.window_rule({ name = "susej-flotantes", match = { float = true },
                 max_size = "(monitor_w*0.9) (monitor_h*0.8)", center = true })

-- Escritorios: solo teclado y botones de la barra. Única excepción, en PC real: 3 dedos en
-- horizontal en el touchpad. Ni rueda, ni bordes, ni esquinas, en ningún modo.
if not vm then
    hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
end

-- paneles de la shell: el mismo atajo abre y cierra; Esc cierra; solo uno abierto a la vez
local function toggle(name) return hl.dsp.exec_cmd("qs ipc -p " .. shelldir .. " call " .. name .. " toggle") end
hl.bind(mod .. " + A",         toggle("quick"))       -- controles rápidos
hl.bind(mod .. " + W",         toggle("wallpaper"))   -- carrusel de fondos
hl.bind(mod .. " + N",         toggle("notifs"))      -- centro de notificaciones
hl.bind(mod .. " + M",         toggle("sysmon"))      -- monitor del sistema
hl.bind(mod .. " + SHIFT + M", toggle("sysmondesk"))  -- mostrar / ocultar el monitor fijo del escritorio (se recuerda)
hl.bind(mod .. " + X",         toggle("power"))       -- menú de energía
hl.bind(mod .. " + Escape",    toggle("bar"))         -- pantalla completa: mostrar / ocultar la barra (Esc solo no se toca)

-- apps
hl.bind(mod .. " + Return",    hl.dsp.exec_cmd("kitty"))
hl.bind(mod .. " + D",         hl.dsp.exec_cmd(launcher))
hl.bind(mod .. " + V",         hl.dsp.exec_cmd(panel .. "clipboard"))   -- historial del portapapeles
hl.bind(mod .. " + Tab",       hl.dsp.exec_cmd("qs ipc -p " .. shelldir .. " call windows next"))   -- vista de ventanas
hl.bind(mod .. " + E",         hl.dsp.exec_cmd("thunar"))
hl.bind(mod .. " + B",         hl.dsp.exec_cmd("firefox"))
-- ventanas
hl.bind(mod .. " + Q",         hl.dsp.window.close())
hl.bind(mod .. " + F",         hl.dsp.window.fullscreen({ state = 2 }))
hl.bind(mod .. " + T",         hl.dsp.window.float({ action = "toggle" }))
-- sesión
hl.bind(mod .. " + L",         hl.dsp.exec_cmd(shelldir .. "/scripts/susej-lock"))
-- desbloquear sin contraseña: solo actúa si el usuario no tiene (sesión live); funciona con la pantalla bloqueada
hl.bind(mod .. " + SHIFT + L", hl.dsp.exec_cmd(shelldir .. "/scripts/susej-unlock"), { locked = true })
hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd("pkill -x qs; " .. shell))
hl.bind(mod .. " + SHIFT + E", hl.dsp.exit())
-- escritorios
-- lupa (como la de Windows): acercar ×1,25 por pulsación hasta ×10, alejar, volver a normal
local function zoom(step)
    return function()
        local z = tonumber(hl.get_config("cursor.zoom_factor")) or 1
        z = step == 0 and 1 or math.max(1, math.min(10, z * step))
        hl.config({ cursor = { zoom_factor = z } })
    end
end
hl.bind(mod .. " + equal",         zoom(1.25), { repeating = true })       -- Super + =
hl.bind(mod .. " + SHIFT + equal", zoom(1.25), { repeating = true })       -- Super + «+» (teclado US)
hl.bind(mod .. " + KP_Add",        zoom(1.25), { repeating = true })       -- Super + «+» del teclado numérico
hl.bind(mod .. " + minus",         zoom(1 / 1.25), { repeating = true })   -- Super + -
hl.bind(mod .. " + KP_Subtract",   zoom(1 / 1.25), { repeating = true })
hl.bind(mod .. " + 0",             zoom(0))                                -- Super + 0: tamaño normal

for i = 1, 9 do
    hl.bind(mod .. " + " .. i,         hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- capturas y grabación (scripts/susej-capture): ~/Pictures/Screenshots y ~/Videos, con aviso
local capture = shelldir .. "/scripts/susej-capture "
hl.bind("Print",               hl.dsp.exec_cmd(capture .. "full"))                                          -- pantalla completa
hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd(capture .. "region"))                                        -- zona
hl.bind(mod .. " + SHIFT + G", hl.dsp.exec_cmd("qs ipc -p " .. shelldir .. " call capture record"))         -- grabar / detener

-- volumen (wpctl) y brillo (brightnessctl): se repiten al mantener y funcionan con la pantalla bloqueada
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -q set 5%+"),                       { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -q -n1 set 5%-"),                   { locked = true, repeating = true })

-- historial del portapapeles: vigilantes de wl-paste (duermen hasta que se copia algo), 50 entradas
hl.on("hyprland.start", function()
    hl.exec_cmd("wl-paste --type text --watch cliphist -max-items 50 store")
    hl.exec_cmd("wl-paste --type image --watch cliphist -max-items 50 store")
end)

-- arranque: susej-shell (registro en /tmp/susej-shell.log)
hl.on("hyprland.start", function() hl.exec_cmd(shell .. " > /tmp/susej-shell.log 2>&1") end)
