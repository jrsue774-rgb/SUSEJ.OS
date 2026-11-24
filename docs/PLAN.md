# Plan de ejecución — SUSEJ OS

## Spec de la edición WM (Wayland)
Hyprland + Waybar; **Wofi**, **Hyprpaper**, **Hyprlock**, **Hypridle**, **PipeWire**, **WirePlumber**, **Grim**, **Slurp**, portales Wayland; Firefox/Chromium, VSCodium, Neovim, VLC; stack web/BBDD, Docker/Podman, TUI y OpenCLI. No GNOME/KDE/XFCE.

## Estado y orden de trabajo
1. ✅ Identidad, esqueleto del repo, perfiles `releng` copiados y documentación inicial.
2. ✅ Identidad visual, `profiledef.sh`, menú de arranque, dotfiles y listas de paquetes actuales.
3. ✅ `build.sh`, ISO Wayland construida, verificada y entregada al anfitrión. ISO X11 **no construida**.
4. ✅ **Fase 0**: arranque de la ISO en `SUSEJ-Wayland-Test` con `noapic`. Sin él: panic `IO-APIC + timer`.
5. ✅ **Fase 2**: documentación alineada con la spec de arriba.
6. ✅ **Fase 1b**: `/root/.zprofile` lanza Hyprland sin `exec` (con renderizado software) y entrada aparte «SUSEJ (VirtualBox)» con `noapic`; la entrada por defecto sigue sin él. ISO sin reconstruir.
7. ✅ **Fase 3**: paquetes de la spec verificados con `pacman -Si` e integrados en `packages.x86_64` (178 paquetes, sin duplicados). `vscodium`/`opencli` no están en los repos: se usa `code` y `opencode`.
8. ✅ **Fase 4**: configs mínimas de Hyprland (Lua), Waybar, Wofi, Kitty, Mako, Hyprpaper, Hyprlock e Hypridle. `hyprland --verify-config` = `config ok`; rofi/swaybg/swaylock conservados pero ya no referenciados.
9. 🔄 **Fase 5**: añadir perfil `wm` a `dev-setup.sh` y probar con `--dry-run`.
10. ⏳ **Fase 6**: investigar Calamares (solo lectura).
11. ✅ **Fase 7**: ISO terminada el 2026-11-22 con `zstd`: `out/susej-2026.11.22-x86_64.iso`, 3.114.516.480 bytes, SHA-256 `ffa3828b…`. Verificada. Pendiente: entrega a Windows y prueba en VM.
12. ⏳ **Fase 8**: documentación final, blog Hugo y X11 (después de validar Wayland).
13. ⏳ Fase futura: hardware real con respaldo y medio de recuperación. Nunca instalar sobre el disco físico durante el desarrollo.
