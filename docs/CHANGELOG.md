# CHANGELOG

## 2026-12-01 — Reinicio desde cero
- Borrado todo el contenido anterior (perfil, configs, ISOs, work). Historial conservado en git.
- Nueva base: copia limpia de `releng` (archiso 92) en `archiso/`.

## 2026-12-01 — Fase 1: auditoría del escritorio
- Revisados prism-shell, MacShell, teashopmanager/quickshell y MC-shell (licencias, versiones, dependencias).
- Plan en `docs/PLAN-escritorio.md`. Sin cambios en el sistema ni en la ISO.

## 2026-12-01 — Fase 3: dependencias de desarrollo (PC)
- Instalados desde archive.archlinux.org (mirrors 404 con BD del 18-nov; mismas versiones, sin -Syu): quickshell 0.3.2, matugen 4.2.0, cava 1.0.0, awww 0.12.1, playerctl, brightnessctl, wl-clipboard, inter-font, ttf-nerd-fonts-symbols, papirus-icon-theme, hyprlock, hypridle (+ libdwarf, cpptrace, jemalloc). Todos verificados.
- `configs/hypr/dev-nested.lua` (config de prueba aislada). Hyprland anidado en KDE **falla**: el PC de desarrollo es VM VirtualBox (vmwgfx) → `no allocator available`. Sin cambios en KDE ni en ~/.config/hypr.

## 2026-12-01 — ISO base construida
- `out/archlinux-2026.12.01-x86_64.iso` (1,3 GB, releng puro, sin escritorio). sha256 07ae45b2…f8.
- Copiada a Windows: `susej-base-20261201-x86_64.iso` (checksum verificado).
- Respaldo encontrado en la carpeta compartida: ISOs anteriores `susej-20261130-*.iso` siguen en Windows.

## 2026-12-01 — ISO con Hyprland
- `archiso/`: +16 paquetes (hyprland, xdg-desktop-portal-hyprland, kitty, mesa, polkit, pipewire[-pulse/-alsa], wireplumber, fuentes Noto/Inter/Nerd Symbols, papirus, wl-clipboard, grim, slurp); `virtualbox-guest-utils-nox` → `virtualbox-guest-utils`.
- `airootfs/root/.zprofile`: Hyprland automático en tty1 (sin `exec`; `susej.nogui` lo desactiva). En VM: sin blur/sombras/animaciones y cursor por software.
- `airootfs/root/.config/hypr/hyprland.lua`: config base (Super+Enter Kitty, Super+Q cerrar, Super+1..9, Super+Shift+E salir, gesto 3 dedos).
- Arranque: entradas «SUSEJ VirtualBox (noapic)» UEFI y BIOS. Nombre `susej`, squashfs zstd-3.
- ISO: `out/susej-2026.12.01-hyprland-x86_64.iso` (1,7 GB), copiada a Windows. **Pendiente: prueba en VM.**

## 2026-12-01 — susej-shell etapa 1: barra superior + reloj central
- `configs/quickshell/susej/` (Quickshell 0.3.2): tema, métricas responsive (compact/medium/wide por tamaño lógico), servicios reales (Stats /proc+/sys, Net nmcli, Media MPRIS, Desk Hyprland), barra (logo, escritorios, mini reproductor, CPU/RAM/temp/red/batería, hora, notificaciones) y reloj grande.
- Fondo original `susej-noche.png` (generado por `assets/wallpapers/generar-noche.py`, CC0) y logo SVG propio.
- Vista previa en KDE: `scripts/susej-preview.sh`. Capturas 1920×1080, 1366×768, 800×600 en `docs/capturas/`.
- `configs/hypr/dev-tty.lua` (antes dev-nested.lua): prueba de Hyprland real desde TTY.
- Atribuciones en `configs/quickshell/susej/THIRD-PARTY.md` (MC-shell MIT).

## 2026-12-01 — susej-shell etapa 2: dock inferior y dock lateral
- `modules/dock/`: Dock (centrado, zoom al pasar el cursor, etiqueta, indicador de app abierta, apps abiertas no fijadas tras separador), SideDock (Apps, Inicio, Archivos, Terminal, Navegador, Juegos, Energía), PowerMenu, AppIcon.
- `services/Apps.qml`: apps reales desde .desktop (primera candidata instalada; si no hay, el hueco no aparece), ventanas de Hyprland, enfocar o lanzar. `services/Power.qml`: bloquear/salir/reiniciar/apagar (ignoradas en vista previa).
- Responsive: wide = dock lateral con etiquetas; medium = solo iconos; compact = sin dock lateral y Energía en el dock inferior. Barra, dock y dock lateral reservan espacio (exclusiveZone) y solo su parte visible recibe clics (mask).
- Iconos de apps: tema Papirus-Dark. Lanzador provisional: wofi (hasta la etapa 5). `SUSEJ_DEMO=power` para capturas.
- Capturas: `docs/capturas/etapa2-*.png`.

## 2026-12-01 — susej-shell etapa 3: System Monitor
- `modules/sysmon/`: SysMonPanel (CPU, RAM, GPU con anillo + gráfica; temperatura; disco con barra y espacio libre; red ↓/↑ con historial; top 5 procesos), MetricRow, InfoRow. Widgets nuevos: Ring (Shapes), Sparkline (Canvas), BarGraph.
- Datos reales: /proc/stat, /proc/meminfo, cpufreq, hwmon/thermal, df, /proc/net/dev, ps, sysfs DRM (AMD uso+MHz; Intel MHz; otros → «No disponible»). GPU/procesos solo se consultan con el panel visible.
- Responsive: medium/wide = panel fijo a la derecha (el reloj se recoloca en el hueco libre); compact = desplegable desde el botón de sistema de la barra, con scroll y cerrar.
- Rendimiento: paneles ocultos no se instancian (Loader/LazyLoader); reloj grande actualiza por minuto; `SUSEJ_VM=1` desactiva animaciones periódicas. CPU en reposo de la vista previa: 10–15 % → 0,9–2,8 %.
- ISO: + thunar, gvfs, tumbler, firefox, mpv (no reconstruida).
- Capturas: `docs/capturas/etapa3-*.png`.

## 2026-12-01 — ISO con susej-shell
- Red: NetworkManager activado (servicio, dispatcher, wait-online); systemd-networkd e iwd desactivados (enlaces quitados; paquete iwd se conserva). linux-firmware y wireless-regdb ya incluidos. systemd-resolved sigue activo.
- Paquetes: + networkmanager, quickshell, upower, hyprlock, wofi.
- `hyprland.lua` (ISO): arranca susej-shell; atajos Super+D wofi, Super+E Thunar, Super+B Firefox, Super+L bloquear, Super+Shift+R recargar shell. VM (SUSEJ_VM vía systemd-detect-virt): cursor por software, sin blur/sombras/animaciones; PC real: encendidos + blur detrás de las capas susej-*.
- `scripts/build.sh`: copia configs/quickshell/susej al perfil (no versionado) y ejecuta mkarchiso.
- ISO: `out/susej-2026.12.01-shell-x86_64.iso`. **Pendiente: prueba en VM.**

## 2026-12-01 — Ajustes tras la prueba en VM
- Logo de la barra: «S» geométrica de SUSEJ (sustituye la cumbre que parecía la A de Arch).
- Compacto (VM, 800×600, 1024×768): barra 34→26–31 px, iconos del dock 34→24–28 px, textos e iconos de la barra más pequeños (`Metrics.uc`, `barFs`, `barIcon`). El monitor del sistema no cambia.
- Paneles flotantes exclusivos (`ShellState.panel`): abrir energía cierra el monitor y viceversa; ya no se superponen. Clic izquierdo en el escritorio cierra el panel abierto.
- Dock: clic derecho en una app → «Nueva ventana» / «Cerrar» (cierra todas sus ventanas: enfocar + `hl.dsp.window.close()`). Las apps abiertas sin .desktop también se enfocan/cierran.
- Selector de fondos (adelantado): botón en la barra y clic derecho en el escritorio; se guarda en `~/.config/susej/wallpaper`. Fondos nuevos CC0 generados por `assets/wallpapers/generar-abstractos.py` (aurora, cumbre, medianoche); `susej-noche.png` movido a `assets/wallpapers/`.
- Capturas: `docs/capturas/ajustes-{800x600,1024x768}*.png`. Probado en vista previa; **cerrar ventanas solo se puede probar en Hyprland real (VM)**.
- ISO: `out/susej-2026.12.01-shell2-x86_64.iso` (2,0 GB), copiada a Windows, sha256 966d8aa3…0301 verificado. **Pendiente: prueba en VM.**

