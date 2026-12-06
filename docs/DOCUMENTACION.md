# SUSEJ — Documentación del proyecto

> Documento generado a partir del código, `README.md`, `docs/CHANGELOG.md`,
> `docs/PLAN-escritorio.md`, `AGENTS.md` y las capturas de `docs/capturas/`.
> Estado a **2026-12-01**. Lo que no está hecho se marca como **pendiente**.

---

## 1. Resumen

**SUSEJ** es una distribución Linux propia basada en **Arch Linux**, construida con
**Archiso** de forma reproducible. Su versión de escritorio usa el compositor Wayland
**Hyprland** (0.57, configuración en Lua) y una shell gráfica propia, **susej-shell**,
escrita en **QML** sobre **Quickshell 0.3.2**.

Objetivo: una ISO arrancable (en VirtualBox y en PC real) que entre directamente en un
escritorio Hyprland con identidad visual SUSEJ (tema azul profundo/azul eléctrico/violeta,
logo «S», efecto cristal), barra, docks, reloj, monitor del sistema, notificaciones,
lanzador de apps y selector de fondos, adaptado a pantallas pequeñas (VM) y grandes.

Tagline y lema que muestra la shell (`theme/Config.qml`): «Linux for a greater future» y
«Dream • Build • Explore».

![Escritorio SUSEJ a 1920×1080](capturas/r2-1920x1080.png)

---

## 2. Estado actual

### Etapas completadas

| Etapa | Contenido | Commit |
|---|---|---|
| Base del sistema | Perfil `archiso/` (copia de releng), arranque, `noapic` para VirtualBox, locale | `c88056d`, `f63d596` |
| ISO con Hyprland | Paquetes del escritorio, Hyprland automático en tty1 | `c88056d` |
| susej-shell etapa 1 | Barra superior y reloj central responsive | `04f5b87` |
| susej-shell etapa 2 | Dock inferior y dock lateral | `0eb8faf` |
| susej-shell etapa 3 | Monitor del sistema con datos reales | `e08f2bc` |
| ISO con susej-shell | NetworkManager, paquetes de la shell, `scripts/build.sh` | `10554e5` |
| Ajustes tras VM | Logo «S», paneles exclusivos, «Cerrar» desde el dock, selector de fondos | `a8278b4` |
| Tamaños por breakpoint | Métricas propias por clase; arreglo de ventanas en VM (config) | `1d2de01` |
| susej-shell etapa 4 | Notificaciones (avisos, centro con historial, «No molestar») | `cbc89fd` |
| susej-shell etapa 5 | Lanzador de apps propio (sustituye a wofi) | `21fb6d3` |
| susej-shell etapa 6 | Controles rápidos (volumen, brillo, Wi-Fi, Bluetooth, batería) | ver CHANGELOG |
| Carrusel y herramientas | Carrusel a pantalla completa, temas, multimedia, captura, portapapeles, ventanas, modo noche, clima, programas, instalar, bloqueo | ver CHANGELOG |
| Mejoras visuales | Colores dinámicos (Matugen), calendario, idioma y estilo del reloj, carrusel de fondos | ver CHANGELOG |

### Etapas pendientes

- Pruebas de los controles rápidos con hardware real (Wi-Fi, Bluetooth, brillo) — **pendiente**.
- Revisión contra el documento original del proyecto — **pendiente** (ver §10).
- Pruebas en VM de la última ISO — **pendiente**.

### ISO más reciente

| ISO | Contenido | Estado |
|---|---|---|
| `out/susej-2026.12.03-shell0.3-x86_64.iso` (2,1 GB, sha256 `74a6f5c1…4989`) | **La más reciente**: `-shell0.2` + botón «Desbloquear» | En `out/` y en Windows. **Pendiente: prueba en VM.** |
| `out/susej-2026.12.03-shell0.2-x86_64.iso` (2,1 GB, sha256 `8ae4350a…4209`) | Energía corregida, una sola pantalla en VM, cursor y atajos de paneles | En `out/` y en Windows. **Pendiente: prueba en VM.** |
| `out/susej-2026.12.03-shell0.1-x86_64.iso` (2,1 GB, sha256 `44c592ca…9afb`) | Posterior a `-shell12`: reloj Geométrico en lugar de Cyber y Pincel | En `out/` y en Windows. **Pendiente: prueba en VM.** |
| `out/susej-2026.12.02-shell12-x86_64.iso` (2,1 GB, sha256 `f2d6c18f…5ace`) | `-shell11` + relojes Cyber y Pincel y reloj movible | En `out/` y en Windows. **Pendiente: prueba en VM.** |
| `out/susej-2026.12.02-shell11-x86_64.iso` (2,1 GB, sha256 `3f32981b…66f3`) | Audio de root corregido, carrusel a pantalla completa y herramientas | En `out/`. Solo en `out/`; sustituida por `-shell12`. |

Las ISOs anteriores (hasta la `-shell10`) se borraron el 2026-12-01 y el 2026-12-02 a petición
del usuario; su historia está en el CHANGELOG.

> Desde `-shell4` la ISO incluye el lanzador (Super+D) y los controles rápidos, y ya no lleva `wofi`.

---

## 3. Arquitectura

### Proyecto

