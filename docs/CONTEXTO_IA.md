# CONTEXTO COMPLETO PARA OTRA IA — SUSEJ OS

> Documento autocontenido. Fecha: 2026-11-22.
> Si solo lees un archivo, lee este. Es la fuente de verdad del estado actual.
> No ejecutar nada destructivo sin autorización del usuario.

---

## 1. QUÉ SE QUIERE LOGRAR

Construir una distro propia basada en **Arch Linux**, reproducible con **Archiso**, edición **WM/Wayland con Hyprland**, con:

- Identidad visual propia (SUSEJ OS).
- ISO Live arrancable e instalable en VirtualBox.
- Dotfiles mínimos y funcionales.
- Stack de desarrollo completo.
- Instalador Calamares al final.
- Edición X11 (i3) **después** de validar Wayland.
- Documentación final.

**Spec WM confirmada por el usuario:** Hyprland + Waybar; Wofi, Hyprpaper, Hyprlock, Hypridle, PipeWire, WirePlumber, Grim, Slurp, portales Wayland; Firefox/Chromium, VSCodium/VS Code, Neovim, VLC; stack web/BBDD, Docker/Podman, TUI y OpenCLI. No GNOME/KDE/XFCE.

---

## 2. REGLAS DE TRABAJO (OBLIGATORIAS)

- Hablar **español**, respuestas **cortas y directas**.
- **Una fase a la vez**. Antes de cada fase: qué se hace, comandos exactos y dónde.
- Verificar antes de avanzar. **No afirmar que algo funciona sin probarlo**.
- **No borrar, reinstalar, formatear ni tocar particiones/disco físico** sin revisar y autorizar.
- **No sobrescribir archivos existentes** sin respaldo. Usar `cp --no-clobber` o renombrar como respaldo.
- **No ejecutar scripts sin mostrar su contenido**.
- **No reconstruir la ISO ni crear VMs** sin autorización explícita.
- Omarchy solo como referencia, **no copiar**.
- Para root: `pkexec` y el usuario aprueba polkit. `sudo -n` **falla**.
- Al terminar cada tarea, actualizar `docs/CHANGELOG.md`.
- Decisiones de nombre, identidad visual y estilo: las toma el usuario.
- Marca oficial: **SUSEJ OS** (hubo un mensaje con «SUSEC OS», no confirmado).
- Edición X11 **no autorizada** todavía.

---

## 3. HERRAMIENTAS Y ENTORNO

### Equipo de desarrollo (VM invitada de VirtualBox)
- Arch Linux x86_64, kernel `7.3.4-arch1-2`, pacman `7.1.0`.
- `archiso 92-1`, `mkarchiso`, `xorriso`, `mksquashfs`, `rsync`, `git`, `base-devel`.
- Hyprland `0.57.2-1` instalado (permite `hyprland --verify-config`).
- Kitty, Python 3.14, GTK3, Qt6, `rsvg-convert`.
- OpenCode `v2.3.2` en `~/.opencode/bin/opencode` (no es paquete pacman).
- `systemd-detect-virt` = `oracle`. **No expone VT-x** (`vmx` ausente), **no hay `/dev/kvm`**, no hay `qemu-system-x86_64`. No instalar VirtualBox aquí.
- No hay `VBoxManage` dentro de la invitada. Las VMs se gestionan en el anfitrión Windows.
- La compartida `susej_compartido` se monta manualmente en `/media/susej_compartido` con:
  ```bash
  modprobe vboxsf
  mount -t vboxsf susej_compartido /media/susej_compartido
  ```
  No asumir que está montada.
- Espacio antes del build: **81 G libres** en `/home`. `/tmp` es tmpfs de 3,8 G; por eso `build.sh` usa `./work` dentro del proyecto.
- `zsh` **no está instalado en la VM de desarrollo** (sí está en la ISO). No se pudo validar `.zprofile` con `zsh -n` localmente.