## 2026-12-01 — Tamaños por breakpoint, ventanas en VM y Etapa 4 (notificaciones)
- **Tamaños** (`theme/Metrics.qml`): barra, dock y dock lateral con tamaños base propios para compact/medium/wide (`c()`, `cu`), no un escalado fijo. Barra 52→38 px (mediano) y 44 px (grande); dock 44–52→38/46; botones de escritorio y logo proporcionales a la barra. Dock lateral oculto en compacto y en medianas bajas (alto < 800, p. ej. 1366×768); solo iconos en mediano. Monitor del sistema sin cambios.
- **Ventanas en VM** (`archiso/.../hypr/hyprland.lua`): causa probable: `scale = "auto"` con el EDID falso de VirtualBox → escala fraccionaria y tamaños iniciales mayores que el área visible; y ventanas flotantes sin límite. Cambios: escala 1 en VM, `MOZ_ENABLE_WAYLAND=1`, `GDK_BACKEND=wayland,x11`, `misc.size_limits_tiled = false`, `xwayland.force_zero_scaling = true`, regla `susej-flotantes` (máx. 90 %×80 % del monitor, centradas). Validado con `Hyprland --verify-config` (PC y SUSEJ_VM=1). **Sin probar aún en la VM.**
- **Etapa 4 — notificaciones**: servidor integrado de Quickshell (no Mako: un solo dueño del nombre D-Bus y estado compartido con la campana). `services/Notifs.qml`, `modules/notif/` (NotifCard, NotifPopups, NotifCenter). Avisos emergentes (máx. 3, 6 s, críticos fijos, acciones), campana con contador de no leídas e icono de «No molestar», centro con historial, limpiar todo y «No molestar» persistente. Probado con `notify-send` real en un bus D-Bus privado (`dbus-run-session`, sin tocar KDE): normal, crítico, acciones, ocultado automático y «No molestar».
- ISO: + `libnotify` (notify-send). `out/susej-2026.12.01-shell3-x86_64.iso` (2,0 GB), copiada a Windows (con `dd`: `cp` falla en vboxsf con «enlace cruzado»), sha256 4b80dfea…690e verificado. **Pendiente: prueba en VM.**
- Capturas: `docs/capturas/r2-*.png` (800×600, 1024×600, 1280×800, 1366×768, 1920×1080) y `etapa4-*.png`.
- Pendientes: campana/paneles se abren en todas las pantallas a la vez (multi-monitor); lanzador sigue siendo wofi (etapa 5).

## 2026-12-01 — susej-shell etapa 5: lanzador de apps propio (sustituye a wofi)
- `services/Launcher.qml`: apps de las entradas .desktop (sin NoDisplay, sin duplicados), búsqueda por puntuación (nombre > palabra > contiene > nombre genérico/palabras clave/id/descripción, sin acentos), más usadas primero (`~/.config/susej/launcher.json`), IPC `launcher` (toggle/open/close).
- `modules/launcher/LauncherOverlay.qml`: capa a pantalla completa con fondo oscurecido (clic fuera = cerrar), panel centrado bajo la barra, buscador, cuadrícula con desplazamiento (hasta 4 filas visibles), «Sin resultados», ayuda de teclado. Responsive: compacto celdas fijas (104 px), mediano/grande con `Metrics.c()`.
- Teclado: escribir = buscar; flechas/Tab/Mayús+Tab/RePág/AvPág; Enter abre; Esc cierra. En Hyprland, teclado exclusivo y solo en la pantalla con el foco.
- Abre desde el botón de apps del dock y con **Super+D** (`hyprland.lua` de la ISO y `configs/hypr/dev-tty.lua`), un solo panel a la vez (`ShellState.panel = "launcher"`).
- Arreglo: el dock se quedaba sin apps si las entradas .desktop cargaban después (antes lo ocultaba la comprobación de wofi); ahora `Apps.resolve` depende de `DesktopEntries`.
- **wofi quitado de `archiso/packages.x86_64`** (el lanzador propio funciona en la vista previa: búsqueda, teclado, IPC). Ya no se usa en ninguna config.
- Pruebas (vista previa, sin ISO): 800×600, 1024×600, 1366×768, 1920×1080; búsqueda; sin resultados; IPC real (`qs ipc … call launcher toggle`); secuencia de teclas simulada con `SUSEJ_DEMO_KEYS`. Capturas `docs/capturas/etapa5-*.png`.
- Pendiente: probar en Hyprland real (Super+D, foco de teclado exclusivo, clic fuera encima de una ventana).

## 2026-12-01 — THIRD-PARTY.md actualizado
- Ruta corregida del fondo: `assets/wallpapers/susej-noche.png`. Añadidos `susej-aurora`, `susej-cumbre` y `susej-medianoche` (CC0, `assets/wallpapers/generar-abstractos.py`).
- Licencias comprobadas en GitHub: MC-shell MIT (© 2026 MC-shell contributors) — se añade a la copia del texto la nota de su LICENSE sobre quickshell-niri y anomshell (MIT); MacShell MIT (© 2026 Rickky), solo referencia, sin código copiado.

## 2026-12-01 — susej-shell etapa 6: controles rápidos
- `services/Quick.qml`: un solo proceso lee volumen (`wpctl get-volume`), brillo (`brightnessctl -m -c backlight`), Wi-Fi (`nmcli`: adaptador, radio, redes con SSID escapado, sin ocultas ni duplicadas) y Bluetooth (`bluetoothctl show`), solo con el panel abierto (cada 3 s y tras cada acción). Acciones: `wpctl set-volume -l 1.0` / `set-mute toggle`, `brightnessctl set N%` (mín. 1 %), `nmcli radio wifi on|off`, `device wifi rescan|connect [password]`, `connection down id`, `rfkill unblock bluetooth` + `bluetoothctl power on|off`. Errores reales de nmcli/bluetoothctl se muestran en el panel.
- `modules/quick/QuickPanel.qml` + `QuickSection.qml`: tarjetas de volumen (deslizador + silenciar), brillo, Wi-Fi (interruptor, buscar, lista de 8 redes con señal/candado, contraseña), Bluetooth (interruptor) y batería (UPower: %, estado, tiempo restante). Sin fuente real → «No disponible» + motivo. Scroll, responsive (compacto ≤ 330 px), un solo panel a la vez (`ShellState.panel = "quick"`), solo en la pantalla con el foco.
- Barra: red y batería agrupadas con un icono de ajustes en un botón que abre el panel. Widgets nuevos `Slider.qml` y `Toggle.qml`.
- Vista previa: lee datos reales; las acciones solo se registran (no toca el audio/red de KDE). `SUSEJ_QS_ACTIONS=1` las ejecuta.
- ISO: + `brightnessctl`, `bluez`, `bluez-utils`; `bluetooth.service` activado (enlaces en `airootfs/etc/systemd/system`). Capa `susej-quick` con blur en PC real.
- Pruebas: datos reales del PC de desarrollo (VM: volumen 0 % silenciado, batería VirtualBox 85 %, brillo/Wi-Fi/Bluetooth «No disponible»); interfaz con herramientas simuladas en un PATH temporal (`etapa6-*-simulado.png`, datos de prueba); comandos de cada acción verificados con las simuladas; 11 acciones ignoradas en vista previa. Capturas `docs/capturas/etapa6-*.png`.
- Pendiente: probar con hardware real (Wi-Fi, Bluetooth, brillo) y en la VM.

## 2026-12-01 — ISO de prueba -shell4 (etapas 5 y 6)
- Versión `-shell4` en `archiso/profiledef.sh`. `scripts/build.sh` renovó la copia de la shell en el perfil: `diff -r` con `configs/quickshell/susej` → idéntica (incluye `modules/launcher` y `modules/quick`). `hyprland.lua` validado (PC y VM).
- Incluye todo lo hecho: tamaños por breakpoint, arreglo de ventanas en VM, notificaciones, lanzador propio (Super+D por IPC; **sin wofi**), controles rápidos (+ `brightnessctl`, `bluez`, `bluez-utils`, `bluetooth.service` activado).
- `out/susej-2026.12.01-shell4-x86_64.iso` (2 056 683 520 bytes). Copiada a la carpeta compartida `susej_compartido` con `dd` (sin sobrescribir: se comprobó antes que no existía); sha256 `b19b4a85e48cb89aa4c7cd6d28b4cfe2e21ea8d4f6281792efa0d00e782f4f32` igual en origen y copia. ISOs anteriores intactas. **Pendiente: prueba en VM.**

