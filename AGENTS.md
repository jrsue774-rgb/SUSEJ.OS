# Proyecto: distro Arch + Hyprland (versión WM)

## Objetivo
Distro propia basada en Arch, construida con Archiso, reproducible.
Mi parte: versión WM (Hyprland).

## Reglas
- Trabajo progresivo: una fase a la vez.
- Antes de cada fase: qué se hace, comandos exactos y dónde ejecutarlos.
- Verificar que funcione antes de avanzar.
- No borrar ni reinstalar sin revisar el error primero.
- No ejecutar scripts sin mostrar su contenido.
- Omarchy solo de referencia, no copiar.
- Respuestas cortas y directas.

## Stack
Arch, Archiso, Hyprland, Wayland, Pacman, Bash, dotfiles.
Waybar, Wofi, Kitty, Thunar, Mako, Hyprpaper, Hyprlock,
Hypridle, PipeWire, WirePlumber, Grim, Slurp.

## Estructura
distro/
├── hyprland/
├── waybar/
├── wofi/
├── kitty/
├── themes/
├── wallpapers/
├── branding/
├── scripts/
│   ├── dev-setup.sh   (web | editors | services | full | wm)
│   └── build.sh
├── archiso/           (copia de releng)
│   ├── packages.x86_64
│   └── airootfs/
└── docs/

## Fase actual
ISO actual (2026-11-24): `out/susej-2026.11.24-DIAGFIX2-x86_64.iso`, construida desde la fuente corregida (llvmpipe + Sea Shell). SHA-256 en `docs/CHANGELOG.md` §0.3.6.
Verificada en `SUSEJ-Wayland-Test` (2026-11-24): arranca con «SUSEJ (VirtualBox)» + `noapic`, aparece el asistente de Sea Shell «A desktop for Hyprland» y, al cerrarlo con Esc, el escritorio con barra, batería y apagado. ISO reconstruida con Etapa 3 (violeta/púrpura, SUSEJ OS en la barra): `out/susej-2026.11.24-DIAGFIX2-x86_64.iso`. Siguiente: etapas posteriores de personalización, solo tras tu OK.

## Hecho
- Fase 1 completada (2026-11-21): auditoría de solo lectura. ISO Wayland verificada
  (`susej-2026.11.19-x86_64.iso`). Panic anterior identificado:
  `IO-APIC + timer doesn't work!` → workaround `noapic` en el arranque de la VM.
  `journalctl -b -p 3` muestra soft lockup/RCU timer en la VM de desarrollo.
  No se reinstaló ni borró nada.
- Fase 0 completada (2026-11-21): la ISO arrancó en `SUSEJ-Wayland-Test` con `noapic`;
  sin él, kernel panic `IO-APIC + timer`. Llega a tty1 con login root automático y banner
  SUSEJ OS, pero el escritorio gráfico no inicia solo. **noapic necesario en VirtualBox.**
  Auditoría de solo lectura: no hay `.zprofile`, `.bash_profile`, servicio de WM ni display
  manager en el perfil. Sin cambios en configs ni en la ISO.
- Fase 1b completada (2026-11-21): `.zprofile` lanza Hyprland sin `exec` con
  `WLR_RENDERER_ALLOW_SOFTWARE=1` y `WLR_NO_HARDWARE_CURSORS=1`. Entrada nueva
  «SUSEJ (VirtualBox)» con `noapic` en UEFI/Syslinux/GRUB; default sin él.
- Fase 3 completada (2026-11-21): `packages.x86_64` ampliado a 178 paquetes,
  todos verificados con `pacman -Si`; sin duplicados. ISO no reconstruida.
- Fase 4 completada (2026-11-21): configs mínimas y funcionales. Hyprland 0.57.2
  usa `~/.config/hypr/hyprland.lua`; validado con `hyprland --verify-config`.
  Super+Enter → Kitty, Super+D → Wofi. Lo anterior se conserva en respaldos.
- 2026-11-22: compresión del squashfs cambiada a **zstd nivel 3**. Build minimalista:
  fuera `rofi`/`swaybg`/`swaylock` y configs heredadas (todo en backups).

## Reglas de seguridad adicionales (heredadas)
- No modificar particiones ni formatear discos.
- No instalar sobre el disco físico durante el desarrollo.
- No borrar archivos sin autorización; hacer respaldos antes de cambios importantes.
- Para root usar `pkexec` y pedir aprobación en polkit (`sudo -n` falla).
- No afirmar que algo funciona sin haberlo probado.
- Actualizar `docs/CHANGELOG.md` al terminar cada tarea.
- Decisiones de nombre, identidad visual y estilo las toma el usuario.
