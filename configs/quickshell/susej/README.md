# susej-shell

Escritorio de SUSEJ para Hyprland, hecho con Quickshell 0.3.

```
shell.qml            entrada: una ScreenShell por pantalla, o vista previa
theme/               Theme (colores, fuentes, iconos), Metrics (responsive), Config
services/            Stats (/proc,/sys), Net (nmcli), Media (MPRIS), Desk (Hyprland),
                     Apps (dock), Power, Wallpapers (fondos), Notifs (notificaciones),
                     Launcher (lanzador), Quick (controles rápidos),
                     ShellState (paneles)
widgets/             Glass, Ico, Txt, Clickable, Slider, Toggle, Ring, Sparkline, BarGraph
modules/bar/         barra superior
modules/desktop/     fondo + reloj grande + selector de fondos
modules/launcher/    lanzador de apps
modules/calendar/    calendario mensual
modules/tools/       herramientas (temas, multimedia, captura, portapapeles, ventanas, clima…)
modules/quick/       controles rápidos (volumen, brillo, Wi-Fi, Bluetooth, batería)
modules/notif/       avisos emergentes, tarjeta y centro de notificaciones
modules/dock/        dock inferior, dock lateral, menú de energía, menú de app
modules/shell/       ScreenShell (Hyprland), PreviewWindow + Surface (desarrollo)
```

## Responsive
`theme/Metrics.qml` recibe el tamaño **lógico** de cada pantalla:
- `compact`: ancho < 1100 o alto < 700 (VirtualBox, 800×600, 1024×600…) — sin dock lateral
- `medium`: < 1600 × 900 — dock lateral solo iconos si alto ≥ 800 (1366×768: oculto)
- `wide`: el resto — dock lateral con etiquetas

Barra, dock y dock lateral tienen tamaños base propios por clase (`Metrics.c(compacto, mediano, grande)`).

## Ejecutar
- Hyprland: `qs -p ~/.config/quickshell/susej`
- Vista previa en cualquier escritorio: `scripts/susej-preview.sh [auto|1366x768] [captura.png]`

## Fondos (carrusel)
A pantalla completa, desde la barra o con clic derecho en el escritorio. Rueda, ←/→, clic para
centrar; Enter o clic en el central aplica; filtro por color dominante. Lista `assets/wallpapers/`,
`/usr/share/backgrounds/susej`, `~/Pictures/Wallpapers` y `~/Imágenes/Fondos`.

## Herramientas (`modules/tools/`)
`themes`, `media`, `capture`, `clipboard` (Super+V), `windows` (Super+Tab), `weather`, `welcome`,
`install`. Abrir desde fuera: `qs ipc -p <carpeta> call panel toggle <nombre>`.
Para añadir una: componente en `Overlays.qml`, nombre en `ShellState.overlays` y ficha en
`ToolsGrid.qml`. Vista previa: `SUSEJ_DEMO=<nombre>` y `SUSEJ_DEMO_STEPS="función:valor,…"`;
además `SUSEJ_DEMO_WINDOWS=n`, `SUSEJ_DEMO_LIVE=1`, `SUSEJ_DEMO=night`.
Los scripts de `scripts/` necesitan permiso de ejecución (`profiledef.sh`).

## Dock
Clic = enfocar o abrir. Clic derecho en una app = «Nueva ventana» / «Cerrar».
Solo un panel flotante abierto a la vez (monitor, energía, fondos, menú de app).

## Notificaciones
La shell es el servidor `org.freedesktop.Notifications` (sin Mako). Avisos arriba a la
derecha (6 s; críticos hasta cerrarlos), campana con contador, centro con historial
(50), «Limpiar todo» y «No molestar» (guardado en `~/.config/susej/dnd`; los críticos
se muestran igual). En la vista previa no se registra (en KDE el nombre es de Plasma):
`SUSEJ_DEMO=notif|notifcenter|dnd`. Servidor real aislado:
`dbus-run-session -- sh -c 'SUSEJ_PREVIEW=1366x768 SUSEJ_NOTIF_SERVER=1 qs -p … & sleep 2; notify-send Hola'`.

## Lanzador
Botón de apps del dock o **Super+D** (`qs ipc -p ~/.config/quickshell/susej call launcher toggle`).
Busca mientras escribes en nombre, nombre genérico, palabras clave, id y descripción
(sin distinguir acentos); sin texto, las más usadas primero (`~/.config/susej/launcher.json`).
Flechas/Tab/RePág/AvPág para moverse, Enter abre, Esc o clic fuera cierra.
Vista previa: `SUSEJ_DEMO=launcher` (+ `SUSEJ_DEMO_QUERY=texto`, `SUSEJ_DEMO_KEYS=Down,Right,Return`);
en la vista previa no abre apps ni guarda usos, solo lo registra.

## Controles rápidos
Botón de ajustes/red/batería de la barra. Volumen y silencio (`wpctl`), brillo
(`brightnessctl`, nunca baja de 1 %), Wi-Fi (`nmcli`: activar, buscar, conectar con
contraseña, desconectar), Bluetooth (`bluetoothctl power`, con `rfkill unblock`) y batería
(UPower). Sin herramienta o sin hardware → «No disponible» con el motivo. Solo consulta
mientras el panel está abierto (cada 3 s). En la vista previa lee datos reales pero **no
ejecuta acciones** (solo las registra); `SUSEJ_QS_ACTIONS=1` las ejecuta.
Demos: `SUSEJ_DEMO=quick`, `SUSEJ_DEMO=quick-actions` (llama a cada acción; usar con
herramientas simuladas en el PATH).

## Colores dinámicos (Matugen)
`theme/Matugen.qml`: al cambiar de fondo ejecuta `matugen image … -m dark --json hex
--dry-run --prefer saturation` (una vez; caché en `~/.cache/susej/palette.json`) y
`theme/Theme.qml` toma los tonos (acento tono 50, cristal 10, texto 95…) con transición
de 700 ms. Si el contraste es bajo se aclara el texto o se oscurece el acento. Interruptor
en controles rápidos › Apariencia (`~/.config/susej/settings.json`, `dynamicColors`);
apagado o sin Matugen → tema fijo SUSEJ. El rojo de avisos es siempre fijo.

## Reloj y calendario
Clic en el reloj grande o en la hora de la barra → calendario mensual (lunes primero,
hoy resaltado, ‹ › / rueda / ←→, «Hoy»). Controles rápidos › Apariencia: idioma del
reloj (español, inglés, japonés, chino) y estilo («Fino», «Negrita» o «Geométrico»: `ClockGeometrico.qml`, con color de texto o de acento), guardados en
`settings.json`. Posición: 9 predefinidas o arrastrando el reloj (`clockPos`, fracción de la
pantalla); siempre se ajusta al área libre. Japonés y chino necesitan una fuente CJK (no incluida todavía).

Vista previa: no escribe estado en `$HOME` salvo `SUSEJ_PREVIEW_WRITE=1`. Demos:
`SUSEJ_DEMO=calendar`, `SUSEJ_DEMO_SETWP=/ruta/imagen` (cambia el fondo a los 2 s).

## IPC de paneles
`quick`, `wallpaper`, `notifs`, `sysmon`, `power` y `launcher` tienen `toggle`, `open` y `close`:
`qs ipc -p <carpeta> call quick toggle`. El resto: `call panel toggle <nombre>`. Registro de energía:
`/tmp/susej-power.log` (`scripts/susej-power`).