## 2026-12-01 — Perfil de la ISO: español, La Paz, herramientas, atajos y fondos propios (sin ISO nueva)
- **Idioma**: `LANG=es_ES.UTF-8` (`/etc/locale.conf`); `/etc/locale.gen` con `es_ES.UTF-8` y `en_US.UTF-8`; `susej-locale.service` (oneshot antes de tty1, activado en multi-user) ejecuta `locale-gen` si faltan (`systemd-analyze verify` sin errores). Firefox en español: `firefox-i18n-es-es` + `/etc/firefox/policies/policies.json` (`RequestedLocales`). Firefox se mantiene.
- **Teclado** sin cambios: «us» (`input.kb_layout` en `hyprland.lua`; consola sin `vconsole.conf` = «us»).
- **Zona horaria**: `/etc/localtime` → `America/La_Paz`. Reloj de la shell verificado con otra `TZ` (sigue la hora local del sistema).
- **Paquetes añadidos** (verificados en repos): `firefox-i18n-es-es`, `git`, `neovim`, `btop`, `fastfetch`, `curl`, `wget`, `unzip`, `7zip` (en lugar de `p7zip`, que ya no existe en Arch; `7zip` provee `p7zip`), `tree`, `fzf`, `ripgrep`, `bat`. Ya estaban: `nano`, `tmux`. Total 172.
- **Atajos añadidos** (`hyprland.lua`, ninguno existente cambiado; validado con `--verify-config` en PC y VM): Impr y Super+Shift+S (grim/slurp → `~/Pictures/Capturas`, portapapeles y notificación), teclas de volumen/micrófono (wpctl) y brillo (brightnessctl). Super+1…4, Super+Shift+1…4 y Super+L ya existían. Comandos de captura probados con herramientas simuladas.
- **Fondos propios**: el selector ya leía `~/Pictures/Wallpapers` (png/jpg/jpeg/webp, sin distinguir mayúsculas); probado con un HOME temporal (5 imágenes de prueba en 4 formatos + un .txt ignorado), carpeta vacía y sin carpeta (sin errores); temporales borrados. Texto del pie actualizado. Captura `docs/capturas/fondos-propios-1366x768.png`.

## 2026-12-01 — ISO de prueba -shell5 (español, La Paz, herramientas, atajos, fondos propios)
- Confirmado antes de construir (código + captura 800×600): logo «S», barra/dock pequeños en compacto, energía cierra el monitor (un panel a la vez), «Cerrar» con clic derecho en el dock.
- Versión `-shell5`. Copia de la shell en el perfil idéntica a `configs/` (`diff -r`). Paquetes nuevos instalados (firefox-i18n-es-es, git, neovim, btop, fastfetch, wget, unzip, 7zip, tree, fzf, ripgrep, bat). En el sistema construido: `localtime` → America/La_Paz, `LANG=es_ES.UTF-8`, `locale.gen` propio (el de glibc como .pacnew), política de Firefox y `susej-locale.service` activado.
- `out/susej-2026.12.01-shell5-x86_64.iso` (2 099 118 080 bytes), copiada a `susej_compartido` con `dd` sin sobrescribir; sha256 `b626eb35e58afc8a4c1a53fd1ea212fcaad3bc665aaba9cb65c5943c4cb12957` igual en origen y copia. **Pendiente: prueba en VM.**

## 2026-12-01 — Paquete zip (sin ISO nueva)
- Pedidos: openssh, rsync, zip, man-db, man-pages. Ya estaban en `packages.x86_64` (lista base de releng) e instalados en `-shell5`: `openssh`, `rsync`, `man-db`, `man-pages`.
- **Añadido: `zip`** (extra, 3.0-14; depende de `bzip2`, ya incluido). Tamaño instalado 567 KiB (descarga 174 KiB): la ISO crece ≈ 0,2 MB (squashfs zstd-3). Total 173 paquetes.

## 2026-12-01 — ISO de prueba -shell6 (-shell5 + zip)
- Versión `-shell6`. Copia de la shell en el perfil idéntica a `configs/`; `zip` instalado (`/usr/bin/zip`); `localtime` → America/La_Paz.
- `out/susej-2026.12.01-shell6-x86_64.iso` (2 099 118 080 bytes; mismo tamaño que `-shell5` por el redondeo de bloques). Copiada a `susej_compartido` con `dd` sin sobrescribir; sha256 `06e8d02329e42aeda8eb973f174b38e321f9e6f1d1dd99de5249b66b7559f691` igual en origen y copia. **Pendiente: prueba en VM.**

## 2026-12-01 — fastfetch con logo de SUSEJ (sin ISO nueva)
- `airootfs/root/.config/fastfetch/susej.txt`: logo ASCII original (CC0) con «SUSEJ» en bloques, azul eléctrico `#2f7bff`, acento rojo `#ff2d55` en la J y línea roja, lema «Your desktop, your style» en pequeño y texto tenue. 30 columnas × 6 líneas (cabe en una terminal pequeña de VM).
- `airootfs/root/.config/fastfetch/config.jsonc`: logo `type: file` con colores ANSI truecolor, claves en español (Sistema, Kernel, Encendido, Paquetes, Shell, Escritorio, Terminal, CPU, GPU, Memoria, Disco, IP local, Batería, Idioma) y paleta de colores. JSON validado.
- `airootfs/root/.zshrc`: ejecuta fastfetch al abrir kitty (solo si `KITTY_WINDOW_ID`; no en la TTY ni en shells anidadas).
- Vista previa renderizada con los colores exactos: `docs/capturas/fastfetch-logo-vista-previa.png`. **No probado con fastfetch real** (no está instalado en el PC de desarrollo y no se descargó para ejecutarlo fuera de pacman): pendiente de comprobar en la VM.

## 2026-12-01 — ISO de prueba -shell7 (-shell6 + logo SUSEJ en fastfetch)
- Versión `-shell7`. Shell idéntica a `configs/`; `susej.txt`, `config.jsonc` y `.zshrc` de fastfetch verificados dentro del sistema construido (`cmp`).
- `out/susej-2026.12.01-shell7-x86_64.iso` (2 099 118 080 bytes). Copiada a `susej_compartido` con `dd` sin sobrescribir; sha256 `4db51c2d87d28adae67d9094510a10cb84e613bb40c02c6a96cd87c239d719bc` igual en origen y copia. **Pendiente: prueba en VM** (incluido fastfetch real).

## 2026-12-01 — Limpieza de ISOs (autorizada por el usuario)
- Se conservan solo `susej-2026.12.01-shell6-x86_64.iso` y `susej-2026.12.01-shell7-x86_64.iso` (en `out/` y en `susej_compartido`).
- Borradas en `out/`: archlinux-2026.12.01 (base), -hyprland, -shell, -shell2, -shell3, -shell4, -shell5 (≈ 14,5 GB).
- Borradas en `susej_compartido`: susej-20261130 (normal, completa, vm), susej-base-20261201, -hyprland, -shell, -shell2…-shell5 (≈ 21,4 GB).
- Borrado `work/` (temporales de mkarchiso, 6,7 GB; se regenera al construir).
- Conservados en Windows: crear-vm-wayland.cmd, FIX-HYPRLAND.txt, susej.bundle, susej-diag.txt, ui-patch/.

