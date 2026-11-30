# Changelog

## [0.3.22] - 2026-11-30

Paso 1 del plan «dock y visual» (referencia: vídeo de escritorio minimalista; color base violeta se mantiene).
- `dock.json`: solo `kitty, firefox, thunar`.
- `packages.x86_64`: fuera `chromium`, `code`, `vlc` (181 paquetes). Cierre de dependencias: −58 paquetes, ~1,7 GiB instalados (electron42, plugins VLC…).
- Respaldos en `backups/20261130-paso1/`. Build limpio: ISO previa → `…iso.prev-20261129d`, `work/` → `work.bak6-20261130`. Log: `logs/build-20261130-paso1.log`.
- Paso 2, colores del fondo: `appearance.json` → `"matugen": true`, `"userAccent": "#a855f7"`. `matugen-accent.sh`: el restablecer vuelve a violeta (`#a855f7`/`#d8b4fe`) en vez de sea-cyan. Probado `matugen 4.2.0` (binario del paquete, sin instalar) con la misma llamada del script: violeta→`#d3bcfd`, verde→`#9cd49f`, azul→`#a6c8ff`; el script lee ese formato JSON.
- Paso 3, dock según resolución: `shell.qml` `dockIconAuto` = 3,4 % del alto lógico (768p→26, 1080p→37), mínimo 24, máximo `dockIcon` (ahora 40). `Dock.qml`: `pad` y `slot` proporcionales al icono.
- Paso 4, anclar apps: `Dock.qml` `IpcHandler` `dock` (`toggle <id>`, `list`) con aviso por notificación; `Launcher.qml` (Super+D): clic derecho sobre una app → anclar/quitar.
- Paso 5, reloj: `DesktopClock.qml` con Montserrat ExtraLight, espaciado 0,32 em, tamaño limitado al 7,8 % del ancho; fecha en mayúsculas espaciadas. `packages.x86_64` + `otf-montserrat` (extra, 5,6 MiB) → 182 paquetes.
- Copias `vendor/sea-shell` sincronizadas. `qmllint` sin errores de sintaxis. Respaldos en `backups/20261130-pasos2-5/`. **Sin probar en VM.**
- ISO: EXIT=0, `logs/build-20261130-pasos1-5.log`, 2,62 GB (antes 3,18 GB), SHA-256 `69a614b2b442a6b0c56308cd768756105994dec7be6f9e9303840ef604aeb926`. Verificados como root los 7 archivos en `work/x86_64/airootfs`. Copia: `D:\susej_compartido\susej-20261130-x86_64.iso`.
- Pendiente: paso 6 (fondos anime: el usuario no indicó ubicación).

## [0.3.21] - 2026-11-29

Diseño nuevo (el usuario delegó el estilo: «sorpréndeme»). Solo opciones de Sea Shell + archivos propios; nada copiado de otros proyectos.
- Barra superior en islas (`"barShape": "pills"`) y mínima: sin reloj ni batería; fuera también IA, GitHub, Totem, KDE Connect, actualizaciones, red, sistema, tiempo, portapapeles, cafeína, Bluetooth y reproductor. Quedan logo, espacios de trabajo, bandeja, notificaciones, centro de control, wifi, volumen y apagado.
- Dock abajo, centrado, siempre visible (`dock`, `dockMode: always`, icono 44, lupa y etiquetas). Nuevo `airootfs/root/.config/sea-shell/dock.json` con `kitty, firefox, chromium, thunar, code-oss, vlc` (ids comprobados contra los `.desktop` del build anterior). Así nunca está vacío (el dock se oculta sin iconos).
- Fondo persistente: `hyprland.lua` (ambas copias) arranca `sea-wallpaper-restore.sh` en lugar de `hyprpaper`; nuevo `airootfs/root/.config/sea-shell/wallpaper` → `susej-violeta-noche.png`. `config ok`. En el Live se pierde al reiniciar (RAM).
- `DesktopClock.qml` rediseñado: DÍA grande en mayúsculas, línea de acento, fecha «29 de noviembre de 2026», hora en cápsula de cristal; halo oscuro suave + sombra `MultiEffect` (`QtQuick.Effects`, en qt6-declarative). `shell.qml`: el centrado descuenta el dock.
- Respaldos en `backups/20261129-c2/`. Build limpio: ISO previa → `…iso.prev-20261129c`, `work/` → `work.bak5-20261129`. **Sin probar en VM; `qs` no está en esta máquina.**
- ISO: EXIT=0, `logs/build-20261129d.log`, SHA-256 `6c0cc01f4c4e0bafccd04fd46e6814c73a900da986c54f8b4bd28a28211b92fd`. Verificado en el SFS: `dock.json`, `wallpaper`, `appearance.json` (pills/dock/sin batería), `hyprland.lua` con restore, `DesktopClock.qml` MD5 idéntico. Copia: `D:\susej_compartido\susej-20261129d-x86_64.iso`.

## [0.3.20] - 2026-11-29

- Cambio 1/4: reloj quitado de la barra (horizontal y lateral) con `"wgClock": false` en `airootfs/root/.config/sea-shell/appearance.json`. Sin cambios de código. Efecto secundario: el calendario (se abría al pulsar el reloj) queda sin acceso desde la barra. Respaldo en `backups/20261129-c1/`.
- Build limpio: ISO previa → `out/…iso.prev-20261129b`, `work/` → `work.bak4-20261129`.
- ISO: EXIT=0, `logs/build-20261129c.log`, SHA-256 `c9dd9a964d9ce9ce1d91903a390b118f97c8e4c78e0fd5a8ab6858e8b41ba298`; `appearance.json` dentro del SFS con `"wgClock": false`. Copia: `D:\susej_compartido\susej-20261129c-x86_64.iso`. **Pendiente: prueba en VM.**

