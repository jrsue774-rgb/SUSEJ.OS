# Plan técnico — Escritorio SUSEJ (Fase 1: auditoría, 2026-12-01)

## 1. Estado actual
| Elemento | Estado |
|---|---|
| Proyecto | `archiso/` = releng limpio (archiso 92). Sin configs propias aún. |
| PC de desarrollo | Sesión **KDE Wayland** (no Hyprland). i7-1185G7, Iris Xe, 32 GB. |
| Hyprland | 0.57.2 instalado → config **Lua** (`hyprland.lua`). |
| Qt | 6.12 (base, declarative, svg, wayland, multimedia, 5compat). |
| Quickshell | No instalado. `extra/quickshell 0.3.2`. |
| En repos oficiales | matugen 4.2.0, cava 1.0.0, awww 0.12.1 (fondos). |
| No instalados | waybar, mako, hyprpaper, hyprlock, hypridle, playerctl, brightnessctl. |
| Instalados | wofi, networkmanager, bluez, pipewire, wireplumber, lm_sensors. |

## 2. Repositorios
| Repo | Licencia | Compatibilidad | Uso |
|---|---|---|---|
| **MC-shell** (Wglly) | **MIT** | Hecho en Quickshell 0.3.2 + Hyprland 0.57 Lua (= nuestras versiones). Modular: bar, dock, control, dashboard, launcher, notifications, osd, wallpaper. 11k líneas. | **Base de código** (con atribución). |
| **MacShell** (0-ss) | **MIT** | Hyprland ≥0.55 Lua, Quickshell ≥0.3. 35k líneas, muy acoplado (greeter, installer). | Tomar dock, efecto glass y vista previa de ventanas. |
| **Prism Shell** | **Sin licencia** | QS 0.3, Lua. | **Solo referencia visual.** Sin licencia = no se puede copiar código. |
| **teashopmanager/quickshell** | **Sin licencia** | — | **Solo referencia visual** (ideas de monitorización/plugins). |

## 3. Arquitectura propuesta: `susej-shell` (Quickshell 0.3.2)
Una sola shell propia y modular. Sin Waybar ni Mako, para no duplicar funciones.

```
configs/
├── hypr/            hyprland.lua, binds.lua, gestures.lua, vm.lua
└── quickshell/susej/
    ├── shell.qml        (entrada; carga módulos por pantalla)
    ├── theme/           Theme.qml (tema SUSEJ fijo + matugen), Layout.qml (breakpoints)
    ├── services/        Sys (CPU/RAM/temp/GPU/disco/red /proc+sysfs), Media (MPRIS),
    │                    Audio (PipeWire), Net (NetworkManager), BT, Battery (UPower), Cava
    ├── modules/         bar, dock, clock, sysmon, player, wallpaper, control,
    │                    notifications, launcher, osd, calendar
    ├── widgets/         componentes reutilizables (Card, Ring, Graph, Slider…)
    └── scripts/         wallpaper.sh (awww + matugen + control de contraste)
```

| Función | Herramienta |
|---|---|
| Fondos | `awww` + selector Coverflow en QML |
| Colores dinámicos | `matugen`; si el contraste falla → tema SUSEJ fijo. Interruptor auto/fijo. |
| Espectro | `cava` solo mientras haya MPRIS «Playing» (un único proceso) |
| Notificaciones | `Quickshell.Services.Notifications` (sin mako) |
| Launcher | integrado; `wofi` queda como respaldo (Super+Shift+D) |
| Bloqueo | `hyprlock` + `hypridle` (fiable y separado de la shell) |
| Brillo / multimedia | `brightnessctl`, `playerctl` |

**Responsive:** `Layout.qml` calcula breakpoints a partir del tamaño **lógico** de cada `ShellScreen`
(`width/height` ya incluyen la escala): `compact` (<1100 px), `medium` (<1500), `wide`.
- wide: como la referencia (sysmon + reproductor + fondos visibles).
- medium: widgets compactos y menos indicadores en la barra.
- compact (VirtualBox): barra mínima, dock con ocultación automática, paneles convertidos en desplegables abiertos desde la barra y scroll.

Los widgets ocultos usan `Loader { active: false }` para no consumir recursos.

## 4. Pruebas
- **Hyprland anidado dentro de KDE** (ventana redimensionable): sirve para probar el responsive en vivo sin tocar la sesión actual.
- Resoluciones de prueba: 800×600, 1024×600, 1024×768, 1280×720, 1366×768, 1600×900, 1920×1080, y escalas 1 / 1.25 / 1.5 / 2.
- Capturas con `grim` de cada caso para revisar superposiciones y recortes.
- Final: ISO en VirtualBox. `virtualbox-guest-utils` va en la ISO para el cambio dinámico de resolución.

## 5. Riesgos
- La sesión de desarrollo es KDE: lo específico de Hyprland solo se prueba anidado o en la VM.
- Las VMs sin GPU no tienen blur/sombras: se usa un perfil `vm.lua` sin efectos.
- La GPU Intel no da % de uso fácil (`intel_gpu_top` requiere root): se mostrará «no disponible» si no se puede leer.
- El wallpaper de la referencia es un personaje con copyright: no puede ir en la ISO.

## 6. Fases siguientes
2 Arquitectura (este doc) → 3 Respaldo (git tag) → 4 Base visual → 5 Funciones → 6 Responsive → 7 Integración Hyprland → 8 Pruebas → 9 ISO.