### Anfitrión Windows
- VirtualBox con VM **`SUSEJ-Wayland-Test`** (RAM 3200, VRAM 128, NAT, arranque por DVD, sin disco).
- Script de creación: `/media/susej_compartido/crear-vm-wayland.cmd`.
- **El usuario** hace los pasos de la VM; la IA no tiene acceso a su consola/GUI.

---

## 4. REPOSITORIO Y ARCHIVOS

Raíz: `/home/carmen/Projects/susej`

```
AGENTS.md
README.md
docs/
  PLAN.md, DECISIONES.md, CHANGELOG.md, HANDOFF.md, CONTEXTO_IA.md
  backups/
    perfil-wayland-boot/
    perfil-x11-boot/
    perfil-wayland-autostart-20261121/
    wayland-configs-20261121/{source,perfil}/
profiles/
  perfil-wayland/
  perfil-x11/
configs/
  common/, wayland/, x11/
assets/
  logos/, wallpapers/, icons/
scripts/
  build.sh, dev-setup.sh, personaliza.py
out/
work/
work.respaldo-20261121/
```

Git: inicializado en `master`, **todo untracked**, sin commits.

---

## 5. IDENTIDAD Y DECISIONES

| Fecha | Decisión |
|---|---|
| 2026-11-18 | Proyecto `susej`; perfil base `releng` copiado; no modificar `/usr/share/archiso`. |
| 2026-11-19 | Marca **SUSEJ OS**; eslogan **Ligero, tuyo y sin límites**. |
| 2026-11-19 | Colores: acento `#00E5FF`, secundario `#3B82F6`, fondo `#0B0F19`, superficie `#131927`. |
| 2026-11-19 | Logo: monograma **S** prismático rotado 30°, inspirado en Arch. |
| 2026-11-19 | Menú de arranque: «SUSEJ OS Live»; identificadores internos `archlinux` conservados. |
| 2026-11-21 | Fase 0 OK: la ISO arranca con `noapic`. Sin él: panic `IO-APIC + timer`. |
| 2026-11-21 | `noapic` **solo** en entrada aparte «SUSEJ (VirtualBox)». Default queda limpio. |
| 2026-11-21 | Hyprland se lanza desde `/root/.zprofile` **sin `exec`** y con renderizado software. |
| 2026-11-21 | Hyprland 0.57 usa `hyprland.lua` (Lua), no `hyprland.conf`. |
| 2026-11-21 | `code` sustituye a VSCodium; `opencode` a OpenCLI (no están `vscodium`/`opencli` en repos). |
| 2026-11-21 | Web elegida: **nginx + php-fpm** (no apache/php-apache). |

Pendiente de decisión: dominio `.io`, publicador definitivo con URL, estética avanzada, X11.

---

## 6. LO YA HECHO

### 6.1 ISO original y entrega
- ISO construida el 2026-11-19: `susej-2026.11.19-x86_64.iso`.
- Tamaño: `1.629.126.656` bytes. ISO 9660, DOS/MBR boot sector, etiqueta `SUSEJ_202611`, bootable.
- SHA-256: `8d74b9fc22a445b8a64a858a002a5e9031bae731b8e99a7f92549cc21832cebf`.
- Log de aquella build:
  `/home/carmen/.local/share/opencode/shell/16c711bd7db28f6bbb024c1368e3163b5593db66/sh_1f20a6738001ptnPf6HMy3aw0X.out`
- Copia entregada a Windows con `cp --no-clobber`: `/media/susej_compartido/susej-2026.11.19-x86_64.iso`, mismo SHA-256.
- **El 2026-11-21 esa ISO se renombró** (no se borró) a:
  `out/susej-2026.11.19-x86_64.iso.respaldo-20261121`.

### 6.2 Fase 0 — arranque
- En `SUSEJ-Wayland-Test`, sin `noapic`: `Kernel panic - not syncing: IO-APIC + timer doesn't work!`.
- Con `noapic` en la línea del kernel: arranca hasta **tty1**, login root automático, banner SUSEJ OS.
- El escritorio no iniciaba solo: no había `.zprofile`, `.bash_profile`, servicio de WM ni display manager.