## [0.3.19] - 2026-11-29

- `packages.x86_64`: `virtualbox-guest-utils-nox` → `virtualbox-guest-utils` (trae `VBoxDRMClient`, ajuste automático de resolución en VirtualBox); añadidos `qt6-multimedia` (lo importa `WallpaperPicker.qml`) y `awww` (daemon de fondos preferido por `sea-wallpaper-apply.sh`). Verificados con `pacman -Si`. Respaldo: `packages.x86_64.20261129.bak`. (Duplicados previos `grim`/`slurp` sin tocar.)
- `hyprland.lua` (`configs/` y `airootfs/root`, idénticos): `Super+Shift+W` abre el selector de fondos (`sea-toggle.sh wallpaper`); `Super+Ctrl+W` = siguiente fondo. `Hyprland --verify-config` → `config ok`. Respaldos `*.20261129.bak`. La copia de `etc/skel` (antigua) no se tocó.
- 4 fondos propios provisionales en violeta (`assets/wallpapers/src/*.svg` → PNG 1920×1080 con `rsvg-convert`), copiados a `airootfs/root/Pictures/wallpapers/` (carpeta que lee Sea Shell).
- `PowerMenu.qml` (Super+Esc): `uiFor()` igual que `shell.qml`/`Tok.qml` (alto÷1080 y ancho÷1920, mín 0.6, máx 2.0) y `cfgScale` acepta `"auto"`; antes nunca bajaba de 1.0 y la tarjeta de 680 px se veía enorme en la VM.
- `shell.qml`: la columna de la barra lateral (`verticalBarLayout`) va dentro de un `Flickable` (`verticalBarFlick`) — si no cabe, hace scroll en vez de cortarse.
- Nuevo `DesktopClock.qml`: reloj grande (HH:mm) + fecha en español en el centro del fondo, capa Bottom, sin entrada (clics pasan). Instanciado en `shell.qml` antes del escritorio; `"desktopClock": true|false` en `appearance.json` (activado en el Live).
- `WallpaperStrip.qml`: panel de fondos que **baja desde arriba** bajo la barra (`fromTop`, `topInset`), textos en español, `toggle()`, y regenera `wallindex.tsv` al abrir (antes solo lo hacía el selector completo → tira vacía). IPC nuevo `wallpaper panel`.
- Atajos: `Super+Shift+W` panel de fondos · `Super+Alt+W` selector completo · `Super+Ctrl+W` siguiente. `config ok`.
- **No hecho**: scroll genérico en todos los paneles `Drop` (riesgo alto, ~20 paneles; con la escala auto el límite `effH` casi nunca actúa). `start-hyprland` tampoco se tocó.
- Validación: `qmlformat` OK en `PowerMenu.qml`, `DesktopClock.qml`, `WallpaperStrip.qml`; `shell.qml` no lo admite ni en su versión original. `sea-wallpaper-index.py` probado en HOME temporal con los 4 fondos. **`qs` no está en esta máquina: la shell no se ejecutó.** Respaldos en `backups/20261129/`. `sync-ui.sh` ejecutado (330 archivos).
- ISO reconstruida (build limpio; `work/` anterior → `work.bak3-20261129`): EXIT=0, `logs/build-20261129b.log`. `out/susej-2026.11.24-DIAGFIX2-x86_64.iso` — 3 181 559 808 bytes — SHA-256 `297a2d2a3dfd6ec25fbfbca40b2b47ac05faaa885f4a12a5d9100ebbcb1cb753`. Anterior: `…iso.prev-20261129`.
- Verificado dentro del SFS: `DesktopClock.qml`, 4 fondos en `root/Pictures/wallpapers/`, `usr/bin/awww`, `VBoxClient`, `VBoxDRMClient`, `QtMultimedia/qmldir`, atajo `wallpaper panel`; `shell.qml` con MD5 idéntico a `vendor/`. Sin `.bak` del proyecto. Copia para Windows: `D:\susej_compartido\susej-20261129b-x86_64.iso`. **Pendiente: prueba en VM.**

## [0.3.18] - 2026-11-29

- ISO reconstruida con todos los cambios del 26 nov (violeta fijo, traducciones, `susej-locale`, escala auto): `pkexec scripts/build.sh perfil-wayland`, EXIT=0, log en `logs/build-20261129.log`.
- `out/susej-2026.11.24-DIAGFIX2-x86_64.iso` — 3 172 564 992 bytes — SHA-256 `c108b3cd049f9e1509c4afe6f8bbded8644a97c8a19778f4f19f231545319a7c`.
- ISO anterior conservada como `out/susej-2026.11.24-DIAGFIX2-x86_64.iso.prev-20261125`.
- Verificado sin montar: `susej-locale.service` habilitado; `shell.qml` y `Launcher.qml` dentro del SFS con MD5 idéntico al perfil; «Apagar» en `SettingsPagePower.qml`. Los 3 `error:` del log son 404 de un mirror (`mirror.hnd.cl`) resueltos por otro mirror.
- `.zprofile` sin cambios (sigue `Hyprland --i-am-really-stupid`, no `start-hyprland`). **Pendiente: prueba en VM.**