```
susej/
├── AGENTS.md                reglas y estado del proyecto
├── archiso/                 perfil de Archiso (copia de releng)
│   ├── packages.x86_64      paquetes de la ISO (177)
│   ├── profiledef.sh        nombre (susej) y versión de la ISO
│   ├── efiboot/, syslinux/, grub/   entradas de arranque (incl. «SUSEJ VirtualBox (noapic)»)
│   └── airootfs/root/       .zprofile (Hyprland en tty1) y .config/hypr/hyprland.lua
├── assets/wallpapers/       generadores de fondos (Python, CC0)
├── configs/
│   ├── hypr/dev-tty.lua     config de prueba de Hyprland desde TTY (no es la de la ISO)
│   └── quickshell/susej/    susej-shell (se copia a la ISO al construir)
├── scripts/
│   ├── build.sh             construye la ISO
│   └── susej-preview.sh     vista previa de la shell en una ventana (KDE)
└── docs/                    CHANGELOG, plan, capturas y esta documentación
```

### susej-shell (`configs/quickshell/susej/`)

```
shell.qml        entrada: una ScreenShell por pantalla (Hyprland) o PreviewWindow (vista previa)
theme/           Theme (colores, fuentes, iconos), Metrics (responsive), Config (opciones)
services/        lógica y datos, sin interfaz (singletons)
widgets/         piezas visuales reutilizables
modules/
  bar/           barra superior
  dock/          dock inferior, dock lateral, menú de energía, menú de app
  desktop/       fondo, reloj grande, selector de fondos
  sysmon/        monitor del sistema
  notif/         avisos emergentes, tarjeta y centro de notificaciones
  launcher/      lanzador de apps
  calendar/      calendario mensual
  quick/         controles rápidos
  shell/         composición por pantalla (Hyprland) y vista previa
assets/          logo y fondos incluidos
```

| Carpeta | Archivos | Qué hace |
|---|---|---|
| `theme/` | `Theme.qml` | Paleta SUSEJ (`#05081a`, azul `#2f7bff`, violeta `#8a3dff`, rojo `#ff2d55`), fuentes (Inter, Symbols Nerd Font), iconos y animaciones (desactivadas en VM con `SUSEJ_VM=1`). Tipografía: Inter Medium (500) con cifras tabulares (`widgets/Txt.qml`), SemiBold en títulos y números importantes. |
| | `Metrics.qml` | Breakpoints y todos los tamaños (ver §5). |
| | `Config.qml` | Marca, lema, huecos del dock y del dock lateral, formato de hora, modo vista previa. |
| | `Settings.qml` | Ajustes del usuario (`~/.config/susej/settings.json`): colores dinámicos, idioma y estilo del reloj. |
| | `Matugen.qml` | Paleta del fondo con Matugen (solo al cambiar de fondo; caché `~/.cache/susej/palette.json`). |
| `services/` | `Stats.qml` | CPU, RAM, temperatura, disco, red, GPU y procesos desde `/proc` y `/sys` (derivado de MC-shell, MIT). |
| | `Net.qml` | Tipo de conexión con `nmcli`. |
| | `Media.qml` | Reproductor MPRIS (título, artista, carátula, controles). |
| | `Desk.qml` | Escritorios de Hyprland. |
| | `Apps.qml` | Apps del dock (.desktop), ventanas de Hyprland, enfocar/abrir/cerrar. |
| | `Power.qml` | Bloquear (hyprlock), cerrar sesión, reiniciar, apagar (ignorado en vista previa). |
| | `Wallpapers.qml` | Lista de fondos y fondo elegido (`~/.config/susej/wallpaper`). |
| | `Notifs.qml` | Servidor de notificaciones, historial, avisos, «No molestar». |
| | `Launcher.qml` | Búsqueda de apps, usos, IPC `launcher`. |
| | `Quick.qml` | Volumen (wpctl), brillo (brightnessctl), Wi-Fi (nmcli), Bluetooth (bluetoothctl). |
| | `ShellState.qml` | Panel flotante abierto (solo uno a la vez). |
| `widgets/` | `Glass`, `Txt`, `Ico`, `Clickable`, `Ring`, `Sparkline`, `BarGraph`, `Slider`, `Toggle` | Panel de cristal, texto, icono Nerd Font, zona clicable, anillo, gráficas, deslizador e interruptor. |
| `modules/shell/` | `ScreenShell.qml` | En Hyprland: cada pieza en su ventana layer-shell (fondo, barra, dock, dock lateral, paneles). Barra y docks reservan espacio (`exclusiveZone`). |
| | `Surface.qml`, `PreviewWindow.qml` | Vista previa: todo dentro de una ventana normal, con capturas automáticas (`SUSEJ_SHOT`) y demos (`SUSEJ_DEMO`). |

---

## 4. Componentes

### Barra superior — `modules/bar/`
- `Bar.qml`: tres grupos de cristal. Izquierda: logo «S», «SUSEJ», lema (solo grande) y
  escritorios. Centro: mini reproductor. Derecha: CPU/RAM/temperatura (en compacto un único
  botón que abre el monitor), botón de controles rápidos (ajustes + red + batería), hora,
  botón de fondos y campana.
- `Workspaces.qml` (escritorios de Hyprland; en compacto solo 1-4 + el actual), `MiniPlayer.qml`
  (MPRIS), `StatChip.qml`, `BarClock.qml`. Logo: `assets/susej-logo.svg` (original, CC0).

