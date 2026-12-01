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