## [0.3.17] - 2026-11-26

- Acento violeta fijo: `assets/logo.svg`, `shell.qml` (`cfgAccent` y `appearance.json` por defecto), `welcome.qml` (`curAccent`), y colores de reserva visibles en `BatteryRing`, `BarLogo`, `CachyLogo`, `AppearancePreview`, `Launcher`, `DesktopItem`, `ColorStudio`, `screenshot-editor` e `IndFilePreview` → `#a855f7`. **No se tocó** la paleta de opciones de `settings.qml` ni la de `welcome.qml:422`.
- D lote 1: menú de energía y barra al español (`SettingsPagePower.qml`, `AudioDrop.qml`, `BatteryDrop.qml`).
- Creado `scripts/sync-ui.sh` (sincroniza `vendor/sea-shell/{ui,assets,scripts}` → `airootfs/root/.config/quickshell/sea-shell/`, 329 archivos). Ejecutado.
- Parche en caliente en `/media/susej_compartido/ui-patch/`: `apply.sh` (copia SOLO los archivos modificados + `appearance.json` y reinicia) y `set-edge.sh top|bottom|left|right` (usa `python3`, paquete `python` confirmado en `packages.x86_64`; `jq` NO está en la ISO).
- Validación: `qmllint` sin errores en los 14 QML modificados. `qs` no está disponible en esta máquina, así que **no se cargó la shell de verdad**. Sin reconstruir ISO.

## [0.3.16] - 2026-11-25

- ISO reconstruida con español y textos de energía (`build_exit=0`) sobre el mismo nombre: `out/susej-2026.11.24-DIAGFIX2-x86_64.iso` — 3.158.835.200 bytes (~3,0 GB), SHA-256 `8e6e32e9ffa1affceadb3d98ce918fc7e81770205b231a7b823d5a1f6a477e95`.
- Primer intento fallido: `locales` no existe en los repos actuales (`error: target not found: locales`). Corregido: `locale-gen` ya viene en `glibc`, así que se quitó el paquete. Segundo intento abortado: el script `customize_airootfs.sh` hacía que `arch-chroot` dejara `/proc` montado dentro de `work/`; se eliminó el script y su entrada en `file_permissions`, se desmontó y se reconstruyó limpio.
- Verificado sin montar: `etc/locale.conf` con `LANG=es_ES.UTF-8` y categorías `LC_*`, `etc/locale.gen` con `es_ES.UTF-8 UTF-8`, `usr/lib/locale/locale-archive` presente y `LOCPATH=… locale -a` devuelve `es_ES.utf8`. Textos dentro del ISO: «Apagar», «Mantén pulsado para», «Bienvenida», «Idioma y región», «Menú de energía». `.zprofile` mantiene `llvmpipe` + `--i-am-really-stupid`.
- Sin `customize_airootfs.sh` dentro del ISO. `out/` sigue con una sola ISO.
- **No probado en VM todavía**: los clics de `Apagar`/`Reiniciar`/`Cerrar sesión` requieren mantener pulsado ~0,75 s por diseño; los textos ahora lo indican en español.

## [0.3.15] - 2026-11-25 (sin reconstruir ISO)

- España real en el arranque: `locale.conf` pasa de `C.UTF-8` a `LANG=es_ES.UTF-8` + categorías `LC_*`; nuevo `etc/locale.gen` con `es_ES.UTF-8 UTF-8`; añadido paquete `locales`; nuevo `root/customize_airootfs.sh` (contenido: `#!/usr/bin/env bash`, `set -euo pipefail`, `locale-gen`) que mkarchiso ejecuta en el chroot para generar el locale durante la build.
- Traducidos los textos visibles que faltaban: `PowerMenu.qml` (Bloquear, Suspender, Cerrar sesión, Reiniciar, Apagar, UEFI, Gran pantalla y descripciones), `LockSurface.qml` (Suspender/Reiniciar/Apagar), `Launcher.qml` (Menú de energía, Bloquear, Suspender, Reiniciar, Apagar, Cerrar sesión, Recargar Hyprland, Reiniciar barra + palabras clave en español), `welcome.qml` stepNames (Bienvenida, Apariencia, Fondo de pantalla, La barra, Menús, Apps por defecto, Todo listo), `ProfileCard.qml` (Bienvenido), `GlobalMenu.qml` (Bloquear pantalla, Menú de energía), `BigPictureScene.qml` (Energía, Suspender, Volver al escritorio, Cerrar sesión, Reiniciar, Apagar) y `SettingsPageLanguage.qml` (Idioma y región, Idioma del sistema, etc.).
- Sincronizados `vendor/sea-shell/ui` ↔ `airootfs/root/.config/quickshell/sea-shell` (8 archivos, hashes idénticos).
- Causa de «los botones no funcionan» identificada en `PowerMenu.qml`: `Cerrar sesión`, `Reiniciar` y `Apagar` son `hold:true` y se ejecutan solo si se mantiene pulsado ~750 ms (`onPressed` + `NumberAnimation`); un clic rápido llama a `press()` y luego a `release()`, que cancela la acción. `Bloquear` y `Suspender` sí actúan con un clic. Textos visibles restantes traducidos: «Mantén pulsado para …», «Suelta para cancelar», «Mantén pulsado para confirmar.», «Apagando a las …», «Apagar en», «Cancelar» y «←→ elegir · ⏎ aceptar · l s o r p · esc cerrar». **Pendiente de autorización para reconstruir la ISO**: los cambios aún no están en `out/`.