### Dock — `modules/dock/`
Un solo dock, **abajo, centrado y flotante**, en todos los tamaños (el lateral izquierdo se eliminó).
Reserva su espacio (`exclusiveZone`): las ventanas no quedan tapadas.

![Dock en 1920×1080](capturas/v07-1920x1080-dock.png)
![Menú «Cerrar» en 1366×768](capturas/v07-1366x768-menu-cerrar.png)

- `Dock.qml`: Aplicaciones, Inicio, Archivos, Terminal, Navegador, Juegos, Editor, Música, Papelera
  (`Config.dockSlots`; lo no instalado no aparece) y **Energía** al final; las apps abiertas no fijadas
  van tras un separador, con indicador (las que no caben en el ancho se omiten). Zoom y etiqueta al
  pasar el cursor; clic = enfocar o abrir; **clic derecho = «Nueva ventana» / «Cerrar»** (`AppMenu.qml`).
- `PowerMenu.qml`: Bloquear, Cerrar sesión, Reiniciar, Apagar. `AppIcon.qml`: icono (Papirus-Dark).

![Menú de app del dock](capturas/ajustes-800x600-appmenu.png)
![Menú de energía (abrirlo cierra el monitor)](capturas/ajustes-1024x768-power-sysmon.png)

### Reloj grande — `modules/desktop/BigClock.qml`
Hora, día de la semana, fecha y lema sobre el fondo; se coloca en el hueco libre que dejan
barra, docks y monitor (`DesktopLayer.qml`). Se actualiza por minuto. Tres estilos: «Fino»,
«Negrita» (horas gruesas, minutos en color de acento) y «Geométrico» (un solo color, día grande con
cortes angulares, fecha y hora entre guiones; `ClockGeometrico.qml`, fuente Michroma; color del
texto o de acento). Día y fecha en español (por defecto),
inglés, japonés o chino. Clic → calendario. **Se puede mover**: arrastrándolo o con las 9
posiciones de Controles rápidos › Apariencia (centro por defecto, con «Restablecer posición»). Se
guarda como fracción de la pantalla y siempre se ajusta al área libre; si un panel abierto lo
taparía, se aparta.

| Arrastrado a una esquina | Con un panel abierto |
|---|---|
| ![](capturas/reloj-arrastrado-800x600.png) | ![](capturas/reloj-panel-abierto-800x600.png) |

| Geométrico | En color de acento |
|---|---|
| ![](capturas/reloj-geometrico-1366x768.png) | ![](capturas/reloj-geometrico-acento-1366x768.png) |

![Reloj en negrita e inglés con calendario](capturas/reloj-negrita-ingles-1366x768.png)

### Calendario — `modules/calendar/CalendarPanel.qml`
Clic en el reloj grande o en la hora de la barra. Mes en el idioma del reloj, semana de lunes
a domingo, hoy resaltado, días de otros meses atenuados; ‹ ›, rueda o ←/→ cambian de mes y
«Hoy» vuelve al actual. Cabe completo en 800×600.

![Calendario con colores del fondo naranja](capturas/color-naranja-calendario-800x600.png)

### Colores dinámicos — `theme/Matugen.qml` + `theme/Theme.qml`
Al elegir un fondo (incluidos los de `~/Pictures/Wallpapers`) Matugen extrae su paleta y
barra, dock, reloj, paneles y botones toman esos tonos con una transición suave (lila →
lilas, verde → verdes). Si el contraste es bajo se aclara el texto o se oscurece el acento.
Matugen solo se ejecuta al cambiar de fondo (con caché). Interruptor en controles rápidos ›
Apariencia para volver al tema fijo SUSEJ (azul eléctrico y rojo).

| Fondo verde | Tema fijo SUSEJ |
|---|---|
| ![](capturas/color-verde-1366x768.png) | ![](capturas/tema-fijo-800x600.png) |

### Pantalla completa (Super + F)
Si la pantalla tiene una ventana en pantalla completa (`HyprlandWorkspace.hasFullscreen`), la barra y el dock
se ocultan y dejan de reservar espacio: la ventana usa toda la pantalla. La barra reaparece **por encima**
al llevar el cursor al borde superior (franja invisible de 2 px) y se va al apartarlo, o con **Super + Esc**.
El dock solo aparece si se abre su menú (Super + X, menú de app). Los paneles abiertos desde la barra se
muestran encima de la ventana. Al salir de pantalla completa todo vuelve a su sitio. Vista previa:
`SUSEJ_DEMO_FS=1` (ventana simulada) y `SUSEJ_DEMO_FS=reveal` (con la barra mostrada).

![Pantalla completa con la barra mostrada](capturas/v07-1366x768-fs-barra.png)

### Monitor del sistema — `modules/sysmon/`
`SysMonPanel.qml` (+ `MetricRow.qml`, `InfoRow.qml`): CPU, RAM y GPU con anillo y gráfica,
temperatura, disco, red ↓/↑ con historial y 5 procesos principales. Datos reales; lo que no
se puede leer muestra «No disponible». **Oculto por defecto**; se muestra u oculta (y se recuerda en
`settings.json`, `sysmonShown`) con el botón de pulso de la barra, la **X** de su cabecera o **Super+Shift+M**.
Fijo a la derecha en mediano/grande; desplegable
desde la barra en compacto. Solo consulta GPU/procesos con el panel visible.