### 6.3 Fase 1b — autostart y entrada VirtualBox
- Creado `profiles/perfil-wayland/airootfs/root/.zprofile`:
  ```zsh
  if [[ -z "${WAYLAND_DISPLAY}" && "$(tty)" == "/dev/tty1" ]]; then
    export XDG_SESSION_TYPE=wayland
    export WLR_RENDERER_ALLOW_SOFTWARE=1
    export WLR_NO_HARDWARE_CURSORS=1
    /usr/bin/Hyprland
  fi
  ```
  Sin `exec`: si Hyprland falla, queda la consola.
- Root usa zsh (`airootfs/etc/passwd` → `/usr/bin/zsh`; `zsh` en `packages.x86_64` línea 128).
- `profiledef.sh`: permiso `["/root/.zprofile"]="0:0:644"`.
- Confirmado en `mkarchiso 92-1`: existen `kernel_params_x86_64` (l. 1614/1632) y `%KERNEL_PARAMS%` (l. 522/643/725/899). **No se usaron globalmente**.
- Entrada nueva UEFI: `efiboot/loader/entries/04-susej-virtualbox-linux.conf`, título `SUSEJ (VirtualBox)`, opciones con `noapic`, `sort-key 04`.
- `loader.conf` sigue con `default 01-archiso-linux.conf`.
- Entradas nuevas Syslinux (`LABEL susejvb`) y GRUB (`--id 'susej-virtualbox'`) con `noapic`; default intacto.
- Respaldos: `docs/backups/perfil-wayland-autostart-20261121/`.

### 6.4 Fase 2 — documentación
- `PLAN.md`, `DECISIONES.md`, `HANDOFF.md`, `CHANGELOG.md`, `AGENTS.md` actualizados con la spec.

### 6.5 Fase 3 — paquetes
- `profiles/perfil-wayland/packages.x86_64` ampliado a **178 paquetes**, verificados con `pacman -Si`, sin duplicados.
- Añadidos: `wofi hyprpaper hyprlock hypridle grim slurp xdg-desktop-portal xdg-desktop-portal-hyprland xdg-desktop-portal-gtk pipewire pipewire-pulse pipewire-alsa wireplumber firefox chromium code neovim vlc nginx php php-fpm mariadb postgresql phpmyadmin nodejs npm pnpm composer docker podman btop yazi lazygit lazydocker opencode python python-gobject gtk3`.
- Conservados temporalmente: `rofi swaylock swaybg kitty mako`.

### 6.6 Fase 4 — configs mínimas
- Descubierto: Hyprland 0.57.2 lee `~/.config/hypr/hyprland.lua` con sintaxis **Lua**. `hyprland.conf` antiguo ya no se lee por defecto.
- Validación usada:
  ```bash
  hyprland --config configs/wayland/hypr/hyprland.lua --verify-config
  ```
  Resultado: `config ok` (el error de socket IPC en el verify es inofensivo).
- `hyprland.lua`: Super+Enter → `kitty`, Super+D → `wofi --show drun`; `hl.on("hyprland.start")` lanza `hyprpaper`, `waybar`, `mako`, `hypridle`.
- Configs mínimas creadas: `waybar/config` (JSON válido), `waybar/style.css`, `kitty/kitty.conf`, `mako/config`, `wofi/config`, `hyprpaper/hyprpaper.conf`, `hyprlock/hyprlock.conf`, `hypridle/hypridle.conf`.
- Sincronizadas en tres sitios:
  1. `configs/wayland/`
  2. `profiles/perfil-wayland/airootfs/etc/skel/.config/`
  3. `profiles/perfil-wayland/airootfs/root/.config/` ← **importante**: el autologin es root, no el usuario de `skel`.
- `hyprland.conf`, `rofi/config.rasi`, `swaylock/config` siguen presentes, sin borrar, pero ya no referenciados.
- Respaldos: `docs/backups/wayland-configs-20261121/{source,perfil}/`.

---

## 7. ESTADO EXACTO DEL BUILD

### Resultado final (2026-11-23)