## [0.3.14] - 2026-11-25

- ISO reconstruida con todos los cambios de Etapas 2 y 3 y traducciones al español (`pkexec bash /home/carmen/Projects/susej/scripts/build.sh perfil-wayland`, `build_exit=0`). Resultado: `out/susej-2026.11.24-DIAGFIX2-x86_64.iso` — 3.158.835.200 bytes (~3,0 GB), etiqueta `SUSEJ_202611`. Verificado sin montar: `cfgScale: 0.8`, `accentRaw: "#a855f7"`, `text: "SUSEJ OS"`, textos en español (`Sonido`, `Pantallas`, `Apariencia`, `Un escritorio para Hyprland`, etc.), hashes idénticos vendor↔ISO. Sin errores de paquetes (14 `mkinitcpio` warnings de firmware, normales).

## [0.3.13] - 2026-11-24

- Traducción al español de más textos de ajustes (`settings.qml`): "cerrar" (3 botones), "Buscar", "cancelar", "Tu perfil" / "Cuenta local", "No hay resultados para", "Nuevo atajo de teclado", "Descripción", "Ej. Iniciar Firefox", "Acción / comando", "Comando", "Acción (solo lectura)". Sincronizado a `airootfs/root/.config/quickshell/sea-shell/settings.qml` (hashes idénticos vendor↔airootfs). Sin reconstruir ISO.

## [0.3.12] - 2026-11-24

- Traducción al español de textos del centro de control (`settings.qml`): pestañas (ya en 0.3.11), botón "cerrar", placeholder "Buscar", botón "cancelar", perfil "Tu perfil" / "Cuenta local", y búsqueda "No hay resultados para". Sincronizado a `airootfs/root/.config/quickshell/sea-shell/settings.qml` (hashes idénticos vendor↔airootfs). Sin reconstruir ISO.

## [0.3.11] - 2026-11-24

- Traducción al español de las pestañas del centro de control (`settings.qml` `tabMeta`): Sonido, Pantallas, Red, Clima, Apariencia, Acciones rápidas, Batería y energía, Teclado, General, Bluetooth, Bloqueo de pantalla, Calendario, Widgets de la barra, Perfiles de tema, Vínculo telefónico, Ratón y panel táctil, Escritorio y dock, Reglas de ventana, Tiempo de pantalla, Almacenamiento, Barra de menú, Fondo de pantalla, Apps y calendario, Tu perfil, Notificaciones, Juegos, Accesibilidad, Privacidad y seguridad, Acerca de, Actualización de software, Elementos de inicio y arranque, Fecha y hora, Idioma y región, Copia de seguridad y restauración, Comprobación de estado, Efectos de ventana. Sincronizado a `airootfs/root/.config/quickshell/sea-shell/settings.qml` (hashes idénticos vendor↔airootfs). Sin reconstruir ISO.

## [0.3.10] - 2026-11-24

- Traducción al español del asistente de bienvenida (`welcome.qml`): pasos 0-6, footer y hints (`Un escritorio para Hyprland`, `Apariencia`, `Color de acento`, `Fondo de pantalla`, `Forma de la barra`, `Espacios de trabajo`, `Logotipo`, `Barra de menú`, `Aplicaciones`, `Qué aplicación abre qué`, `Todo listo`, atajos, etc.). Sincronizado a `airootfs/root/.config/quickshell/sea-shell/welcome.qml` (hashes idénticos vendor↔airootfs). Sin reconstruir ISO.

## [0.3.9] - 2026-11-24

- Ajuste de escala para laptops 1080p: `shell.qml` `cfgScale` de `0` (auto/1×) a `0.8` (80%). En pantallas 1920×1080 la UI se veía muy grande al 1×; ahora por defecto se reduce un 20 %. El usuario puede sobrescribirlo en `~/.config/sea-shell/appearance.json` con `"scale": <valor>`. Sincronizado a `airootfs/root/.config/quickshell/sea-shell/shell.qml` (hashes idénticos vendor↔airootfs). Sin reconstruir ISO.

## [0.3.8] - 2026-11-24

- ISO reconstruida con los cambios de Etapa 3 (`pkexec bash /home/carmen/Projects/susej/scripts/build.sh perfil-wayland`, `build_exit=0`). Resultado: `out/susej-2026.11.24-DIAGFIX2-x86_64.iso` — 3.181.559.808 bytes (~3,0 GB), etiqueta `SUSEJ_202611`, SHA-256 `3256166e051dbf084e95e5cc263766aa30d1496818538c99a94488d84708b52f`. Espacio libre: 73 G.
- Verificado sin montar: `Tok.qml` con `accentRaw: "#a855f7"` y `shell.qml` con `text: "SUSEJ OS"`, hashes idénticos vendor↔ISO. Sin errores de paquetes (14 `mkinitcpio` warnings de firmware, normales).
- Limpieza autorizada: borrada la ISO previa `out/susej-2026.11.23-diag-x86_64.iso`; en `out/` queda una sola ISO.

## [0.3.7] - 2026-11-24