## 2026-12-01 — Colores dinámicos (Matugen), calendario, ajustes del reloj y carrusel de fondos (sin ISO nueva)
- **Matugen no estaba implementado** (solo instalado en el PC). Ahora: `theme/Matugen.qml` ejecuta `matugen image <fondo> -m dark --json hex --dry-run --quiet --prefer saturation` **solo al cambiar de fondo** (o al activar el ajuste), guarda la paleta en `~/.cache/susej/palette.json` y la reutiliza si el fondo es el mismo (probado con un envoltorio que cuenta llamadas: 1 sin caché, 0 con caché, 1 al cambiar). `theme/Theme.qml`: colores tomados de las paletas tonales (acento tono 50 —o 40 si el blanco encima no llega a 3:1—, cristal 10, hover 25, borde 70, texto 95 con comprobación de contraste ≥ 7:1, secundario ≥ 4,5:1) con transición de 700 ms; sin paleta o con el ajuste apagado → tema fijo SUSEJ (azul eléctrico y rojo). El rojo de avisos es fijo. Colores fijos repartidos por 14 módulos sustituidos por los del tema. Funciona con los fondos de `~/Pictures/Wallpapers`.
- **Ajustes** (`theme/Settings.qml`, `~/.config/susej/settings.json`): colores dinámicos sí/no, idioma del reloj (es por defecto, en, ja, zh) y estilo («Fino», «Negrita»). Interfaz: controles rápidos › **Apariencia** (interruptor + botones `widgets/Chip.qml`).
- **Calendario** (`modules/calendar/CalendarPanel.qml`): clic en el reloj grande o en la hora de la barra; mes en el idioma del reloj, lunes primero, hoy resaltado, días de otros meses atenuados, ‹ ›, rueda y ←/→, «Hoy». Panel exclusivo (`ShellState "calendar"`), cabe completo en 800×600.
- **Reloj**: estilos «Fino» (dígitos finos) y «Negrita» (horas gruesas, minutos en color de acento); día y fecha en el idioma elegido (ja/zh con formato `2026年12月1日`).
- **Carrusel de fondos** (`modules/desktop/WallpaperPicker.qml`, PathView): seleccionado grande en el centro, vecinos pequeños y atenuados; arrastrar, rueda, ←/→, flechas o clic en un vecino; clic en el central o Enter aplica; empieza en el fondo actual; la lista se actualiza cada 4 s con el selector abierto (probado: una imagen nueva aparece sola). `Wallpaper.qml`: fundido entre fondos (sin pantallazo vacío).
- Vista previa: no escribe estado en `$HOME` salvo `SUSEJ_PREVIEW_WRITE=1` (pruebas con HOME temporal, borrado al terminar).
- ISO: + `matugen` (extra 4.2.0, 11,4 MiB instalado). **Fuentes CJK no añadidas** (pendiente de decisión): `noto-fonts-cjk` 298,8 MiB instalado / 188,7 MiB descarga; alternativa `wqy-zenhei` 16,0 MiB / 7,5 MiB. Sin ellas, japonés y chino se ven como cuadrados (comprobado en la vista previa).
- Capturas: `color-verde-1366x768`, `color-naranja-calendario-800x600`, `color-noche-ajustes-1920x1080`, `reloj-negrita-ingles-1366x768`, `tema-fijo-800x600`, `carrusel-{800x600,1366x768,1920x1080}`, `calendario-1920x1080` (fondos de colores de prueba generados en un HOME temporal, no incluidos).
- Fuente CJK elegida por el usuario: **`wqy-zenhei`** añadida a `packages.x86_64` (16 MiB instalado, ≈ +8 MB de ISO) para japonés y chino. Total 175 paquetes.

## 2026-12-01 — ISO de prueba -shell8 (Matugen, calendario, reloj, carrusel, wqy-zenhei)
- Versión `-shell8`. Shell idéntica a `configs/`; `matugen` (`/usr/bin/matugen`) y `wqy-zenhei` instalados.
- `out/susej-2026.12.01-shell8-x86_64.iso` (2 113 830 912 bytes, +14,7 MB respecto a -shell7). Copiada a `susej_compartido` con `dd` sin sobrescribir; sha256 `173040ce001d8662e26b6e9cf3a4b6741bbfb40fcc9294a768f8f79a30c90b05` igual en origen y copia. **Pendiente: prueba en VM.**

## 2026-12-01 — Audio en la VM: diagnóstico y arreglo en el perfil (sin ISO nueva)
- Comprobado en el sistema construido (`work/` de -shell8): instalados `alsa-utils`, `alsa-ucm-conf`, `pipewire`, `pipewire-pulse`, `pipewire-alsa`, `pipewire-audio`, `wireplumber`, `sof-firmware`; `pipewire.socket`, `pipewire-pulse.socket` y `wireplumber` activados globalmente (`/etc/systemd/user`); módulo `snd-hda-intel.ko.zst` presente (kernel 7.3.6); el autologin de root pasa por `pam_systemd` (debería crear `/run/user/0` y `systemd --user`).
- Puntos débiles encontrados: (1) nada fuerza la carga de `snd_hda_intel` (depende de udev); (2) el `.zprofile` crea `/run/user/0` a mano si falta y no comprueba si hay `systemd --user`: sin gestor de usuario PipeWire/WirePlumber nunca arrancan y `wpctl` no ve salidas; (3) el «unmute» de releng (`livecd-alsa-unmuter`) solo corre con `accessibility=on`.
- Arreglos: `/etc/modules-load.d/susej-audio.conf` (`snd_hda_intel`); `susej-alsa-unmute.service` (activado en `sound.target`, `livecd-sound -u` en cada arranque); `.zprofile` arranca explícitamente `pipewire`, `wireplumber` y `pipewire-pulse` con `systemctl --user` (exporta `DBUS_SESSION_BUS_ADDRESS`) o, si no hay gestor de usuario, a mano; registro en `/tmp/susej-audio.log`; `susej-audio-diag` (solo lectura) en `/usr/local/bin` (permisos en `profiledef.sh`).
- Dato: la VM de desarrollo usa controlador **AC'97** (`snd_intel8x0`), no Intel HDA; ahí el audio funciona. **Causa exacta en la VM de pruebas sin confirmar**: pendiente de probar la próxima ISO o de la salida de `susej-audio-diag`.

## 2026-12-01 — ISO de prueba -shell9 (-shell8 + arreglo de audio)
- Versión `-shell9`. Shell idéntica a `configs/`; dentro del sistema construido: `modules-load.d/susej-audio.conf`, `susej-alsa-unmute.service` activado, `susej-audio-diag` (755) y `.zprofile` con el arranque de PipeWire/WirePlumber (`cmp`).
- `out/susej-2026.12.01-shell9-x86_64.iso` (2 113 830 912 bytes). Copiada a `susej_compartido` con `dd` sin sobrescribir; sha256 `e9eda6c6e9af17b308905bb994be5169563aca153191e6fa0d601b75b58b56e0` igual en origen y copia. **Pendiente: prueba de audio en VM.**

## 2026-12-02 — Audio: servicios de usuario explícitos y motivo claro en controles rápidos (sin ISO nueva)
- Paquetes: `pipewire`, `pipewire-pulse`, `wireplumber` (y `pipewire-alsa`, `alsa-utils`) ya estaban en `packages.x86_64`; no faltaba ninguno.
- Enlaces: hasta ahora no estaban en el perfil; los creaba al construir el hook de presets de systemd (`90-systemd.preset`), y solo como sockets. Ahora están explícitos en `airootfs/etc/systemd/user/`: `sockets.target.wants/{pipewire,pipewire-pulse}.socket`, `pipewire.service.wants/wireplumber.service`, `pipewire-session-manager.service` → wireplumber, y `default.target.wants/{pipewire,pipewire-pulse,wireplumber}.service` para que arranquen al iniciar la sesión live (no solo al primer uso).
- Controles rápidos › Volumen: el motivo de «No disponible» distingue PipeWire parado, WirePlumber parado o «PipeWire funciona pero no hay ninguna salida de audio» (cuenta las salidas con `wpctl status`); probado con un `wpctl` simulado sin salidas.

## 2026-12-02 — Tipografía de susej-shell (sin ISO nueva)
- Candidatas en repos oficiales: **Inter** (`inter-font`, ya incluida, 14 MiB), IBM Plex Sans (`ttf-ibm-plex`, 99 MiB), Roboto (`ttf-roboto`, 9 MiB). **Elegida: Inter** — pensada para pantalla y legible en tamaños pequeños, con pesos Medium/SemiBold y cifras tabulares (`tnum`, comprobado en su tabla GSUB); no añade paquetes.
- `widgets/Txt.qml`: peso **Medium (500)** por defecto y `font.features: { tnum: 1 }` (cifras de ancho fijo: hora y porcentajes no se mueven); también en el reloj grande. SemiBold en títulos y números importantes (valores de CPU/RAM/temperatura de la barra, «Monitor del sistema», «No molestar»; los que ya eran DemiBold se mantienen); escritorio actual en Bold; textos que eran Normal → Medium (escritorios, calendario, botones, redes Wi-Fi).
- `theme/Metrics.qml`, +1…2 px por breakpoint: `barFs` c(12,12.5,13)→c(13.5,14,14.5) (mín. 11), `barFsSm` 11→12 (mín. 10), `barFsLg` c(12,13.5,15)→c(13.5,15,16), `barIcon` +1, `fs` 13→14, `fsSm` 11→12, `fsLg` 16→17. Ejemplos: barra a 800×600 10→11 px, a 1366×768 11→12 px, a 1920×1080 13→15 px.
- Capturas `docs/capturas/tipografia-{800x600,1024x600,1366x768,1920x1080}{,-quick,-notifcenter}.png`: sin textos cortados ni superpuestos (a 800×600 «Sin reproducción» se abrevia, como antes).

## 2026-12-02 — ISO de prueba -shell10 (audio en la sesión live + tipografía)
- Versión `-shell10`. Shell idéntica a `configs/` (con la tipografía nueva: `tnum` en `Txt.qml`); `default.target.wants` de usuario con `pipewire`, `pipewire-pulse` y `wireplumber` dentro del sistema construido.
- `out/susej-2026.12.02-shell10-x86_64.iso` (2 113 830 912 bytes). Copiada a `susej_compartido` con `dd` sin sobrescribir; sha256 `f02e7108a0a1ce6467e9eea525fc24013b6e9d495def535de4d70941db97f98c` igual en origen y copia. **Pendiente: prueba en VM.**