- ISO actual: `out/susej-2026.11.23-x86_64.iso`, SHA-256 `0564cb89c3279fb64cd9274aa0a9a851cd69ee3267e0ea7c685dba84be76bde9`. `.zprofile` lleva las variables de renderizado antes de Hyprland.
- ISO anterior conservada: `out/susej-2026.11.22-x86_64.iso` (`ffa3828b…`). Work viejo: `work.pre-zprofile-20261123`.
- Pendiente: entregar la ISO del 23 a Windows (compartida desmontada tras el reinicio) y probar en VM.

### Resultado anterior (2026-11-22)

- **ISO terminada:** `/home/carmen/Projects/susej/out/susej-2026.11.22-x86_64.iso`
- **Tamaño:** 3.114.516.480 bytes (3,0 G).
- **SHA-256:** `ffa3828bdf4c7194f93b71fcd4d0237572b3240185805efc801432a2172041a4`
- **`file`:** ISO 9660, DOS/MBR boot sector, etiqueta `SUSEJ_202611`, bootable.
- **Build:** `./scripts/build.sh perfil-wayland` como usuario, RC=0, log `docs/build-20261122-user.log`. `pkexec` no funcionó (RC=127: sin agente polkit); los archivos dentro del squashfs quedan `root/root`.
- **Verificado en el ISO:** `.zprofile` con `/usr/bin/Hyprland` (existe en el paquete), `hyprland.lua`, entrada UEFI «SUSEJ (VirtualBox)» y entrada BIOS `susejvb`, ambas con `noapic`; `airootfs.sha512` coincide con `airootfs.sfs`.
- **Avisos no críticos:** pacman usa `/tmp` como caché; permisos de `dev/`; `.pacnew` de passwd/shadow/resolv.conf; firmware opcional de mkinitcpio. Sin errores `[mkarchiso]`.
- **Respaldos actuales:** ISO vieja en `out.root-20261122/susej-2026.11.19-x86_64.iso.respaldo-20261121`; work viejo en `work.root-20261122/`. No borrar.

### Historial anterior a la build final

El usuario autorizó reconstruir la ISO Wayland. Antes de construir se hicieron:

1. ✅ Copiar configs a `airootfs/root/.config/`.
2. ✅ Revisar espacio: 81 G libres.
3. ✅ Renombrar ISO anterior a `out/susej-2026.11.19-x86_64.iso.respaldo-20261121`.
4. ✅ Renombrar `work/` a `work.respaldo-20261121` porque los marcadores `_run_once` de la build vieja hicieron que el primer `mkarchiso` no generara ISO.

### Intentos fallidos por infraestructura
- 2º intento: `pkexec ./scripts/build.sh perfil-wayland` se cortó por reinicio del servidor.
- 3º intento: proceso lanzado con `setsid nohup` también murió en otro reinicio; sin log ni ISO.
- **No es un error del perfil ni de la ISO**: son reinicios del entorno de la herramienta.

### Marcadores actuales en `work/`
Ya hechos:
```
base._make_work_dir
base._make_pacman_conf
base._make_custom_airootfs
base._make_packages
base._make_customize_airootfs
base._make_pkglist
base._make_version
base._make_bootmode_bios.syslinux
base._make_bootmode_uefi.systemd-boot
base._copy_boot_out_of_pacstrap_dir
base._check_if_initramfs_has_ucode
base._cleanup_pacstrap_dir
base._make_boot_on_fat
base._make_boot_on_iso9660
base._make_common_grubenv_and_loopbackcfg
```

**Faltan exactamente 4 pasos:**
1. `base._prepare_airootfs_image`
2. `base._mkairootfs_squashfs` ← paso lento con `xz`
3. `iso._build_iso_image`
4. `build._build_buildmode_iso`

No existe aún `work/x86_64/airootfs.squashfs` ni ISO nueva en `out/`.

### Cuello de botella
En `profiledef.sh`:
```bash
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86,arm64' '-b' '1M' '-Xdict-size' '1M')
```
El airootfs pesa ~8 G y `xz` tarda >30 min. Cada reinicio mata el proceso.

