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
ISO Hyprland (2026-12-01): `out/susej-2026.12.01-hyprland-x86_64.iso` (copia en Windows). **Pendiente: prueba en VM.** susej-shell en `configs/quickshell/susej/`: etapas 1-3 (barra, reloj, docks, System Monitor) hechas; ISO `-shell` probada en VM (OK). ISO `-shell2` probada (tamaños aún grandes, Firefox desbordaba). Tamaños por breakpoint + arreglo de ventanas + etapa 4 (notificaciones) hechos → ISO `susej-2026.12.01-shell3-x86_64.iso`; **pendiente prueba en VM**. Etapa 5 (lanzador propio, wofi quitado) hecha y probada en vista previa; sin ISO nueva hasta que el usuario lo pida. Etapa 6 (controles rápidos) hecha en vista previa. ISO de prueba `susej-2026.12.02-shell10-x86_64.iso` (tipografía + servicios de audio en la sesión live + arreglo de audio + etapas 1-6 + español, La Paz, herramientas, atajos, fondos propios, zip, logo fastfetch, Matugen, calendario, reloj, carrusel) en Windows; **pendiente prueba en VM**. Siguiente: revisión con el documento original (cuando el usuario lo pase). Pruebas: `scripts/susej-preview.sh` en KDE; Hyprland real con `configs/hypr/dev-tty.lua` desde TTY.

### Encargo grande del 2026-12-02: código completo
Puntos 0-4 hechos, un commit por función (audio, carrusel, temas, multimedia, captura,
portapapeles, ventanas, modo noche, clima, programas, instalar, bloqueo). ISO: `-shell12` (con relojes Cyber/Pincel y reloj movible), en Windows. La más reciente es
`susej-2026.12.03-shell0.1` (posterior a `-shell12`): reloj «Geométrico» en lugar de Cyber y Pincel.
Solo comprobable en Hyprland/VM: audio, hyprlock, miniaturas de ventanas, captura y grabación
reales, hyprsunset, cliphist, instalación de programas. Pendiente: copiar el escritorio SUSEJ al
disco al instalar.

### 2026-12-06: la ISO más reciente es `-shell0.7` (= 0.6 + dock único abajo, barra/dock algo menores, pantalla completa con barra oculta: borde superior o Super+Esc), en Windows.

### 2026-12-06: `-shell0.6` = `-shell0.5` + monitor ocultable (oculto por defecto), un solo dock (lateral), 7 fondos anime + filtro de 7 colores, selector de color de acento.

### 2026-12-05: la ISO más reciente es `-shell0.5` (escala 1, márgenes menores, Super+Shift+M, lupa Super+=/-/0), en Windows. `-shell0.4` sobra (sin lupa); borrarla solo si el usuario lo autoriza.

### 2026-12-03: antes, `-shell0.3` (`-shell0.2` + botón «Desbloquear»), en Windows
Abierto en la VM: sonido, franjas y por qué Enter no desbloquea (`/tmp/susej-lock.log`).

Incluido desde `-shell0.2`:
Energía (menú con dos pantallas, `susej-power` con registro), una sola pantalla y sin gestos en VM,
cursor, atajos Super+A/W/N/M/X. Hipótesis por confirmar con `hyprctl monitors all`: segunda pantalla.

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