## 2026-12-02 — Audio: causa real encontrada (sin ISO nueva)
- **Causa**: `pipewire.service/.socket` y `pipewire-pulse.service/.socket` de Arch llevan `ConditionUser=!root` (comprobado en el sistema construido de `-shell10`) y la sesión live es de root: systemd las salta siempre. Los paquetes están todos. **Los arreglos de `-shell9` y `-shell10` no podían funcionar**: `systemctl --user start` devuelve éxito aunque la condición salte la unidad, y el arranque a mano solo se usaba sin `systemd --user`.
- Arreglo: `airootfs/etc/systemd/user/<unidad>.d/susej-root.conf` (`ConditionUser=` vacío anula la condición) y `/usr/local/bin/susej-audio-start`, lanzado desde `.zprofile`: arranca los servicios, comprueba que los procesos existan y, si no, los lanza a mano. Registro en `/tmp/susej-audio.log`. `susej-audio-diag` muestra además `ConditionResult` y `pactl info`.
- Probado con herramientas simuladas (unidades saltadas, arranque normal, sin `systemd --user`). **Pendiente: prueba en la VM**, incluidas las teclas de volumen y el deslizador.

## 2026-12-02 — Carrusel de fondos a pantalla completa
- `modules/desktop/WallpaperPicker.qml` reescrito (código propio, hecho a partir de la descripción del usuario, sin la imagen de referencia): escritorio oscurecido y franja centrada de 5/7/9 paralelogramos (compacto/mediano/grande) inclinados 13°, separados 5 px y con los extremos cortados por el borde; el central es más grande, elevado y con borde claro. Franja circular con deslizamiento de 240 ms.
- Rueda o ←/→, clic para centrar, Enter o clic en el central aplica y cierra, Esc o clic fuera cierra. Filtro por color dominante (`services/WallColors.qml`, `ColorQuantizer` de Quickshell a 64 px, de una en una y solo con el carrusel abierto).
- Rendimiento: solo existen los huecos visibles + 2, con `sourceSize` y carga asíncrona.
- Bases comunes: `modules/shell/Overlays.qml` y `Modal.qml`, widgets `Btn`, `IconButton`, `Empty`; IPC `panel toggle <nombre>`; `SUSEJ_DEMO_STEPS` para probar paneles en la vista previa.
- Probado: navegación, filtro (9 fondos), filtro vacío y aplicar. Capturas `carrusel2-*`.

## 2026-12-02 — Selector de temas
- `theme/Themes.qml`: SUSEJ, Aurora, Cumbre y Brasa (colores + fondo propio CC0). `modules/tools/ThemesPanel.qml`; elegir uno apaga los colores dinámicos, y el interruptor de Matugen los recupera. Guardado en `settings.json` (`theme`). Transición de colores existente.
- Controles rápidos › rejilla de herramientas (`modules/quick/ToolsGrid.qml`). Capturas `temas-*`.

## 2026-12-02 — Panel multimedia
- `modules/tools/MediaPanel.qml`: carátula, título, artista, progreso con salto, anterior/pausa/siguiente (MPRIS) y espectro de 32 barras (`services/Cava.qml`, `assets/cava.conf`). Se abre desde el mini reproductor de la barra o Herramientas. `cava` solo vive con música sonando y el panel abierto (comprobado: 0 procesos al cerrar). Paquete añadido: `cava`.
- Probado con un reproductor MPRIS de prueba en un bus D-Bus privado. Capturas `multimedia-*`.

## 2026-12-02 — Captura y grabación de pantalla
- `scripts/susej-capture` (grim, slurp, wf-recorder), `services/Capture.qml` y `modules/tools/CapturePanel.qml`: región o pantalla, imagen o vídeo, con aviso. Imágenes ahora en `~/Pictures/Screenshots` (antes `~/Pictures/Capturas`) y vídeos en `~/Videos`, con sonido del sistema si hay salida. Indicador con tiempo en la barra (clic = detener). Atajos: Impr, Super+Shift+S y nuevo Super+Shift+G (grabar/detener).
- Paquete añadido: `wf-recorder`. `profiledef.sh`: permisos de `scripts/`. Probado con herramientas simuladas; la captura real solo puede probarse en Hyprland. Capturas `captura-*`, `grabando-800x600`.

## 2026-12-02 — Historial del portapapeles (Super+V)
- `services/Clip.qml` + `modules/tools/ClipboardPanel.qml` (cliphist): búsqueda sin acentos, ↑ ↓ y Enter, miniaturas de imágenes, borrar uno o todo (con confirmación), 50 entradas. Para guardar lo copiado hacen falta dos vigilantes `wl-paste --watch` (en `hyprland.lua`): son lo único que queda en segundo plano y duermen hasta que se copia algo.
- Paquete añadido: `cliphist`. Widget `SearchField`. Probado con cliphist simulado. Capturas `portapapeles*`.

## 2026-12-02 — Vista general de ventanas (Super+Tab)
- `modules/tools/WindowsPanel.qml`: cuadrícula con miniatura (`ScreencopyView`; en VM una imagen fija), icono y título; Super+Tab/Tab/flechas, Enter, Supr o ✕. Si no hay miniatura se ve el icono. Solo captura con el panel abierto. En la vista previa se prueba con ventanas de muestra (`SUSEJ_DEMO_WINDOWS=n`); **las miniaturas reales solo pueden probarse en Hyprland**. Capturas `ventanas*`.

## 2026-12-02 — Modo noche
- `services/Night.qml` (hyprsunset) y sección en controles rápidos: interruptor y deslizador de 6000 a 2500 K. El proceso solo existe con el modo encendido. Paquete añadido: `hyprsunset`. Probado con herramientas simuladas; en VirtualBox la pantalla puede no admitir el cambio de color (el panel lo diría si hyprsunset se cierra). Capturas `noche-*`.

## 2026-12-02 — Clima (Open-Meteo)
- `services/Weather.qml`, `modules/tools/WeatherPanel.qml` e indicador bajo el reloj grande: Cochabamba por defecto, cambio de ciudad con buscador (guardado en `settings.json`), tiempo actual y 4 días. Consulta al arrancar, cada 30 minutos, al volver la red o al pulsar actualizar. «Sin conexión» si falla la red; mensaje distinto si el servicio contesta con error.
- Atribución en el panel y en `THIRD-PARTY.md` (Open-Meteo y GeoNames, CC BY 4.0). La API rechazaba (403) la combinación `forecast_days`+`timezone=auto`: se pide sin `forecast_days`.
- Probado con la API real, cambiando a La Paz y sin conexión. Capturas `clima*`.

## 2026-12-02 — App de bienvenida (programas)
- `modules/tools/WelcomePanel.qml`, `services/Live.qml`, `scripts/susej-install-apps`: 24 programas de los repositorios oficiales (comprobados con `pacman -Si`), marca los ya instalados e instala con pacman en una terminal a la vista. Comprueba Internet. En la sesión live usa `-Sy` y avisa de que se pierde al apagar; en un sistema instalado, `-Syu`. Se abre sola la primera vez (en la sesión live, en cada arranque).
- `profiledef.sh`: `cow_spacesize=2G` (antes 256 MB) para que quepan programas en la sesión live.
- No se ha ejecutado ninguna instalación real. Capturas `bienvenida*`.

## 2026-12-02 — Acceso «Instalar SUSEJ»
- `modules/tools/InstallPanel.qml` y `scripts/susej-install-system`: solo en la sesión live; aviso de borrado de disco, casilla obligatoria y palabra INSTALAR en la terminal antes de abrir `archinstall`. **Instala Arch Linux: el escritorio SUSEJ todavía no se copia al disco** (dicho en pantalla). No se ha probado ninguna instalación. Capturas `instalar-*`.

## 2026-12-02 — Pantalla de bloqueo
- `assets/hyprlock.conf` y `scripts/susej-lock`: fondo actual difuminado, reloj, fecha en español, logo «S», campo de contraseña y colores del tema. Super+L, menú de energía y Herramientas. Bloqueo automático opcional (5/10/30 min) en controles rápidos, **desactivado por defecto** (`IdleMonitor` de Quickshell, sin hypridle).
- Sesión live: root no tiene contraseña; se desbloquea con **Enter** y el campo vacío (la pantalla lo dice). No se ha puesto una contraseña conocida porque la ISO lleva `sshd` con acceso de root por contraseña. Salida de emergencia: Ctrl+Alt+F2, entrar como `root` y `pkill -USR1 hyprlock`.
- Opciones contrastadas con el binario y el ejemplo oficial de hyprlock. **Sin probar en pantalla**: hyprlock necesita Hyprland (en KDE bloquearía la sesión del usuario).