- Etapa 3: identidad visual violeta/púrpura. `Tok.qml`: `accentRaw` de `#63c7dd` (cian) a `#a855f7` (violet); todo el ramp — `accent`, `bg`, `surface`, `raised`, `ink`, `rule`, `glassFill` — se deriva del nuevo hue, sin tocar semántica `ok`/`warn`/`crit`. `shell.qml`: agregado `Text` "SUSEJ OS" (`lid: lgSusej`) al cluster izquierdo de la barra, color `Tok.accent` (neón púrpura), `Tok.sans`, peso DemiBold. Sincronizado a `airootfs/root/.config/quickshell/sea-shell/` (329 archivos, hashes idénticos vendor↔airootfs). Glass ya estaba en `frosted` (alpha 0.78) y se mantiene. Sin reconstruir ISO.

## [0.3.6] - 2026-11-24

- Corregido el fallo real del DIAGFIX: `hyprland.lua` tenía `kms_swrast` en las 3 copias (`configs/`, `airootfs/root`, `airootfs/etc/skel`); ahora `llvmpipe` en todas. `.zprofile` usa `llvmpipe` de forma coherente y `/usr/bin/Hyprland --i-am-really-stupid`. Config validada con `hyprland --verify-config` → `config ok`.
- Causa de la lentitud de la build detectada y corregida: quedó un `proc` montado en `work/x86_64/airootfs/proc` de una sesión anterior; `mksquashfs` recorría `/proc` del host (3% en 20 min). Build abortada con `SIGTERM`, `proc` desmontado con `pkexec`, `work/` borrado y reconstruido limpio.
- ISO final: `out/susej-2026.11.24-DIAGFIX2-x86_64.iso` — 3.181.559.808 bytes (~3,0 GB), `build_exit=0`, etiqueta `SUSEJ_202611`, publicador `SUSEJ OS`, app `SUSEJ OS LIVE/RESCUE DVD`, SHA-256 `3256166e051dbf084e95e5cc263766aa30d1496818538c99a94488d84708b52f`.
- Verificación sin montar: `xorriso -extract /susej/x86_64/airootfs.sfs` + `unsquashfs -cat/-ll` → `.zprofile` con `llvmpipe` y `--i-am-really-stupid`, `hyprland.lua` con MD5 `4944b54f…` idéntico a `configs/wayland/hypr/hyprland.lua`, `usr/bin/qs` presente y `root/.config/quickshell/sea-shell/` con **329 archivos + 2 subdirectorios** (`input-prompts/`, `sounds/`): **331 entradas hijas / 332 contando la carpeta raíz**. Sin `proc` dentro del SFS.
- Limpieza autorizada: borrados `out/susej-2026.11.23-diag-x86_64.iso` (la que fallaba), `work/` y el directorio temporal de verificación. En `out/` queda **una sola ISO**. Espacio libre: 74 G.
- Pendiente: arrancar esta ISO en `SUSEJ-Wayland-Test` con entrada «SUSEJ OS Live (x86_64, BIOS)» y `noapic`; **no afirmar que el escritorio funciona hasta probarlo en la VM**.

## [0.3.5] - 2026-11-24

- ISO reconstruida con `pkexec bash /home/carmen/Projects/susej/scripts/build.sh perfil-wayland` (`build_exit=0`). Primer intento abortado por el timeout del harness (`SIGPIPE` al cerrar `tee`), relanzado con salida directa a `/tmp/opencode/build-iso2.log` y prompts respondidos con el valor por defecto. **No había ISO previa en el repo**, así que no hubo nada que renombrar ni borrar.
- Resultado: `out/susej-2026.11.23-diag-x86_64.iso` — 3.181.559.808 bytes (~3,0 GB). Espacio libre tras el build: 73 G.
- Verificado sin montar (solo `xorriso -osirrox on -extract /susej/x86_64/airootfs.sfs` + `unsquashfs -l/-cat`): `usr/bin/qs`, `var/lib/pacman/local/quickshell-0.3.2-1`, `root/.config/quickshell/sea-shell/` con **329 archivos** (incluye `LICENSE`, `README.md`, `shell.qml` y `sea-wallpaper-cycle.sh`), y `root/.config/hypr/hyprland.lua` con el mismo SHA-256 que `configs/wayland/hypr/hyprland.lua` (`cc0f1dd8…`).
- Warnings del log: 14 `==> WARNING: Possibly missing firmware` de `mkinitcpio` (comunes en initramfs) y 180 `up to date -- reinstalling` de pacman por reutilizar `work/`. **Sin errores de paquetes**.
- Sincronizada la copia de `hyprland.lua` dentro de `airootfs` con la de `configs/` (hashes idénticos, `hyprland --verify-config` → `config ok`). Sigue sin aplicarse el respaldo `QT_QUICK_BACKEND=software`.

## [0.3.4] - 2026-11-24