![Monitor desplegable en compacto](capturas/etapa3-monitor-desplegable-800x600.png)

### Notificaciones — `modules/notif/` + `services/Notifs.qml`
- La shell es el servidor `org.freedesktop.Notifications` (sin Mako).
- `NotifPopups.qml`: avisos arriba a la derecha (máx. 3, 6 s; críticos hasta cerrarlos;
  botones de acción). `NotifCard.qml`: tarjeta (icono/imagen, app, hora, texto, acciones).
- `NotifCenter.qml`: centro desde la campana con historial (50), «Limpiar todo» y
  «No molestar» (guardado en `~/.config/susej/dnd`; los críticos se siguen mostrando).
- Campana con contador de no leídas e icono tachado con «No molestar».

![Avisos reales enviados con notify-send](capturas/etapa4-servidor-real.png)
![Centro de notificaciones](capturas/etapa4-1366x768-notifcenter.png)
![«No molestar» en compacto](capturas/etapa4-800x600-dnd.png)

### Lanzador de apps — `modules/launcher/LauncherOverlay.qml` + `services/Launcher.qml`
Busca mientras escribes en las entradas .desktop (nombre, nombre genérico, palabras clave,
id y descripción, sin acentos); sin texto muestra primero las más usadas
(`~/.config/susej/launcher.json`). Flechas/Tab/RePág/AvPág, Enter abre, Esc o clic fuera
cierra. Se abre con el botón de apps del dock o **Super+D** (IPC
`qs ipc -p ~/.config/quickshell/susej call launcher toggle`). **En la ISO a partir de la
próxima versión** (pendiente).

![Lanzador](capturas/etapa5-1366x768.png)
![Búsqueda](capturas/etapa5-1366x768-busqueda.png)

### Controles rápidos — `modules/quick/` + `services/Quick.qml`
Desde el botón de ajustes/red/batería de la barra:
- **Volumen**: deslizador y silenciar (`wpctl`, PipeWire).
- **Brillo**: deslizador (`brightnessctl`, mínimo 1 %).
- **Wi-Fi**: activar/desactivar, buscar, lista de redes con señal y candado, conectar
  (con contraseña si hace falta) y desconectar (`nmcli`). Muestra el error real si falla.
- **Bluetooth**: activar/desactivar (`bluetoothctl`, con `rfkill unblock`).
- **Batería**: porcentaje, estado y tiempo restante (UPower).

Lo que no tiene herramienta o hardware dice **«No disponible»** con el motivo (en Volumen distingue PipeWire parado, WirePlumber parado o «no hay ninguna salida de audio») (en una VM:
brillo, Wi-Fi y normalmente Bluetooth). Solo consulta con el panel abierto.

![Controles rápidos con datos reales de la VM](capturas/etapa6-1366x768.png)
![Controles rápidos con herramientas simuladas (datos de prueba)](capturas/etapa6-800x600-simulado.png)

### Carrusel de fondos — `modules/desktop/WallpaperPicker.qml`
Botón de imagen de la barra o clic derecho en el escritorio. A pantalla completa, con el
escritorio oscurecido: franja circular de 5/7/9 paralelogramos (compacto/mediano/grande)
inclinados 13°, el seleccionado más grande en el centro. Rueda o ←/→, clic para centrar, Enter
o clic en el central aplica y cierra, Esc cierra. Puntos para filtrar por color dominante
(`services/WallColors.qml`). Muestra los fondos incluidos y los de `~/Pictures/Wallpapers` (png,
jpg, webp), que nunca se copian a la ISO ni al repositorio. Solo se cargan las miniaturas visibles.

![Carrusel de fondos](capturas/carrusel2-1366x768.png)

### Herramientas — `modules/tools/`
Se abren desde la rejilla de controles rápidos (`modules/quick/ToolsGrid.qml`) o con su atajo, en
una ventana modal común (`modules/shell/Modal.qml`, `Overlays.qml`). Cerradas, no existen.

| Función | Archivos | Notas |
|---|---|---|
| Temas | `ThemesPanel.qml`, `theme/Themes.qml` | SUSEJ, Aurora, Cumbre y Brasa (colores + fondo). Conviven con Matugen. |
| Multimedia | `MediaPanel.qml`, `services/Cava.qml` | MPRIS y espectro; `cava` solo con música y el panel abierto. |
| Captura y grabación | `CapturePanel.qml`, `services/Capture.qml`, `scripts/susej-capture` | grim, slurp, wf-recorder. Tiempo de grabación en la barra. |
| Portapapeles | `ClipboardPanel.qml`, `services/Clip.qml` | cliphist, 50 entradas, búsqueda, borrar todo. Necesita dos vigilantes `wl-paste`. |
| Ventanas | `WindowsPanel.qml` | Miniaturas con `ScreencopyView`; icono si no es posible. |
| Clima | `WeatherPanel.qml`, `services/Weather.qml` | Open-Meteo, Cochabamba por defecto, cada 30 min; indicador bajo el reloj. |
| Programas | `WelcomePanel.qml`, `services/Live.qml`, `scripts/susej-install-apps` | Repositorios oficiales con pacman; se abre sola la primera vez. |
| Instalar | `InstallPanel.qml`, `scripts/susej-install-system` | Solo en la sesión live. Abre archinstall: **instala Arch, aún no copia el escritorio SUSEJ**. |
| Bloqueo | `scripts/susej-lock`, `assets/hyprlock.conf` | En la sesión live, botón «Desbloquear» o Super+Shift+L (`scripts/susej-unlock`); con contraseña, solo la contraseña. Automático: desactivado por defecto. |
| Modo noche | `services/Night.qml` | hyprsunset; sección en controles rápidos. |