## 2026-12-02 — ISO de prueba -shell11 (audio corregido, carrusel y herramientas)
- `out/susej-2026.12.02-shell11-x86_64.iso` (2 113 830 912 bytes), sha256 `3f32981b99c8788a6a65804c21dbc02f63462ddf7d80b845ceb48e6f510466f3`. Dentro del sistema construido: shell idéntica a `configs/`, paquetes nuevos, `ConditionUser=` anulado en las 4 unidades de PipeWire y `cow_spacesize=2G` en el arranque.
- **Pendiente: copiarla a `susej_compartido`** (polkit no autorizó la copia), comprobar los permisos de `/root` dentro del sistema construido y probarla en la VM.

## 2026-12-02 — Estilos de reloj «Cyber» y «Pincel» (sin ISO nueva)
- `modules/desktop/ClockCyber.qml`: Orbitron Black con cortes de plantilla, anillo HUD parcial, marcos de esquinas cortadas y rayas inclinadas. `modules/desktop/ClockPincel.qml`: Kaushan Script inclinada 3,5° con vetas de pincel seco, círculo ensō y trazos. Todo dibujado con QML propio (Shapes y Canvas), sin imágenes.
- Colores de `Theme.accent`/`accent2` (siguen a Matugen y a los temas). **`accent2` del tema SUSEJ pasa de violeta `#8a3dff` a rojo `#ff2d55`**: cambia también el anillo de RAM, el degradado del disco, el espectro y «No molestar» en ese tema.
- Fuentes OFL 1.1 incluidas sin modificar en `assets/fonts/` con su licencia (Google Fonts). Permanent Marker y Rock Salt descartadas: son Apache 2.0. Japonés y chino usan la fuente de respaldo `wqy-zenhei` de la ISO.
- Selector en Controles rápidos › Apariencia; cambio con fundido de 150+220 ms y elección guardada. Sin animaciones en reposo: en modo VM, CPU 0,8 % (Fino), 1,2 % (Cyber) y 1,4 % (Pincel) a 800×600.
- Capturas `reloj-cyber-*`, `reloj-pincel-*`, `reloj-japones-chino`, `reloj-ajustes-1920x1080`.

## 2026-12-02 — Reloj movible (sin ISO nueva)
- `BigClock.qml`: se arrastra con el ratón (con marco visible) y al soltarlo se ajusta para quedar completo en el área libre, sin tapar barra, docks ni monitor. Menos de 7 px de movimiento cuenta como clic y abre el calendario.
- Controles rápidos › Apariencia › «Posición del reloj»: 9 posiciones (`widgets/ClockPosPicker.qml`), nombre de la actual y «Restablecer posición». Por defecto, centro de la pantalla (antes, parte alta del hueco libre).
- Guardado en `settings.json` como fracción de la pantalla (`clockPos`), así que se adapta a otra resolución. Un valor no válido vuelve al centro.
- Con un panel abierto (controles, notificaciones, calendario, monitor desplegable o energía) el reloj se aparta y, si hace falta, se reduce; al cerrarlo vuelve a su sitio.
- Probado con los 4 estilos: 9 posiciones a 800×600, esquinas en las otras resoluciones, arrastre fuera de la pantalla, misma posición en 3 resoluciones, clic sin mover y paneles abiertos: siempre dentro del área libre. El arrastre se probó llamando a las mismas funciones que usa el ratón (`SUSEJ_DEMO_DRAG`). Capturas `reloj-centro-*`, `reloj-arrastrado-*`, `reloj-arrastrando-*`, `reloj-panel-abierto-*`, `reloj-selector-posicion`.

## 2026-12-02 — ISO de prueba -shell12 (relojes Cyber y Pincel, reloj movible)
- Todo lo de `-shell11` más los dos estilos de reloj y el reloj movible. Dentro del sistema construido: shell idéntica a `configs/`, fuentes OFL, scripts con permiso de ejecución, `.zprofile` y `hyprland.lua` al día. `airootfs.sfs` coincide con su sha512.
- `out/susej-2026.12.02-shell12-x86_64.iso` (2 113 830 912 bytes), en `susej_compartido` con el mismo sha256 `f2d6c18f7f033e42019a7639609c59e87662b26f01741fa11ed7d56131385ace`. **Pendiente: prueba en VM.**
- La copia con `dd` se cortó a los 63 MB por un fallo de `vboxsf` (aviso del kernel en `iov_iter_revert`). Se completó por trozos de 64 MB con `fsync` y reintentos (2). `-shell11` no se copió a Windows.

## 2026-12-02 — Limpieza de ISOs (autorizada por el usuario)
- Se conservan `-shell11` (solo en `out/`) y `-shell12` (en `out/` y en `susej_compartido`).
- Borradas `-shell6` a `-shell10` en los dos sitios (≈ 10,5 GB en cada uno) y `work/` (≈ 6,8 GB, se regenera al construir). Conservados los archivos pequeños de Windows.

## 2026-12-03 — Reloj «Geométrico» en lugar de «Cyber» y «Pincel» (sin ISO nueva)
- `modules/desktop/ClockGeometrico.qml`: un solo color; día grande, ancho y muy espaciado con cortes angulares de plantilla, debajo la fecha («02 DIC 2026») y la hora entre guiones. Color del texto por defecto o de acento (Controles rápidos › Apariencia › «Color del reloj», `clockAccent`), opacidad 0,88 y sombra suave. El lema no se muestra en este estilo y el icono del clima usa el mismo color.
- Fuente: **Michroma** (OFL 1.1, `assets/fonts/`), elegida en la comparación `reloj-geometrico-fuentes.png` frente a Zen Dots, Orbitron, Saira Stencil One y Big Shoulders Stencil (OFL) y Syncopate (descartada: Apache 2.0). Solo tiene un peso fino: las letras del día se dibujan como trazados con contorno proporcional (entre Medium y SemiBold) y los cortes son propios. Japonés y chino usan la fuente de respaldo.
- **Retirados** `ClockCyber.qml`, `ClockPincel.qml`, Orbitron y Kaushan Script (siguen en el historial, commit `8664e03`; sus capturas se conservan). Si estaban guardados, el reloj pasa a «Fino». El rojo de `accent2` en el tema SUSEJ se mantiene.
- Se conservan Fino, Negrita, la posición movible y el clic que abre el calendario. El reloj se coloca en píxeles enteros para que el texto salga nítido.
- Probado a 800×600, 1024×600, 1366×768 y 1920×1080, con los 7 días en español, WEDNESDAY en esquinas, arrastre, panel abierto y clic: siempre dentro del área libre. CPU en reposo en modo VM: 0,8 % (Fino: 0,9 %). `SUSEJ_DEMO_DATE` fija la fecha en la vista previa. Capturas `reloj-geometrico-*`.

## 2026-12-03 — ISO de prueba -shell0.1 (reloj Geométrico)
- Nombre elegido por el usuario; es **posterior** a `-shell12`. Igual que esa, con el reloj «Geométrico» en lugar de Cyber y Pincel.
- `out/susej-2026.12.03-shell0.1-x86_64.iso` (2 113 830 912 bytes), en `susej_compartido` con el mismo sha256 `44c592caef81d78fe8c0888e928295364f492ddb76363930f3b19faa708f9afb`. `airootfs.sfs` coincide con su sha512; shell idéntica a `configs/`. Copia por trozos de 64 MB sin reintentos. **Pendiente: prueba en VM.**

## 2026-12-03 — Botón de energía (sin ISO nueva)
- **Causa** (reproducida): el dock de cada pantalla recibía la señal y alternaba el menú; con dos pantallas se abría y se cerraba en el mismo clic. Ahora lo decide `Apps.powerRequested()` una sola vez.
- `scripts/susej-power`: apagar/reiniciar/suspender con `systemctl -i` y, si falla y es root, `systemctl --force` (sin logind ni polkit); cerrar sesión con `hyprctl dispatch 'hl.dsp.exit()'` (respaldo: `pkill -TERM Hyprland`); bloquear con `susej-lock`. Registra acción, comando y código en `/tmp/susej-power.log` y avisa si falla. Nueva acción «Suspender», oculta en VM.
- Probado con `systemctl`/`hyprctl` simulados. El apagado real está pendiente de la VM. Vista previa: `SUSEJ_DEMO_SCREENS=2`, `SUSEJ_DEMO_STATE=1`.

