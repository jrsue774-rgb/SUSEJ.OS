# Aplicaciones y herramientas

Lista basada en `profiles/perfil-wayland/packages.x86_64` y en los archivos de
configuración del repositorio. Solo se incluyen programas confirmados.

| Aplicación | Categoría | Función |
|---|---|---|
| Hyprland | Gestor de ventanas | Compositor Wayland; sesión principal |
| Quickshell | Shell de escritorio | Motor QML que dibuja barra, paneles y asistente |
| Sea Shell | Interfaz de usuario | Barra, centro de control, lanzador, ajustes, dashboard, notificaciones |
| Kitty | Terminal | Terminal por defecto (`Super+Q`, `Super+Return`) |
| Wofi | Lanzador | Selector de aplicaciones (`Super+Shift+D`) |
| Thunar | Explorador | Gestor de archivos gráfico |
| Hyprpaper | Fondo de pantalla | Fija la imagen de fondo en Wayland |
| Hyprlock | Bloqueo | Pantalla de bloqueo |
| Hypridle | Inactividad | Suspensión y apagado de pantalla por inactividad |
| Mako | Notificaciones | Servidor incluido pero desactivado; Sea Shell dibuja las suyas |
| Waybar | Barra alternativa | Desactivada; se puede recuperar con `Super+Shift+B` |
| PipeWire | Audio | Servidor de audio |
| WirePlumber | Audio | Gestor de sesiones de PipeWire |
| Firefox | Navegador | Navegación web |
| Chromium | Navegador | Navegación web (alternativa) |
| Visual Studio Code | Editor | Desarrollo y edición de código |
| Neovim | Editor | Editor de terminal |
| VLC | Reproductor | Audio y vídeo |
| btop | Monitorización | CPU, memoria, red y procesos en terminal |
| yazi | Explorador TUI | Gestor de archivos por terminal |
| lazygit | Git TUI | Interfaz de terminal para Git |
| lazydocker | Docker TUI | Interfaz de terminal para contenedores |
| Docker | Contenedores | Ejecución de contenedores |
| Podman | Contenedores | Alternativa sin daemon a Docker |
| nginx | Servidor web | Servidor HTTP |
| PHP / php-fpm | Lenguaje | Ejecución de aplicaciones web |
| MariaDB | Base de datos | Gestor de bases de datos |
| PostgreSQL | Base de datos | Gestor de bases de datos |
| phpMyAdmin | Administración Web | Interfaz web para MariaDB |
| OpenCode | Asistente | Herramienta de desarrollo en terminal |
| Grim | Capturas | Captura de pantalla en Wayland |
| Slurp | Capturas | Selección de región para `grim` |
| Cava | Visualizador | Espectro de audio en terminal |
| Matugen | Temas | Generación de paleta a partir del fondo |
| Reflector | Red | Actualización del mirrorlist de pacman |
| git | Control de versiones | Gestión del código fuente |
| base-devel | Compilación | Herramientas de construcción de paquetes |
| zsh | Terminal | Shell interactivo incluido |
| virtualbox-guest-utils-nox | Virtualización | Integración con VirtualBox (resolución, compartida) |

## Fuentes e iconos

| Componente | Función |
|---|---|
| ttf-material-symbols-variable | Iconos de la interfaz |
| ttf-nerd-fonts-symbols | Glifos de distro y símbolos de terminal |
| Adwaita Icon Theme | Iconos del sistema |
| Adwaita Cursors | Cursores del puntero |

## Notas

- Waybar y Mako están instalados pero **desactivados** en `hyprland.lua`.
- `rofi`, `swaybg` y `swaylock` fueron retirados del perfil por sustituirse por Wofi, Hyprpaper y Hyprlock.
- Algunas aplicaciones conservan textos en inglés en su interfaz. Véase `docs/features.md`, apartado «Estado de traducción».