- Etapa 2 aplicada: `packages.x86_64` incorpora `quickshell`, `matugen`, `ttf-material-symbols-variable`, `ttf-nerd-fonts-symbols`, `grim`, `slurp` y `cava` (los 7 verificados en `extra`; **sin** `swww` ni `python-syncedlyrics`). La UI quedó en `airootfs/root/.config/quickshell/sea-shell/` (329 archivos, planos, con scripts `.sh`/`.py` ejecutables); `profiledef.sh` **sin cambios** porque `mkarchiso` ya copia `airootfs/`.
- `hyprland.lua`: arranca `qs -c sea-shell &`; Waybar y Mako **comentados** (no borrados) con nota de reactivación; hyprpaper se mantiene; atajos: `Super+D/A/N/W/M/V/Escape`, `Super+Shift+S/W` y `Super+Shift+D` (Wofi). Emergencia `Super+Shift+B` lanza Waybar. `Super+Q` y `Super+Return` intactos.
- `wallpaper next`: `sea-wallpaper-cycle.sh` → `sea-wallpaper-set.sh` → `sea-wallpaper-apply.sh`. Prefiere `swww`/`awww`, pero **no están incluidos**; con hyprpaper instalado usa la rama de fallback (`hyprctl hyprpaper preload/wallpaper`), así que funciona. Sin dependencia AUR nueva.
- Verificado: no hay colisiones de nombres al aplanar `ui/`+`assets/`+`scripts/`; los QML no referencian rutas `assets/` (solo un comentario), y resuelven los scripts con `Qt.resolvedUrl("...")` desde la raíz plana.
- **Nota de respaldo (NO aplicado):** si la shell sale negra o lenta en la VM, probar `env QT_QUICK_BACKEND=software qs -c sea-shell`.
- Sin reconstruir ISO.

## [0.3.3] - 2026-11-24

- Commit inicial `0d8267c` «SUSEJ base antes de Sea Shell» y rama nueva `sea-shell-ui`. Identidad git local configurada como `SUSEJ <susej@localhost>`.
- Etapa 1: creado `vendor/sea-shell/` con la UI de Sea Shell sin cambios de diseño: `ui/` (165 archivos: 157 QML, 6 SVG, 2 JS), `assets/` (74) y `scripts/` (88 referenciados por la UI, auditados; 29 mencionan `rm`/`sudo`/`pacman` sobre todo para limpieza de PID/temp o mensajes, **ninguno ejecutado**). Incluidos `LICENSE` (MIT, MiyukiVigil) y `README.md` con el crédito «Interfaz basada en Sea Shell de MiyukiVigil» y su enlace. No se copió la lista B (atajos, `hypr/`, `kitty/`, `starship/`, `fontconfig/`, `fastfetch/`, `native/`, `legacy/`, instaladores).
- Verificado por SHA-256 que `.zprofile`, ambos `hyprland.lua`, Waybar, `packages.x86_64`, `profiledef.sh`, `build.sh`, `dev-setup.sh` y `personaliza.py` no cambiaron. Sin tocar la ISO ni reconstruir.

## [0.3.2] - 2026-11-24

- Revertido todo el trabajo de Sea Shell (fases 1-3): eliminados `vendor/sea-shell/`, la UI copiada al perfil, `appearance.json`, `susej-seashell.service`, su symlink y los 4 paquetes añadidos. `packages.x86_64` vuelve a su estado anterior (verificado por SHA-256). Sin reconstruir ISO; FIXED5 y `SUSEJ-Wayland-Test` intactos.

## [0.2.9] - 2026-11-24

- Eliminado, con confirmación explícita, el respaldo `out.root-20261122/susej-2026.11.19-x86_64.iso.respaldo-20261121` (1,6 G); la carpeta queda vacía y se conserva. Espacio libre total en la VM `arch`: 85 G. FIXED5, la VM `SUSEJ-Wayland-Test`, `.zprofile`, `configs/wayland/` y el resto de rutas protegidas siguen intactos. Los VDI en Windows los gestiona el usuario.

## [0.2.8] - 2026-11-24

- Limpieza de la VM `arch` (uso exclusivo: construir/personalizar SUSEJ OS). Borrados `scripts/__pycache__`, los 4 logs `docs/build-*.log`, `logs/dev-setup.log`, `docs/backups/`, `profiles/perfil-x11/`, `configs/x11/`, las carpetas vacías `airootfs/`, `tests/` y `assets/icons/`, y las cachés de `~/.cache` (~825 MB), excepto `opencode` por estar en uso. No se borraron `.npm`, `.cache/pip`, `draw.io-updater` ni `bluestacks-services-updater`: no existen. `/tmp` intacto por sockets activos.
- Intactos: ISO FIXED5, VM `SUSEJ-Wayland-Test`, `/root/.zprofile`, `configs/wayland/`, `profiles/perfil-wayland/`, `scripts/`, `assets/`, `docs/`, `.git/`, `/opt/brave-bin`, `/media/susej_compartido` y el respaldo del ISO del 19. Sin cambios de configuración ni reinicios.

## [0.2.7] - 2026-11-24

- ISO de diagnóstico `out/susej-2026.11.23-diag-x86_64.iso` (SHA-256 `36b5600fdd1f020cdad290d252899baeb537aed3c575d0c644e485afeb1db848`), entregada a la compartida con hash idéntico. Añade `susej-diag.service` que monta vboxsf y escribe `/media/susej_compartido/susej-diag.txt` con `/proc/cmdline`, `.zprofile`, `/tmp/hyprland.log` y warnings del journal 15 s después del arranque. `.zprofile` usa `tee` para guardar la salida de Hyprland. Work anterior renombrado a `work.pre-diag-20261123`.

## [0.2.6] - 2026-11-23