| | |
|---|---|
| ![Temas](capturas/temas-1366x768.png) | ![Multimedia](capturas/multimedia-1366x768.png) |
| ![Portapapeles](capturas/portapapeles-1366x768.png) | ![Ventanas (de muestra)](capturas/ventanas-1366x768.png) |
| ![Clima](capturas/clima-1366x768.png) | ![Programas](capturas/bienvenida-1366x768.png) |

> Solo un panel flotante abierto a la vez (`ShellState.panel`: monitor desplegable, energía,
> fondos, menú de app, notificaciones, lanzador, controles rápidos, calendario, herramientas). Clic izquierdo en el escritorio cierra el abierto.

---

## 5. Diseño responsive

`theme/Metrics.qml` recibe el tamaño **lógico** de cada pantalla (ya dividido por la
escala) y nunca la resolución física.

| Clase | Condición | Ejemplos |
|---|---|---|
| **compacto** | ancho < 1100 **o** alto < 700 | 800×600, 1024×600, 1024×768 (VM) |
| **mediano** | ancho < 1600 **o** alto < 900 | 1280×800, 1366×768, 1440×900 |
| **grande** | el resto | 1920×1080 y mayores |

Cómo funciona:
- `c(compacto, mediano, grande)` elige un **tamaño base por clase** y lo multiplica por `cu`,
  un ajuste suave según el ancho dentro de la clase (compacto 0,72–0,92; mediano 0,85–1;
  grande 1–1,2). No es un escalado fijo: cada clase tiene sus propios valores.
- El monitor del sistema y el reloj usan otra unidad (`u`) que no cambió con los ajustes.

| Elemento | Compacto | Mediano | Grande |
|---|---|---|---|
| Alto de barra (base) | 28 px (mín. 24) | 31 px | 35 px |
| Iconos del dock | 26 → 22–24 px | 31 px | 36 px |
| Dock | uno solo, abajo y centrado | uno solo, abajo y centrado | uno solo, abajo y centrado |
| Barra derecha | un botón CPU que abre el monitor | CPU/RAM con etiqueta en línea | CPU/RAM/Temp con etiqueta encima |
| Lema en la barra | no | no | sí |
| Monitor del sistema | desplegable con scroll | fijo a la derecha, oculto por defecto | fijo a la derecha, oculto por defecto |
| Lanzador | celdas fijas de 104 px | `c()` | `c()` |
| Controles rápidos | ancho ≤ 330 px, scroll | 360 px × `cu` | 390 px × `cu` |
| Texto de barra/paneles (`barFs`) | 13,5 × `cu` (mín. 11) | 14 × `cu` | 14,5 × `cu` |

| 800×600 | 1366×768 | 1920×1080 |
|---|---|---|
| ![](capturas/tipografia-800x600.png) | ![](capturas/tipografia-1366x768.png) | ![](capturas/tipografia-1920x1080.png) |

---

## 6. Atajos de teclado y uso

Tomados de `archiso/airootfs/root/.config/hypr/hyprland.lua` (tecla `mod` = **Super**):

| Atajo | Acción |
|---|---|
| Super + Return | Terminal (kitty) |
| Super + D | Lanzador de apps SUSEJ (desde `-shell4`; en ISOs anteriores, wofi) |
| Super + E | Archivos (Thunar) |
| Super + B | Navegador (Firefox) |
| Super + Q | Cerrar ventana |
| Super + F | Pantalla completa |
| Super + T | Alternar ventana flotante |
| Super + L | Bloquear (hyprlock) |
| Super + Shift + L | Desbloquear, solo si el usuario no tiene contraseña (sesión live) |
| Super + Shift + R | Reiniciar susej-shell |
| Super + Shift + E | Salir de Hyprland |
| Super + 1…9 | Ir al escritorio 1…9 |
| Super + Shift + 1…9 | Mover ventana al escritorio 1…9 |
| Super + A | Controles rápidos |
| Super + W | Carrusel de fondos |
| Super + N | Centro de notificaciones |
| Super + M | Monitor del sistema (flotante) |
| Super + Shift + M | Mostrar u ocultar el monitor fijo del escritorio (se recuerda; también botón de la barra y X del panel) |
| Super + = o Super + «+» | Lupa: acercar la pantalla (×1,25 por pulsación, hasta ×10; sigue al cursor) |
| Super + - | Lupa: alejar |
| Super + 0 | Lupa: tamaño normal |
| Ctrl + Shift + «+» / «-» (en Kitty) | Letra más grande / más pequeña (Ctrl + Shift + Retroceso: normal) |
| Super + Esc | En pantalla completa: mostrar / ocultar la barra (Esc solo no se usa como atajo global) |
| Super + X | Menú de energía (↑ ↓ y Enter) |
| Super + V | Historial del portapapeles |
| Super + Tab | Vista general de ventanas (repetir: siguiente) |
| Impr (Print) | Captura de pantalla completa |
| Super + Shift + S | Captura de una zona |
| Super + Shift + G | Grabar la pantalla / detener |
| Subir / bajar volumen (XF86AudioRaise/LowerVolume) | wpctl ±5 % (se repite al mantener; funciona bloqueado) |
| Silenciar (XF86AudioMute) | wpctl silenciar/activar salida |
| Silenciar micrófono (XF86AudioMicMute) | wpctl silenciar/activar entrada |
| Brillo + / − (XF86MonBrightnessUp/Down) | brightnessctl ±5 % (sin bajar de 1 %; se repite al mantener) |
| 3 dedos horizontal (touchpad, solo PC real) | Cambiar de escritorio |

