# susej-shell

Escritorio de SUSEJ para Hyprland, hecho con Quickshell 0.3.

```
shell.qml            entrada: una ScreenShell por pantalla, o vista previa
theme/               Theme (colores, fuentes, iconos), Metrics (responsive), Config
services/            Stats (/proc,/sys), Net (nmcli), Media (MPRIS), Desk (Hyprland)
widgets/             Glass, Ico, Txt, Clickable
modules/bar/         barra superior
modules/desktop/     fondo + reloj grande
modules/shell/       ScreenShell (Hyprland), PreviewWindow + Surface (desarrollo)
```

## Responsive
`theme/Metrics.qml` recibe el tamaño **lógico** de cada pantalla:
- `compact`: ancho < 1100 o alto < 700 (VirtualBox, 800×600, 1024×600…)
- `medium`: < 1600 × 900
- `wide`: el resto

## Ejecutar
- Hyprland: `qs -p ~/.config/quickshell/susej`
- Vista previa en cualquier escritorio: `scripts/susej-preview.sh [auto|1366x768] [captura.png]`