- Arreglo del arranque de Hyprland: las variables de renderizado se movieron de `hyprland.lua` a `root/.zprofile`, antes de lanzar `/usr/bin/Hyprland`: `XDG_RUNTIME_DIR`, `MESA_LOADER_DRIVER_OVERRIDE=kms_swrast`, `LIBGL_ALWAYS_SOFTWARE=1`, `WLR_RENDERER_ALLOW_SOFTWARE=1`, `WLR_NO_HARDWARE_CURSORS=1`. Se quitaron bytes nulos del archivo.
- Work anterior renombrado a `work.pre-zprofile-20261123` para evitar markers obsoletos. Reconstruida la ISO: `out/susej-2026.11.23-x86_64.iso`, SHA-256 `0564cb89c3279fb64cd9274aa0a9a851cd69ee3267e0ea7c685dba84be76bde9`. RC=0, log `docs/build-20261123.log`. ISO del 22 conservada.
- Verificado dentro del squashfs que `.zprofile` contiene las variables nuevas. Avisos solo de firmware opcional de mkinitcpio.
- ISO del 23 entregada a Windows en `/media/susej_compartido/susej-2026.11.23-x86_64.iso` con `cat` (vboxsf rechaza `cp`). Hash idéntico en origen y destino: `0564cb89…`. ISOs del 19 y 22 intactas.

## [0.2.5] - 2026-11-23

- Compartida `susej_compartido` montada en `/media/susej_compartido` por el usuario.
- ISO nueva entregada a Windows: `/media/susej_compartido/susej-2026.11.22-x86_64.iso`, 3,0 G. `cp --no-clobber` falló en vboxsf (`Enlace cruzado entre dispositivos no permitido`, 626 M parciales); se completó con `cat`. SHA-256 idéntico en origen y destino: `ffa3828bdf4c7194f93b71fcd4d0237572b3240185805efc801432a2172041a4`. ISO vieja intacta.

## [0.2.4] - 2026-11-22

- **ISO Wayland terminada**: `out/susej-2026.11.22-x86_64.iso` (3.114.516.480 bytes). `file`: ISO 9660, DOS/MBR boot sector, etiqueta `SUSEJ_202611`, bootable. SHA-256 `ffa3828bdf4c7194f93b71fcd4d0237572b3240185805efc801432a2172041a4`.
- Build con `zstd -Xcompression-level 3`, RC=0, log `docs/build-20261122-user.log`. `pkexec` falló por falta de agente polkit (RC=127); se construyó como usuario y los archivos dentro del squashfs quedan `root/root`.
- Verificado dentro del ISO: `.zprofile`, `hyprland.lua`, entrada UEFI/BIOS «SUSEJ (VirtualBox)» con `noapic`, y `airootfs.sha512` coincide.
- Avisos no críticos: caché pacman en `/tmp`, permisos de `dev/`, `.pacnew` de passwd/shadow/resolv.conf y firmware opcional de mkinitcpio. Sin errores `mkarchiso`.
- Respaldos: ISO vieja en `out.root-20261122/`, work viejo en `work.root-20261122/`.

## [0.2.3] - 2026-11-22

- Creado `docs/CONTEXTO_IA.md`: documento autocontenido con objetivo, herramientas, entorno, decisiones, fases hechas, estado exacto del build, comandos y pendientes para que otra IA entre en contexto. `docs/HANDOFF.md` ahora apunta a él.
- Auditoría completa de solo lectura: configs sincronizadas en `skel` y `root/.config`, Hyprland Lua válido, respaldos intactos. Corregido `AGENTS.md`, `PLAN.md` y `HANDOFF.md`: la build ya estaba autorizada y solo falta squashfs + ISO.
- El usuario eligió **zstd**: `profiledef.sh` pasa a `('-comp' 'zstd' '-Xcompression-level' '3' '-b' '1M')`, validado con `mksquashfs -help-comp zstd`.
- Build minimalista: eliminados `rofi`, `swaybg`, `swaylock` de `packages.x86_64` y sus configs activas junto con el `hyprland.conf` antiguo. Quedan en `docs/backups/wayland-configs-20261121/`.

## [0.2.2] - 2026-11-21

- Fase 0 verificada: la ISO Wayland arrancó en `SUSEJ-Wayland-Test` con `noapic`; sin él aparece el panic `IO-APIC + timer`. Llega a tty1 con login root automático y banner SUSEJ OS.
- Anotado en `AGENTS.md`: **noapic necesario en VirtualBox**.
- Auditoría de solo lectura: no hay `.zprofile`, `.bash_profile`, servicio de WM ni display manager en el perfil Wayland; por eso no inicia el escritorio solo. Sin cambios en configs ni en la ISO.
- Actualizados `PLAN.md`, `DECISIONES.md` y `HANDOFF.md` con la spec WM (Hyprland, Wofi, Hyprpaper, Hyprlock, Hypridle, PipeWire/WirePlumber, Grim, Slurp, portales, apps y stack de desarrollo).
- Confirmado en `mkarchiso 92-1`: existen `kernel_params_x86_64` y el marcador `%KERNEL_PARAMS%`; aun así, `noapic` **no** se puso global.
- Creado `profiles/perfil-wayland/airootfs/root/.zprofile`: lanza Hyprland en tty1 sin `exec`, con `WLR_RENDERER_ALLOW_SOFTWARE=1` y `WLR_NO_HARDWARE_CURSORS=1`.
- Creada la entrada UEFI «SUSEJ (VirtualBox)» con `noapic` (`efiboot/loader/entries/04-susej-virtualbox-linux.conf`) y equivalentes en Syslinux/GRUB. La entrada por defecto sigue sin `noapic`. Respaldos en `docs/backups/perfil-wayland-autostart-20261121/`.
- Fase 3: verificados todos los paquetes de la spec con `pacman -Si` y ampliado `packages.x86_64` a 178 paquetes. `vscodium` y `opencli` no existen en repos oficiales: se usan `code` (VS Code OSS) y `opencode`. Sin reconstruir la ISO.
- Fase 4: descubierto que Hyprland 0.57.2 lee `~/.config/hypr/hyprland.lua` (sintaxis Lua), no `hyprland.conf`. Creada config mínima en Lua con Super+Enter (Kitty) y Super+D (Wofi), autostart de Hyprpaper/Waybar/Mako/Hypridle; `hyprland --verify-config` devuelve `config ok`.
- Creadas configs mínimas de Waybar, Kitty, Mako, Wofi, Hyprpaper, Hyprlock e Hypridle; sincronizadas entre `configs/wayland/` y el `skel` del perfil. `hyprland.conf`, `rofi/config.rasi` y `swaylock/config` se conservan sin borrar. Respaldos en `docs/backups/wayland-configs-20261121/`. ISO sin reconstruir.