Los vídeos van a `~/Videos`. Las capturas se guardan en `~/Pictures/Screenshots/susej-AAAAMMDD-HHMMSS.png`, se copian al
portapapeles (`wl-copy`) y avisan con una notificación de SUSEJ. Si se cancela la selección
de zona, no se guarda nada.

Los atajos de paneles abren y cierran; Esc cierra y solo hay un panel abierto a la vez. Cada panel
tiene su IPC: `qs ipc -p ~/.config/quickshell/susej call quick toggle` (`quick`, `wallpaper`,
`notifs`, `sysmon`, `power`, `launcher`; también `open` y `close`).

El escritorio solo cambia con Super+1…9, con los botones de la barra o al ir a una ventana que está
en otro (dock, Super+Tab). Ni rueda, ni bordes, ni esquinas.

Uso con ratón: botón de ajustes/red/batería de la barra → controles rápidos; clic derecho en el escritorio → fondos; clic derecho en una app del dock →
Nueva ventana / Cerrar; campana → notificaciones; botón CPU (compacto) → monitor.

Idioma, teclado y hora de la ISO:
- **Idioma: español.** `/etc/locale.conf` → `LANG=es_ES.UTF-8`; `/etc/locale.gen` incluye
  `es_ES.UTF-8` y `en_US.UTF-8`, que genera en el arranque `susej-locale.service` (oneshot,
  antes de tty1; no repite si ya están). Firefox en español con `firefox-i18n-es-es` y la
  política `/etc/firefox/policies/policies.json` (`RequestedLocales: es-ES, en-US`).
- **Teclado: «us»** (sin cambios). En Hyprland: `input.kb_layout = "us"` en `hyprland.lua`.
  En la consola (TTY) no hay `/etc/vconsole.conf`, así que se usa el mapa por defecto («us»).
- **Zona horaria: America/La_Paz** (`/etc/localtime` → `/usr/share/zoneinfo/America/La_Paz`).
  Los relojes de la shell usan `SystemClock` + hora local del sistema (comprobado: con
  otra `TZ` la vista previa muestra esa hora).

Audio de la ISO: las unidades de PipeWire de Arch llevan `ConditionUser=!root` y la sesión live
es de root, así que systemd las saltaba. `airootfs/etc/systemd/user/*.d/susej-root.conf` anula la
condición y `susej-audio-start` (desde `.zprofile`) comprueba los procesos y los lanza a mano si
faltan (registro: `/tmp/susej-audio.log`). También se carga `snd_hda_intel` y se quita el silencio
a ALSA. Diagnóstico: `susej-audio-diag`. **Pendiente de probar en la VM** (no incluido en `-shell10`).

Arranque de la ISO: login automático de root en tty1; `~/.zprofile` lanza Hyprland
(`susej.nogui` en la línea del kernel lo evita). En VM (`systemd-detect-virt`) se exporta
`SUSEJ_VM=1`: sin blur, sombras ni animaciones, cursor por software y escala 1.

---

## 7. Dependencias y licencias

### Paquetes principales de la ISO (`archiso/packages.x86_64`)
`hyprland`, `xdg-desktop-portal-hyprland`, `quickshell`, `kitty`, `thunar`, `gvfs`, `tumbler`,
`firefox`, `mpv`, `networkmanager`, `upower`, `hyprlock`, `libnotify`, `pipewire`,
`pipewire-pulse`, `pipewire-alsa`, `wireplumber`, `mesa`, `polkit`, `noto-fonts`, `inter-font`,
`ttf-nerd-fonts-symbols`, `papirus-icon-theme`, `wl-clipboard`, `grim`, `slurp`,
`virtualbox-guest-utils`, `brightnessctl`, `bluez`, `bluez-utils` (etapa 6; `bluetooth.service`
activado), `firefox-i18n-es-es`. Herramientas de terminal: `git`, `nano`, `neovim`, `btop`,
`fastfetch`, `curl`, `wget`, `unzip`, `zip`, `7zip` (sustituye a `p7zip`), `tree`, `fzf`, `ripgrep`,
`bat`, `tmux`, y de la lista base de releng `openssh`, `rsync`, `man-db`, `man-pages`.
`cava`, `wf-recorder`, `cliphist` y `hyprsunset` (herramientas de la shell), `matugen` (colores dinámicos) y `wqy-zenhei` (fuente para el reloj en japonés y chino). `wofi` se quitó en la etapa 5.

### Código y recursos de terceros (`configs/quickshell/susej/THIRD-PARTY.md`)

