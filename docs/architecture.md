# Arquitectura del proyecto

## Visión general

SUSEJ OS es una distribución Live/Rescue basada en Arch Linux, construida con
Archiso. La ISO arranca en modo Wayland y lanza Hyprland directamente desde
`/root/.zprofile` en `tty1`, sin gestor de pantalla.

```
archiso / mkarchiso
        |
        +-- profiles/perfil-wayland/
        |      +-- profiledef.sh        metadatos y permisos de la ISO
        |      +-- packages.x86_64      182 paquetes
        |      +-- pacman.conf          configuración de repositorios
        |      +-- airootfs/            sistema de archivos inicial
        |             +-- root/.zprofile        inicio de Hyprland
        |             +-- root/.config/hypr/    configuración del WM
        |             +-- root/.config/quickshell/sea-shell/  interfaz
        |             +-- root/.config/sea-shell/appearance.json
        |             +-- etc/systemd/system/   servicios propios
        |             +-- usr/local/bin/        scripts de la ISO
        |
        +-- configs/wayland/           copias de configuración legibles
        +-- vendor/sea-shell/          fuente de la UI (MIT)
        +-- scripts/                   build y herramientas de desarrollo
        +-- docs/                      documentación
        +-- out/                       ISO generada (no versionada)
```

## Arranque

1. **Firmware/BIOS o UEFI**: SYSLINUX para BIOS y systemd-boot para UEFI.
   `grub` está instalado como paquete pero no figura en `bootmodes`.
2. **Kernel**: paquete `linux` de Arch (rolling). En la última build registrada
   aparece `linux 7.3.6.arch1-1`. No está congelado.
3. **Initramfs**: generado con `mkinitcpio` y hooks de `archiso`.
4. **Getty en tty1**: `getty@tty1.service.d/autologin.conf` entra como `root`
   sin contraseña.
5. **`.zprofile`**: si no hay `WAYLAND_DISPLAY` y la tty es `/dev/tty1`,
   exporta variables de render por software y ejecuta
   `/usr/bin/Hyprland --i-am-really-stupid`. No usa `exec`, de modo que si
   Hyprland falla queda la consola.
6. **Hyprland**: al iniciar lanza `hyprpaper`, `qs -c sea-shell` y `hypridle`.
   Waybar y Mako están comentados.

## Renderizado en máquinas virtuales

VirtualBox con SVGA sin 3D produce un panic `IO-APIC + timer doesn't work!`
si no se usa `noapic`. La ISO incluye una entrada «SUSEJ (VirtualBox)» con ese
parámetro. Además, `.zprofile` y `hyprland.lua` usan `llvmpipe`,
`LIBGL_ALWAYS_SOFTWARE=1`, `WLR_RENDERER_ALLOW_SOFTWARE=1` y
`WLR_NO_HARDWARE_CURSORS=1`.

## Interfaz de usuario

La UI es Sea Shell, un proyecto de MiyukiVigil bajo licencia MIT, escrito en
QML y ejecutado por Quickshell 0.3.2. Está en
`~/.config/quickshell/sea-shell/` dentro de la ISO.

Componentes principales:

- **Barra**: cluster izquierdo (logo S, «SUSEJ OS», espacios de trabajo),
  centro (media) y derecha (drops de sistema).
- **Centro de control**: ajustes rápidos, sonido, red, brillo, perfiles de
  energía, ventiladores, accesos a Panel y Ajustes.
- **Lanzador**: búsqueda de aplicaciones, comandos, archivos, procesos,
  portapapeles y acciones del sistema.
- **Panel de ajustes**: pestañas organizadas por categoría.
- **Asistente de bienvenida**: configuración inicial en siete pasos.
- **Dashboard**: monitorización del sistema.

La paleta se deriva de un único acento violeta `#a855f7` definido en `Tok.qml`.
El escalado es automático: `uiFor()` calcula `min(alto/1080, ancho/1920)`
con límites 0.6–2.0, salvo que `appearance.json` fije un número.

## Datos de sesión

`appearance.json` es el archivo de configuración de la UI. Claves leídas por
la shell: `accent`, `mode`, `scale`, `edge`, `radius`, `opacity`, `barOpaque`,
`glass`, `height`, `dock`, `wpDir`, `barLogo`, `barLogoPath`, entre otras.
El parche `ui-patch/set-edge.sh` cambia `edge` en caliente.

## Servicios propios

| Servicio | Función |
|---|---|
| `susej-diag.service` | Vuelca CMDline, `.zprofile`, `hyprland.log` y journal a la compartida |
| `susej-locale.service` | Ejecuta `locale-gen` antes de `getty@tty1` |
| `choose-mirror.service` | Ajusta el mirror de pacman desde la línea de comandos |
| `pacman-init.service` | Inicializa llaves de pacman en el live |
| `livecd-alsa-unmuter.service` | Habilita audio al arrancar |
| `livecd-talk.service` | Soporte de lectura por voz (accesibilidad) |

## Construcción

`scripts/build.sh` invoca `mkarchiso -v -o out profiles/perfil-wayland`.
El squashfs se comprime con `zstd -Xcompression-level 3 -b 1M`. La ISO se
escribe en `out/` con el nombre `susej-<version>-x86_64.iso`. `work/` se usa
como directorio temporal y no se versiona.

La UI se sincroniza con `sh scripts/sync-ui.sh`, que copia
`vendor/sea-shell/{ui,assets,scripts}` a
`profiles/perfil-wayland/airootfs/root/.config/quickshell/sea-shell/`.