## [0.2.1] - 2026-11-19

- Aplicado el menú de arranque «SUSEJ OS Live» a `perfil-x11` (7 archivos en `efiboot/`, `grub/` y `syslinux/`), copiando las versiones ya usadas en Wayland y conservando los identificadores internos `archlinux`.
- Creados los respaldos de los originales en `docs/backups/perfil-x11-boot/`; verificados contra `/usr/share/archiso/configs/releng` y comparados con `perfil-wayland` (idénticos).
- Actualizado `docs/HANDOFF.md` con el punto exacto de detención. La ISO X11 **no** se ha construido: requiere autorización y debe esperar a que termine la build Wayland.

## [0.2.0] - 2026-11-19

- Creada la identidad visual: monograma S prismático SVG/PNG, insignia, ASCII y fondo de bienvenida.
- Actualizado `motd` en ambos perfiles con el eslogan.
- Personalizados `profiledef.sh` de ambos perfiles con marca SUSEJ OS.
- Registradas las decisiones de nombre, eslogan, paleta y logotipo.
- Agregadas las listas de paquetes por edición.
- Corregido el paquete `i3` a `i3-wm` tras verificar que en los repos actuales el WM se llama así.
- Creadas las configuraciones del usuario live para ambas ediciones (Hyprland/Waybar/Rofi/Kitty/Mako/Swaylock e i3/Polybar/Picom/Alacritty/Feh).
- Copiado el fondo de bienvenida a `usr/share/backgrounds` en ambos perfiles y verificados los paquetes con `pacman -Si`.
- Creado `scripts/personaliza.py` con módulos `--wallpaper`, `--info` y `--gui`; probados `--info` y validación de errores. `--wallpaper` reporta correctamente la ausencia de `swaybg` en el equipo de desarrollo.
- Creado `scripts/dev-setup.sh` con perfiles `web|editors|services|full`, selector `--wm hyprland|i3`, detección de Arch, logs y modo `--dry-run`. Probado con `bash -n` y simulaciones.
- Creado `scripts/build.sh` para construir ISOs con `mkarchiso`. Validado con `bash -n` y rechazo de perfiles inválidos.
- Verificado que el entorno de desarrollo ya es una invitada de VirtualBox sin VT-x; se descartó instalar VirtualBox dentro y se ajustó el plan para probar las ISOs en el anfitrión.
- Preparación de la ISO Wayland: verificados espacio (87 GiB libres), RAM (4,5 GiB disponibles), perfil completo y todos sus paquetes en los repositorios; corregido `build.sh` para fijar el directorio de trabajo al proyecto; actualizado el menú de arranque a «SUSEJ OS Live» con respaldos en `docs/backups/perfil-wayland-boot/`.
- **ISO Wayland construida y verificada**: `out/susej-2026.11.19-x86_64.iso` (1.629.126.656 bytes ≈ 1,6 GiB), ISO 9660 arrancable, etiqueta `SUSEJ_202611`, SHA-256 `8d74b9fc22a445b8a64a858a002a5e9031bae731b8e99a7f92549cc21832cebf`. No se construyó la edición X11; el usuario quiere probar Wayland primero.
- Entrega de la ISO Wayland al anfitrión Windows completada: compartida `susej_compartido` montada en `/media/susej_compartido` y copia en `/media/susej_compartido/susej-2026.11.19-x86_64.iso` con `cp --no-clobber` (destino estaba vacío, nada sobrescrito). Verificado: 1.629.126.656 bytes y SHA-256 `8d74b9fc22a445b8a64a858a002a5e9031bae731b8e99a7f92549cc21832cebf` idénticos en original y copia. La ISO original permanece intacta en `out/`. Los nombres `susej-iso` y `SUSEJ-ISO` probados antes fallaron con `error -2` del anfitrión; el nombre correcto es `susej_compartido`.

## [0.1.0] - 2026-11-18

- Creada la estructura inicial del repositorio `susej`.
- Inicializado el repositorio Git.
- Copiado el perfil oficial `releng` a `profiles/perfil-wayland` y `profiles/perfil-x11`.
- Creada la documentación inicial: README, AGENTS, PLAN, CHANGELOG y DECISIONES.