| Origen | Licencia | Uso |
|---|---|---|
| MC-shell (Wglly) | MIT | `services/Stats.qml` deriva de su `Stats.qml`; patrón de dispatch Lua `hl.dsp.*`. Atribución y texto MIT completo (incluye la nota sobre quickshell-niri y anomshell, MIT) en `THIRD-PARTY.md`. |
| MacShell (0-ss) | MIT | Referencia para el dock y el efecto cristal. No se copió código. |
| Prism Shell | Sin licencia | **Solo inspiración visual. No se copió código.** |
| teashopmanager/quickshell («Hampus Quickshell») | Sin licencia | **Solo inspiración visual. No se copió código.** |
| Inter | SIL OFL 1.1 | Tipografía. |
| Michroma | SIL OFL 1.1 | Reloj «Geométrico» (`assets/fonts/`, con su licencia). |
| Symbols Nerd Font | MIT | Iconos. |
| Papirus | GPL-3.0 (paquete de Arch) | Iconos de apps. |

### Fondos de pantalla
Obras originales de SUSEJ, **CC0**, generadas por código del propio proyecto:
- `susej-noche.png` — `assets/wallpapers/generar-noche.py`
- `susej-rojo`, `-azul`, `-verde`, `-amarillo`, `-violeta`, `-naranja`, `-rosa` (.png) — ambiente anime, uno por color: `assets/wallpapers/generar-anime.py` (`python3 generar-anime.py carpeta/` y `rsvg-convert -w 2560`). Los fondos abstractos anteriores (aurora, cumbre, medianoche) quedan en `assets/wallpapers/anteriores/`, fuera de la ISO.

![Los 7 fondos nuevos](capturas/fondos-anime-hoja.png)
![Carrusel con el filtro de 7 colores](capturas/fondos-carrusel-7colores.png)

Filtro del carrusel (`services/WallColors.qml`): rojo, naranja, amarillo, verde, azul, violeta, rosa y oscuros. Con colores automáticos, Matugen da un acento de su color a cada fondo; contraste comprobado: texto blanco sobre el acento 4,5:1 y texto sobre los paneles 18,9:1. Los temas Aurora, Cumbre y Brasa usan ahora `susej-verde`, `susej-violeta` y `susej-naranja`.

Todos figuran en `configs/quickshell/susej/THIRD-PARTY.md` (actualizado el 2026-12-01).

---

## 8. Construir y probar

### Construir la ISO
```
pkexec "$PWD/scripts/build.sh"      # desde la carpeta del proyecto
```
1. Copia `configs/quickshell/susej` a `archiso/airootfs/root/.config/quickshell/susej`.
2. Borra `work/` (temporales de mkarchiso).
3. `mkarchiso -v -w work -o out archiso` → `out/susej-<fecha>-<versión>-x86_64.iso`.

La versión (`-shell`, `-shell2`, `-shell3`…) está en `archiso/profiledef.sh`; se cambia
antes de cada ISO para no sobrescribir las anteriores. Compresión: squashfs zstd nivel 3.
Copia a Windows (carpeta compartida de VirtualBox) con `dd` y verificación `sha256sum`.

### Vista previa en KDE (sin Hyprland)
```
scripts/susej-preview.sh                 ventana redimensionable
scripts/susej-preview.sh 800x600         tamaño lógico fijo
scripts/susej-preview.sh 800x600 x.png   captura y sale
```
Demos: `SUSEJ_DEMO=power|sysmon|wallpaper|appmenu|power-sysmon|notif|notifcenter|dnd|launcher|quick|quick-actions`
(+ `SUSEJ_DEMO_QUERY`, `SUSEJ_DEMO_KEYS` para el lanzador). En la vista previa no se apaga
el equipo, no se abren apps desde el lanzador y no se registra el servidor de notificaciones
(en KDE pertenece a Plasma); los controles rápidos leen datos reales pero no ejecutan acciones
(`SUSEJ_QS_ACTIONS=1` las ejecuta). Servidor real aislado:
`dbus-run-session -- sh -c 'SUSEJ_PREVIEW=1366x768 SUSEJ_NOTIF_SERVER=1 qs -p … & sleep 2; notify-send Hola'`.

### Hyprland real desde TTY
Ctrl+Alt+F3 → login → `Hyprland -c ~/Projects/susej/configs/hypr/dev-tty.lua`.
Salir: Super+Shift+E. Volver a KDE: Ctrl+Alt+F1/F2. Validar sintaxis sin arrancar:
`Hyprland --verify-config -c <archivo.lua>`.

### VM (VirtualBox)
EFI, VMSVGA con 3D, 128 MB de vídeo, ≥ 4 GB RAM, ≥ 2 CPU. Arrancar con
**«SUSEJ VirtualBox (noapic)»**. Registros: `/tmp/hyprland.log`, `/tmp/susej-shell.log`.

---

## 9. Problemas conocidos y soluciones