**Decisión del usuario (2026-11-22): usar `zstd`.** Ya aplicado en `profiledef.sh`:
```bash
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '3' '-b' '1M')
```
Validado con `mksquashfs -help-comp zstd` (squashfs-tools 4.7.5). Además se eliminaron del perfil los restos heredados `rofi`, `swaybg`, `swaylock` y el `hyprland.conf` antiguo, que siguen en `docs/backups/wayland-configs-20261121/`. Paquetes: 175.

---

## 8. COMANDOS CLAVE

```bash
cd /home/carmen/Projects/susej

# Ver estado
git status --short
ls -lh out/
find work -maxdepth 1 -type f -printf '%f\n' | sort
df -h /home

# Validar configs
bash -n scripts/build.sh scripts/dev-setup.sh
python3 -m json.tool configs/wayland/waybar/config >/dev/null
hyprland --config configs/wayland/hypr/hyprland.lua --verify-config

# Construir (SOLO con autorización; pide polkit)
pkexec bash -c 'cd /home/carmen/Projects/susej && ./scripts/build.sh perfil-wayland'

# Verificar ISO terminada (cuando exista)
ls -lh out/*.iso
file out/susej-*.iso
sha256sum out/susej-*.iso

# Entregar a Windows (si la compartida está montada)
modprobe vboxsf
mount -t vboxsf susej_compartido /media/susej_compartido
cp --no-clobber out/susej-<NUEVA>.iso /media/susej_compartido/
sha256sum out/susej-<NUEVA>.iso /media/susej_compartido/susej-<NUEVA>.iso
```

Logs: **guardar el log dentro del proyecto** (p. ej. `docs/build-20261122.log`), no en `/tmp/opencode`, porque los reinicios lo borran.

---

## 9. LO QUE FALTA / PENDIENTE EN ORDEN

1. ~~Decisión del usuario: `zstd` o `xz`~~ **HECHO (2026-11-22): `zstd` aplicado**.
2. ~~Terminar la build Wayland y obtener la ISO nueva.~~ **HECHO**.
3. ~~Verificar tamaño, `file`, SHA-256 y revisar warnings/errores del log.~~ **HECHO**.
4. No borrar: conservar `out.root-20261122/`, `work.root-20261122/` y `work.respaldo-20261121`.
5. Entregar la ISO nueva a Windows con `cp --no-clobber` y hash idéntico.
6. Prueba en VM (el usuario): iniciar `SUSEJ-Wayland-Test`, elegir entrada **«SUSEJ (VirtualBox)»** para arrancar con `noapic`.
7. Verificar en vivo: escritorio Hyprland, Super+Enter (Kitty), Super+D (Wofi), fondo (Hyprpaper), barra (Waybar), notificaciones (Mako), bloqueo (Hypridle→Hyprlock), red, audio PipeWire, portales, Grim/Slurp.
8. Fase 5: añadir perfil `wm` a `scripts/dev-setup.sh` y probar `--dry-run`.
9. Fase 6: investigar Calamares (solo lectura; no asumir que funciona).
10. Ajuste fino de portales/PipeWire/Grim/Slurp y `scripts/personaliza.py`.
11. Calamares al final, blog Hugo local `localhost/blog` y público `.io`, documentación LaTeX.
12. ISO X11: **solo con autorización explícita**, después de validar Wayland.
13. Hardware real: fase futura con respaldo y medio de recuperación. **Nunca instalar sobre el disco físico durante el desarrollo.**

---

## 10. REGLAS PARA LA SIGUIENTE IA

- Leer primero este archivo y `AGENTS.md`.
- No repetir Fases 0–4; ya están hechas.
- No dar por buena la ISO nueva hasta verla en `out/` y verificar hash.
- No tocar la ISO de respaldo ni `work.respaldo-20261121` sin permiso.
- Si la build falla: detenerse, leer el log, explicar el error, no reintentar a ciegas.
- Preferir `pkexec`; en esta sesión falló por falta de agente polkit y la build se hizo como usuario con resultado válido.
- El usuario decide nombres, colores, logos, estilo, reconstrucciones y VMs.
- Responder corto; detallar solo cuando pida contexto como ahora.
