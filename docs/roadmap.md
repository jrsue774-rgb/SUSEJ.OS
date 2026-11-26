# Hoja de ruta

Estado basado en `docs/PLAN.md`, `docs/DECISIONES.md` y `docs/CHANGELOG.md`.

## Completado

- ISO Wayland construida y arrancada en `SUSEJ-Wayland-Test` con `noapic`.
- Perfil Archiso `perfil-wayland`, 182 paquetes verificados.
- Squashfs con zstd nivel 3.
- Hyprland 0.57.2 con configuración Lua y atajos propios.
- Renderizado por software para VirtualBox.
- Interfaz Sea Shell integrada: barra, centro de control, lanzador, ajustes,
  dashboard, asistente y notificaciones.
- Identidad violeta `#a855f7`, glass y monograma S.
- Locale `es_ES.UTF-8` con servicio de generación en arranque.
- Escala automática según resolución y paneles con scroll.
- Traducción parcial al español del escritorio.
- Parche en caliente `ui-patch/` para probar sin reconstruir la ISO.

## En desarrollo

- Traducción del resto de cadenas visibles de Sea Shell.
- Documentación y presentación pública del repositorio.
- Validación de la interfaz responsiva en resoluciones pequeñas y grandes.

## Pendiente

- Reconstruir la ISO con los últimos cambios de interfaz (requiere autorización).
- Prueba completa en VM de la ISO actualizada.
- Publicación del repositorio en GitHub. Destino previsto:
  `https://github.com/jrsue774-rgb/SUSEJ.OS` (usuario `jrsue774-rgb`,
  repositorio `SUSEJ.OS`). No se ejecuta sin autorización explícita.
- Publicación de la ISO mediante GitHub Releases u otro alojamiento, si se decide.
  La ISO no se versiona por su tamaño (~3 GB).
- Edición X11 (`perfil-x11`) prevista en `build.sh` pero no construida ni probada.
- Instalador propio o guía de instalación específica de SUSEJ OS.
- Pruebas en hardware real con respaldo y medio de recuperación.
- Definir dominio `.io` y publicador definitivo (pendiente en `DECISIONES.md`).

## En revisión

- Coherencia de la paleta: los SVG históricos y `personaliza.py` aún usan cian
  `#00E5FF`, mientras la interfaz activa usa violeta `#a855f7`.
- Eslogan: `DECISIONES.md` registra «Ligero, tuyo y sin límites» y el asistente
  muestra «Simple, libre y muy tuyo.». Debe unificarse.
- `sea-github.py` lee tokens de GitHub en tiempo de ejecución. No hay credenciales
  en el repositorio, pero conviene revisar antes de publicar.

## Orden sugerido

1. Unificar eslogan y paleta en los recursos visuales.
2. Terminar la traducción pendiente.
3. Reconstruir y probar la ISO definitiva.
4. Publicar documentación y código.
5. Publicar la ISO fuera del repositorio, si se autoriza.