| Problema | Causa | Solución |
|---|---|---|
| Kernel panic `IO-APIC + timer doesn't work!` en VirtualBox | Temporizador APIC en la VM | Entrada de arranque «SUSEJ VirtualBox (noapic)» (UEFI y BIOS). |
| Error 404 de los mirrors al instalar paquetes de desarrollo | Base de datos de paquetes local vieja (18-nov) frente a mirrors actualizados | Paquetes instalados desde `archive.archlinux.org` con las mismas versiones, sin `-Syu`. |
| Hyprland anidado dentro de KDE no arranca | El PC de desarrollo es una VM VirtualBox (vmwgfx): `no allocator available` | Probar con la vista previa (`susej-preview.sh`) o Hyprland real desde TTY (`dev-tty.lua`). |
| Ventanas (Firefox) más grandes que la pantalla en la VM, tapando la barra | Probable: `scale = auto` con el EDID falso de VirtualBox y ventanas flotantes sin límite | Escala 1 en VM, Firefox nativo Wayland, `size_limits_tiled = false`, `force_zero_scaling`, regla de flotantes 90 %×80 % centradas. **Pendiente de probar en VM** (`-shell3`). |
| Barra y docks demasiado grandes en la VM | Mediano/grande usaban los tamaños grandes | Tamaños base por breakpoint (`1d2de01`). **Pendiente de probar en VM.** |
| El escritorio cambia de 1 a 2 en el borde, el cursor desaparece y los clics fallan (VM) | Probable: segunda pantalla de VirtualBox conectada que no se ve | Una sola pantalla en modo VM; en VirtualBox, 1 monitor. **Pendiente de probar en VM.** |
| El botón de energía no hacía nada con dos pantallas | Cada dock alternaba el menú: se abría y se cerraba | Lo decide `Apps.powerRequested()` una sola vez; acciones en `scripts/susej-power`. |
| Menú de energía encima del monitor | Paneles independientes | Un solo panel abierto a la vez (`ShellState.panel`). |
| El dock se quedaba sin apps | Las entradas .desktop cargaban después del cálculo | `Apps.resolve` depende de `DesktopEntries` (`21fb6d3`). |
| `cp` a la carpeta compartida falla («enlace cruzado entre dispositivos») | vboxsf no admite bien `copy_file_range` | Copiar con `dd` y verificar con `sha256sum`. Si `dd` también se corta, copiar por trozos de 64 MB con `conv=notrunc,fsync` y reintentos. |
| Escritorio gráfico no iniciaba en la ISO | Faltaba el arranque de Hyprland | `.zprofile` en tty1 (sin `exec`: si falla, queda la terminal). |

### Ratón, pantalla y táctil en VirtualBox

VirtualBox no pasa el touchpad del portátil a la VM: Hyprland solo ve ratones. En la VM de
desarrollo aparecen «VirtualBox mouse integration» (posición absoluta) e «ImExPS/2 Generic Explorer
Mouse»; en la de pruebas, compruébalo con `hyprctl devices`.

| Ajuste | En VM | En PC con touchpad |
|---|---|---|
| `touchpad.natural_scroll`, `touchpad.tap_to_click` | Sin efecto (decide Windows) | Sí |
| Gesto de 3 dedos en horizontal | Desactivado | Cambia de escritorio |
| `no_hardware_cursors`, `no_warps`, una sola pantalla | Sí | No |

Ajustes recomendados (VM apagada):
- **Pantalla:** número de monitores **1**, VMSVGA, 128 MB de vídeo. Si el cursor falla, prueba sin 3D.
- **Sistema › Dispositivo apuntador:** **Ratón PS/2** o «Tableta USB»; no «Tableta multitáctil USB».
- **Entrada › Integración del ratón:** activada. Si los clics caen desplazados, desactívala
  (Host+I) y el ratón quedará capturado en la VM (Ctrl derecho lo suelta).

Comprobar en la VM: `hyprctl monitors all`, `hyprctl devices`, `hyprctl binds`, `hyprctl workspaces`.

Pendientes conocidos: con varias pantallas, la campana, los fondos y el monitor desplegable
se abrirían en todas a la vez (el lanzador ya solo en la pantalla con foco); «Cerrar» desde
el dock y Super+D solo se han probado fuera de Hyprland real.

---

## 10. Próximos pasos

1. **Controles rápidos** — hechos (etapa 6); falta probarlos con hardware real y en la VM.
2. **Probar en VM** la ISO `-shell3` y después una ISO con el lanzador (cuando se pida).
3. **Lo que falta respecto al plan / documento original** (revisión completa pendiente):

| Requisito | Estado |
|---|---|
| Calendario | Hecho (`modules/calendar/`) |
| Visualizador de audio con cava | Hecho (panel multimedia) |
| Colores dinámicos con Matugen (interruptor auto/fijo) | Hecho (`theme/Matugen.qml`); probar en la VM |
| Gestos del touchpad | Parcial: 3 dedos horizontal cambia de escritorio |
| Pantalla de bloqueo con estilo SUSEJ | Hecho; probar en la VM |
| Bloqueo/apagado automático (hypridle) | Bloqueo automático hecho (sin hypridle); apagar la pantalla, pendiente |
| OSD de volumen/brillo | Pendiente |
| Fondos con `awww` y selector Coverflow | Hecho con carrusel propio, sin awww; cambio automático pendiente |
| Brillo con `brightnessctl` | Hecho en controles rápidos (paquete en la ISO desde la etapa 6) |
| Multimedia con `playerctl` | Pendiente (la shell usa MPRIS directamente) |
| Vista previa de ventanas en el dock | Vista general hecha (Super+Tab); en el dock, pendiente |
| Configuración de usuario en JSON editable | Parcial: `~/.config/susej/settings.json` (colores, reloj); huecos del dock aún fijos |
| Multi-monitor: paneles solo en la pantalla con foco | Pendiente (hecho solo en el lanzador) |
| Instalador / ISO definitiva | Pendiente |