## 2026-12-03 — Escritorios: solo teclado y botones de la barra (sin ISO nueva)
- Revisado: no había `mouse_down`/`mouse_up`, rueda sobre los botones de escritorio ni reglas de bordes o esquinas. Lo único que cambiaba de escritorio sin teclado ni botones: el gesto de 3 dedos, el botón «Inicio» del dock lateral (iba a un escritorio vacío) y **cruzar a otra pantalla**.
- **Causa probable** del salto de 1 a 2 en el borde: `hl.monitor({ output = "" })` activaba todas las pantallas que ofreciera VirtualBox (hasta 8). El escritorio 2 vive en la segunda, que no se ve. Sin confirmar hasta ver `hyprctl monitors all` en la VM de pruebas.
- Modo VM: solo `Virtual-1` (las demás, desactivadas si `Virtual-1` está conectada), sin gestos y `mouse_move_focuses_monitor = false`. PC real: solo 3 dedos en horizontal. En ambos: `workspace_swipe_touch = false`. «Inicio» abre ahora la carpeta personal.
- Super+1…9 y Super+Shift+1…9, sin cambios. `--verify-config` correcto en PC y en VM.

## 2026-12-03 — Cursor en la VM (sin ISO nueva)
- `hyprland.lua`: `XCURSOR_THEME=Adwaita` explícito (está en la ISO, 63 cursores, y era ya el tema por defecto), `enable_hyprcursor = false` (no hay temas hyprcursor). En VM: `no_hardware_cursors = 1` (ya estaba), `no_warps` y `hide_on_touch = false` (por defecto oculta el puntero si VirtualBox simula una tableta multitáctil). Nunca se oculta por inactividad ni al escribir.
- `WLR_NO_HARDWARE_CURSORS` (en `.zprofile`) no tiene efecto: Hyprland 0.57 no la lee. Se deja como estaba.
- Capas de la shell: el lanzador y los paneles a pantalla completa toman todo el ratón y el teclado a propósito mientras están abiertos y desaparecen al cerrarse; con dos pantallas podían abrirse en la que no se ve. Ninguna capa oculta el cursor.

## 2026-12-03 — Atajos para los paneles (sin ISO nueva)
- Super+A controles rápidos, Super+W carrusel de fondos, Super+N notificaciones, Super+M monitor del sistema, Super+X menú de energía. Las cinco combinaciones estaban libres. El mismo atajo abre y cierra, Esc cierra y solo hay un panel abierto a la vez.
- `ShellState.qml`: un handler IPC por panel (`quick`, `wallpaper`, `notifs`, `sysmon`, `power`) con `toggle`, `open` y `close`.
- El monitor se abre flotante, sobre las ventanas, en todas las pantallas (antes solo en compacto). El menú de energía se maneja con ↑ ↓ y Enter; al abrirlo no hay nada elegido. Dock y dock lateral solo toman el teclado con el menú abierto.
- Probado en la vista previa: los 5 por IPC, también con dos pantallas simuladas, y el teclado del menú. Esc y los atajos en Hyprland real, pendientes de la VM. Capturas `monitor-flotante-*`.

## 2026-12-03 — Preparación para GitHub (sin subir nada)
- `README.md` en la raíz; ruta personal quitada de la documentación; etiqueta local `v0-anterior` en el último commit ya subido (`cced1d7`). `main` continúa esa historia: el push no necesita forzarse. Sin ISOs ni secretos en el repositorio. **Falta elegir licencia.**

## 2026-12-03 — ISO de prueba -shell0.2 (energía, escritorios, cursor y atajos)
- Lo de `-shell0.1` más: botón de energía corregido y con registro, una sola pantalla y sin gestos en VM, cursor siempre visible y atajos Super+A/W/N/M/X.
- `out/susej-2026.12.03-shell0.2-x86_64.iso` (2 113 830 912 bytes), en `susej_compartido` con el mismo sha256 `8ae4350a34836f0edaa6766b9159f3b038f9c33bf535dafc7e76b397a93e4209`. `airootfs.sfs` coincide con su sha512; shell idéntica a `configs/`. **Pendiente: prueba en VM.**

## 2026-12-03 — Investigación: sonido, cursor y franjas en la VM de pruebas (sin cambios en el perfil)
Comprobado en el sistema construido de `-shell0.2`; las causas en la VM de pruebas están **sin confirmar**.
- **Audio**: instalados `alsa-utils`, `pipewire`, `pipewire-pulse`, `pipewire-alsa`, `wireplumber`; `snd_hda_intel` forzado; servicios de usuario activados y `ConditionUser` anulado; `susej-alsa-unmute` en `sound.target`. Que el panel muestre 98 % indica que PipeWire responde, **no que haya tarjeta**: sin ella, WirePlumber crea «Dummy Output» (`auto_null`), con volumen y sin sonido. **Defecto de la shell**: `services/Quick.qml` la cuenta como salida real.
- **Cursor**: `cursor.no_hardware_cursors = 1` en modo VM; `input` solo fija `kb_layout`, `follow_mouse = 1` y touchpad. `virtualbox-guest-utils` instalado y `vboxservice` activado; `VBoxClient` (portapapeles y cambio de tamaño) no arranca en Hyprland, que no lee `/etc/xdg/autostart`.
- **Gráficos**: el kernel avisa con VMSVGA de que `vmwgfx` está en «unsupported hypervisor» y «likely broken» (visto en la VM de desarrollo, mismo VirtualBox). No hay nada configurado para ello. Candidatos por probar, de menos a más invasivo: 3D desactivado, `debug.damage_tracking = 0`, `AQ_NO_MODIFIERS=1`, `AQ_NO_ATOMIC=1`, render por software, o controlador VBoxSVGA (`vboxvideo`).

## 2026-12-03 — Botón «Desbloquear» en la pantalla de bloqueo (sin ISO nueva)
- El usuario informa de que Enter con el campo vacío no desbloquea la sesión live. **Causa sin encontrar** (PAM de la ISO admite contraseñas vacías); ahora la salida de hyprlock queda en `/tmp/susej-lock.log`.
- Si el usuario no tiene contraseña: botón «Desbloquear» y cursor visible en lugar del campo de contraseña (`assets/hyprlock-live.conf`), y atajo Super+Shift+L, que actúa con la pantalla bloqueada. Ambos llaman a `scripts/susej-unlock` (`SIGUSR1` a hyprlock).
- Con contraseña no hay botón (`assets/hyprlock-clave.conf`) y `susej-unlock` se niega. Probado con `passwd` y `pkill` simulados; hyprlock real, pendiente de la VM.

## 2026-12-03 — ISO de prueba -shell0.3 (botón «Desbloquear»)
- Lo de `-shell0.2` más el botón «Desbloquear» y Super+Shift+L. Sonido y franjas en la VM, sin resolver.
- `out/susej-2026.12.03-shell0.3-x86_64.iso` (2 113 830 912 bytes), en `susej_compartido` con el mismo sha256 `74a6f5c1e1f45b5579fa150fd1a4c00ab3948be17a213e8cc4b30f55f9af4989`. `airootfs.sfs` coincide con su sha512. Copia por trozos con 2 reintentos. **Pendiente: prueba en VM.**

## 2026-12-05 — Más espacio para las ventanas y monitor ocultable (ISO -shell0.4)
- **Escala fija 1** (antes «auto» fuera de la VM): en laptops 1080p Hyprland podía elegir 1,25 o más, agrandarlo todo y dejar poco espacio. Sin confirmar en la laptop real (`hyprctl monitors`). En pantallas 4K todo se verá pequeño.
- **Márgenes**: `gaps_in` 5→3, `gaps_out` 10→4; borde de la shell 10→6 px (grande), 7→5 (mediana), 5→4 (compacta); barra 44→38 px, iconos del dock 46→40, dock lateral 80→72 px. En 1920×1080 el hueco para ventanas pasa de unos 1810×934 a unos 1840×966.
- **Monitor del sistema fijo**: **Super+Shift+M** lo muestra u oculta en pantallas medianas y grandes y se recuerda (`sysmonShown` en `~/.config/susej/settings.json`). Super+M sigue igual (monitor flotante). El reloj se aparta del monitor (comprobado en capturas).
- Probado en vista previa: `docs/capturas/monitor-{1920x1080,1366x768}-{visible,oculto}.png`; IPC `sysmondesk toggle` alterna y guarda.

