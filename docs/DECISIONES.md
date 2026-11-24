# Decisiones del proyecto

| Fecha | Decisión | Motivo |
|---|---|---|
| 2026-11-18 | Nombre de la distribución: **susej** | Elegido por el usuario. |
| 2026-11-18 | Perfil base de Archiso: **releng** | Elegido por el usuario; perfil completo con BIOS/UEFI. |
| 2026-11-18 | No modificar `/usr/share/archiso` | Los perfiles se copian al repositorio. |
| 2026-11-19 | Nombre provisional de marca: **SUSEJ OS** | Elegido por el usuario. |
| 2026-11-19 | Eslogan: **Ligero, tuyo y sin límites** | Elegido por el usuario; se corrigió ortografía del original. |
| 2026-11-19 | Paleta: acento `#00E5FF`, secundario `#3B82F6`, fondo `#0B0F19`, superficie `#131927` | Elegida por el usuario. |
| 2026-11-19 | Logotipo: monograma **S** prismático rotado 30°, inspirado en Arch Linux | Concepto del usuario; se mejoró con degradado y versión insignia. |
| 2026-11-19 | No instalar VirtualBox dentro de la VM de desarrollo | El sistema ya es una invitada de VirtualBox y no expone VT-x (`vmx` ausente); las ISOs se probarán en el VirtualBox del anfitrión. |
| 2026-11-21 | **Fase 0 OK**: la ISO Wayland arranca en `SUSEJ-Wayland-Test` con `noapic` | Sin él, kernel panic `IO-APIC + timer doesn't work!` en VirtualBox. |
| 2026-11-21 | Priorizar la edición Wayland/Hyprland; X11 queda para después | El usuario validó primero esta edición. |
| 2026-11-21 | Spec WM ampliada: Wofi, Hyprpaper, Hyprlock, Hypridle, PipeWire, WirePlumber, Grim, Slurp, portales Wayland, Firefox/Chromium, VSCodium, Neovim, VLC, stack web/BBDD, Docker/Podman, TUI y OpenCLI | Elegida por el usuario; paquetes verificados en Fase 3. |
| 2026-11-21 | `noapic` solo en una entrada aparte «SUSEJ (VirtualBox)»; la entrada por defecto queda limpia | El usuario no quiere el workaround en todos los arranques. |
| 2026-11-21 | Hyprland se lanza desde `/root/.zprofile` **sin `exec`**, con renderizado software | Si Hyprland falla, queda la consola; VirtualBox no tiene aceleración 3D fiable. |
| 2026-11-21 | `code` sustituye a VSCodium y `opencode` a «OpenCLI» | `vscodium` y `opencli` no están en los repos oficiales de Arch; sí están `code` y `opencode`. |
| 2026-11-21 | Hyprland usa `~/.config/hypr/hyprland.lua` (Lua) en la versión 0.57.2 | El archivo `.conf` antiguo se conserva, pero Hyprland ya no lo lee por defecto. |
| 2026-11-21 | Configs mínimas sin adornos en Fase 4; estética se deja para después | El usuario pidió primero arranque funcional con Super+Enter y Super+D. |
| 2026-11-22 | Comprimir el squashfs con **zstd** nivel 3 en vez de xz | El usuario priorizó build estable y minimalista; xz superaba el tiempo antes de los reinicios del servidor. |
| 2026-11-22 | Eliminar restos heredados: `rofi`, `swaybg`, `swaylock` y `hyprland.conf` | Ya están sustituidos por Wofi, Hyprpaper, Hyprlock y `hyprland.lua`; copias en backups. |

Pendiente de decisión del usuario: dominio `.io` para la marca y publicador definitivo con URL.
