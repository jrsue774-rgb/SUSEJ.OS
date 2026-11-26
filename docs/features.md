# Características

Este documento describe únicamente características comprobadas en el
repositorio o en la ISO. Cuando algo no está verificado se indica explícitamente.

## Escritorio

- Sesión Wayland con Hyprland 0.57.2.
- Inicio automático en `tty1` mediante `.zprofile`, sin gestor de pantalla.
- Renderizado por software (`llvmpipe`) para funcionar en VirtualBox sin 3D.
- Atajos propios con `SUPER` como modificador; `Super+Q` y `Super+Return`
  abren Kitty. `Super+Shift+D` abre Wofi y `Super+Shift+B` recupera Waybar.

## Interfaz gráfica

- Barra Quickshell/Sea Shell con:
  - logotipo «S» y texto «SUSEJ OS»;
  - espacios de trabajo configurables;
  - reloj, media, notificaciones y drops del sistema;
  - posición configurable con `edge`: `top`, `bottom`, `left` o `right`.
- Asistente de bienvenida de siete pasos para ajustar apariencia, fondo,
  barra, menús, aplicaciones predeterminadas e idioma.
- Centro de control con ajustes rápidos, sonido, red, pantallas, brillo,
  perfiles de energía y ventiladores.
- Lanzador con búsqueda de aplicaciones, comandos, archivos, procesos,
  portapapeles y acciones del sistema.
- Dashboard de monitorización.
- Paneles con scroll y límites de tamaño según la pantalla disponible.
- Escala automática de la interfaz según resolución, con referencia 1920×1080
  y límites 0.6–2.0. El usuario puede fijar un número en `appearance.json`.

## Personalización

- Color de acento violeta `#a855f7`, aplicado a todo el ramp de colores de
  `Tok.qml` sin alterar los colores semánticos de éxito/aviso/error.
- Efecto glass `frosted` (alfa 0.78) en barra, menús y notificaciones.
- Fuentes Material Symbols y Nerd Fonts Symbols instaladas.
- Opciones de forma de barra, estilo de espacios de trabajo, numeración y
  logotipo desde el asistente y los ajustes.
- Fondo de pantalla gestionado por `hyprpaper` y los scripts
  `sea-wallpaper-*`; `Super+Shift+W` cambia al siguiente.
- `appearance.json` admite valores en español y configuración por monitor.

## Aplicaciones

- Navegadores: Firefox y Chromium.
- Desarrollo: Visual Studio Code, Neovim, OpenCode, Git, base-devel.
- Terminal: Kitty y Zsh.
- Archivos: Thunar y Yazi.
- Multimedia: VLC, Cava.
- Monitorización: btop, Dashboard de Sea Shell.
- Contenedores: Docker y Podman.
- Stack web: nginx, PHP, MariaDB, PostgreSQL, phpMyAdmin.
- Ver tabla completa en `docs/applications.md`.

## Administración

- `pacman` como gestor de paquetes, con `reflector` para mirrors.
- Script `choose-mirror` heredado de Archiso.
- Script `Installation_guide` que abre la guía oficial de Arch.
- Servicio `susej-diag` que vuelca diagnósticos a la carpeta compartida.
- Servicio `susej-locale` que genera `es_ES.UTF-8` en el arranque.

## Herramientas

- `scripts/build.sh`: construcción reproducible de la ISO.
- `scripts/dev-setup.sh`: instalación de grupos de paquetes por perfil
  (`web`, `editors`, `services`, `full`) y selector de WM.
- `scripts/personaliza.py`: utilidad de personalización y cambio de fondo.
- `scripts/sync-ui.sh`: sincronización de la UI al perfil Archiso.
- Parche `ui-patch/` con `apply.sh`, `restore.sh` y `set-edge.sh`.

## Rendimiento

- Squashfs comprimido con zstd nivel 3.
- Renderizado por software explícito para entornos sin aceleración 3D.
- Fuentes Inter Variable preferidas sobre Inter.ttc para reducir memoria.
- Panels y launcher limitados al espacio disponible de pantalla.

## Seguridad

- Sin gestor de pantalla ni login automático fuera de `tty1` en el live.
- No se ha realizado una auditoría de seguridad formal.
- El código de `sea-github.py` puede leer tokens desde variables de entorno
  o `~/.config/sea-shell/github-token`; no hay tokens en el repositorio.
- SSH del live permite `PasswordAuthentication yes` según la configuración
  heredada de Archiso. Revisar antes de usar en red no confiable.

## Compatibilidad

- Arquitectura `x86_64`.
- Probada en VirtualBox con `noapic`.
- Sin instalador gráfico; se instala siguiendo la guía oficial de Arch.
- No se han realizado pruebas en hardware real documentadas en el repo.

## Estado de traducción

| Ámbito | Estado |
|---|---|
| Documentación de este repositorio | Español |
| Asistente de bienvenida | Español |
| Menú de energía y barra | Español |
| Pestañas del centro de control | Español |
| Ajustes rápidos, sonido y red | Español |
| Lanzador, menú global, dashboard | Español parcial |
| Resto de paneles y cadenas internas | Pendiente; quedan cientos de textos en inglés |
| Aplicaciones de terceros | No traducidas por este proyecto |

**No se afirma que SUSEJ OS esté completamente traducido.**