## 2026-12-05 — Lupa de pantalla (posterior a la ISO -shell0.4)
- Super + = o Super + «+» (también «+» del teclado numérico) acerca ×1,25 por pulsación hasta ×10; Super + - aleja; Super + 0 vuelve a normal. Mantener pulsado repite. Teclas antes libres; ningún atajo cambiado.
- Usa `cursor.zoom_factor` con `hl.get_config`/`hl.config` desde el propio atajo (Lua); `zoom_detached_camera = false` y `zoom_rigid = false` para que la vista siga al cursor.
- Comprobado en Hyprland 0.57.2 que el valor se lee y cambia (1 → 1,25 → 1,5625 → 1,25 → 1); `--verify-config` correcto en modo PC y VM. El zoom visible solo se puede ver en Hyprland real: pendiente de la VM o la laptop.
- Kitty sin cambios: ya trae Ctrl + Shift + «+»/«-» para la letra.

## 2026-12-05 — ISOs de prueba -shell0.4 y -shell0.5
- `-shell0.4`: escala 1, márgenes menores, Super+Shift+M. Sin lupa (ya se construía cuando se pidió). sha256 `453f6fc10ff68de8acc83470404d97f940a3db96ce04b38ab26b59e48d5dfd61`.
- **`-shell0.5`** (la buena: todo lo anterior + lupa): `out/susej-2026.12.05-shell0.5-x86_64.iso`, 2 115 796 992 bytes, sha256 `a8e34bfce0bfbb791ba21d2dee571eb6dfe4409103d0cfaac0700e32c3be6a73`, igual en `susej_compartido`; `airootfs.sfs` coincide con su sha512. **Pendiente: prueba en VM y laptop.**

## 2026-12-06 — Monitor ocultable, un solo dock y fondos de ambiente anime
- **Monitor del sistema**: oculto por defecto. Se muestra u oculta con el botón de pulso de la barra (resaltado si está visible), la **X** de su cabecera o **Super+Shift+M** (Super+M seguía usado por el monitor flotante y no se cambió). Se recuerda en `settings.json` (`sysmonShown`).
- **Un solo dock**: el lateral izquierdo en toda pantalla con alto ≥ 700 px; el inferior solo donde no cabe (800×600, 1024×600). El lateral recibe Editor, Música y Papelera, las apps abiertas no fijadas tras un separador (con indicador; clic para enfocar), el menú de clic derecho «Nueva ventana» / «Cerrar» y la tecla Esc. Ventanas sin tapar: solo reserva espacio el dock visible.
- **Fondos**: se conserva `susej-noche` (la luna). Nuevos `susej-{rojo,azul,verde,amarillo,violeta,naranja,rosa}.png` de `assets/wallpapers/generar-anime.py` (SVG procedural original, CC0, sin personajes): torii con luna roja, ciudad neón con lluvia, aurora sobre bosque, festival de faroles, cumbres bajo la Vía Láctea, atardecer en el mar, sendero de cerezos. Las lunas de rojo y rosa quedan apartadas del reloj. Los anteriores (aurora, cumbre, medianoche) **no se borraron**: pasan a `assets/wallpapers/anteriores/`, fuera de la ISO. Los temas Aurora/Cumbre/Brasa usan verde/violeta/naranja.
- **Filtro del carrusel**: de 6 a 8 grupos (añadidos amarillo y rosa). Cada fondo cae en su color (cálculo con la misma fórmula); `susej-noche` (253°) queda en «azul» con el límite a 256°.
- **Matugen**: probado con los 7; acento del color de cada fondo, contraste 4,5:1 (blanco sobre acento) y 18,9:1 (texto sobre paneles). Las imágenes de `~/Pictures/Wallpapers` siguen en el carrusel (probado con un HOME temporal).
- Capturas (vista previa): `docs/capturas/dock-*.png`, `fondo-*.png`, `fondos-carrusel-7colores.png`, `fondos-anime-hoja.png`. Lo que solo se ve en Hyprland real (apps abiertas en el dock, reservas de espacio) queda pendiente de la VM.

## 2026-12-06 — Selector de color de acento (Controles rápidos › Apariencia)
- Opciones: **Automático** (colores del fondo, como antes), **Tema SUSEJ** fijo y 7 colores: rojo, azul, verde, amarillo, violeta, naranja y rosa. Se recuerda en `settings.json` (`accent`). Ningún atajo cambiado.
- Con un color elegido, `matugen color hex <color>` genera la paleta completa y se aplica con las mismas reglas de legibilidad que la del fondo: acento, bordes, resaltados, cristal y texto de barra, dock y paneles, sea cual sea el fondo. El texto blanco sobre el acento queda en 4,5:1, por eso amarillo y naranja se oscurecen al rellenar botones (en bordes se ven más vivos).
- Elegir un tema en el panel de temas, o activar los colores del fondo, quita el acento fijo.
- Vista previa: `SUSEJ_DEMO=quick SUSEJ_DEMO_QUICK=apariencia` abre Controles rápidos en Apariencia. Capturas 1366×768: `docs/capturas/acento-1366x768-*.png` (verde, amarillo, verde sobre el fondo rojo, naranja sobre el fondo azul, automático).

## 2026-12-06 — ISO de prueba -shell0.6 (todos los cambios)
- `out/susej-2026.12.06-shell0.6-x86_64.iso`, 2 119 729 152 bytes, sha256 `7de14a7168a92402fcb04a4f3e17fa620c8dd35b0e99bf3e66a1ae7d09430e70`, igual en `susej_compartido`; `airootfs.sfs` coincide con su sha512 y la shell de la ISO es idéntica a `configs/`. Incluye lo de `-shell0.5` + monitor ocultable, un solo dock, fondos anime con filtro de 7 colores y selector de acento. Una construcción anterior se detuvo a petición del usuario sin dejar montajes. **Pendiente: prueba en VM y laptop.**

## 2026-12-06 — Dock abajo, barra y dock algo más pequeños, pantalla completa real
- **Dock**: de nuevo abajo, centrado y flotante; el lateral izquierdo se eliminó (`SideDock.qml` quitado; sigue en el historial de git). Un solo dock en todos los tamaños con todo lo que tenía el lateral: Aplicaciones, Inicio, Archivos, Terminal, Navegador, Juegos, Editor, Música, Papelera, Energía y apps abiertas con indicador; las que no caben en el ancho se omiten.
- **Tamaños** (un poco menores, legibles): barra 38→35 px (grande), 34→31 (mediana), 30→28 (compacta); texto de barra 14,5→14, 14→13,5, 13,5→13; iconos de barra −1 px; iconos del dock 40→36, 34→31, 28→26.
- **Pantalla completa** (Super+F, sin cambios): con una ventana en pantalla completa la barra y el dock se ocultan y no reservan espacio. La barra reaparece encima al tocar el borde superior o con **Super+Esc** (tecla antes libre; Esc solo no se usa). El dock aparece si se abre su menú (Super+X). Paneles abiertos en pantalla completa, por encima. Al salir, todo vuelve.
- `--verify-config` correcto en PC y VM. Capturas (vista previa, pantalla completa simulada con `SUSEJ_DEMO_FS`): `docs/capturas/v07-*.png`. El ocultado real con Hyprland, pendiente de la VM. ISO no construida (a la espera del usuario).

## 2026-12-06 — ISO de prueba -shell0.7
- `out/susej-2026.12.06-shell0.7-x86_64.iso`, 2 119 729 152 bytes, sha256 `f43c7dc2f772998013450fae3c7463f9dc51953da24c8cc6b6238eda87b2cde0`, igual en `susej_compartido`; `airootfs.sfs` coincide con su sha512 y la shell es idéntica a `configs/`. `-shell0.6` + dock único abajo, barra y dock algo menores y pantalla completa con barra oculta (borde superior / Super+Esc). **Pendiente: prueba en VM y laptop.**

## 2026-12-07 — Licencia del proyecto: GPL-3.0-or-later
- Decidido por el usuario. `LICENSE` con el texto oficial de la GPL-3.0 (copia literal del paquete `licenses` de Arch, `/usr/share/licenses/spdx/GPL-3.0-or-later.txt`).
- `README.md`: sección «Licencia» (Copyright © 2026 Proyecto SUSEJ). Excepciones: los fondos siguen en CC0; el nombre y el logo de SUSEJ no los cubre la GPL (las versiones modificadas deben usar otro nombre y logo); lo de terceros conserva su licencia (`THIRD-PARTY.md`, que ahora remite a `LICENSE`).
- La ISO `-shell0.7` no lleva aún el archivo `LICENSE`: entrará en la próxima ISO.

## 2026-12-07 — README al día para subir a GitHub
- Versión actual (`-shell0.7`, tamaño y SHA-256), «Qué incluye» según lo actual (un solo dock, monitor oculto, acento, pantalla completa, lupa, fondos), «Estado» (audio y franjas abiertos, sin instalador propio, requisitos sin medir) y capturas recientes. Enlaces a capturas comprobados.
