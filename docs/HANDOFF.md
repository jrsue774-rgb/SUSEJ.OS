# HANDOFF — Proyecto SUSEJ OS (contexto completo para otra IA)

> **Fuente de verdad actualizada:** `docs/CONTEXTO_IA.md` (2026-11-22). Leerlo primero; este archivo queda como histórico.

> Documento de entrega para que otra IA pueda continuar exactamente donde nos detuvimos.
> Última actualización: 2026-11-21. Leer **sección 0** antes de ejecutar cualquier cosa.

---

## 0. ESTADO ACTUAL — PUNTO EXACTO DONDE NOS QUEDAMOS

**La ISO Wayland ya terminó y fue verificada. La ISO X11 NO se ha construido.**

- ISO generada: `/home/carmen/Projects/susej/out/susej-2026.11.19-x86_64.iso`
- Tamaño: **1.629.126.656 bytes** (≈ 1,6 GiB en `ls -lh`); tipo: **ISO 9660 CD-ROM filesystem data (DOS/MBR boot sector)**, etiqueta **`SUSEJ_202611`**, **bootable**.
- SHA-256: `8d74b9fc22a445b8a64a858a002a5e9031bae731b8e99a7f92549cc21832cebf`
- Comando usado (autorizado y ejecutado con `pkexec`; polkit aprobado):
  ```bash
  pkexec bash -c 'cd /home/carmen/Projects/susej && ./scripts/build.sh perfil-wayland'
  ```
- Registro completo de la construcción:
  `/home/carmen/.local/share/opencode/shell/16c711bd7db28f6bbb024c1368e3163b5593db66/sh_1f20a6738001ptnPf6HMy3aw0X.out`
- No hubo errores: solo avisos no críticos de `mksquashfs` sobre xattrs `system.posix_acl_*` y de firmware opcional en `mkinitcpio`.
- Directorio de trabajo: `/home/carmen/Projects/susej/work/` (5,1 GiB; en disco, no en `/tmp`). No borrar sin autorización.
- **Entregada al anfitrión Windows** mediante la compartida `susej_compartido`, montada en `/media/susej_compartido`. Copia: `/media/susej_compartido/susej-2026.11.19-x86_64.iso`, con `cp --no-clobber` y SHA-256 idéntico al original. La original sigue intacta en `out/`.
- **Fase 0 completada (2026-11-21):** el usuario inició `SUSEJ-Wayland-Test` en el VirtualBox del anfitrión y la ISO arrancó al añadir `noapic` a la línea del kernel. Sin `noapic`: `Kernel panic - not syncing: IO-APIC + timer doesn't work!`. **noapic necesario en VirtualBox.**
- Estado del arranque: llega a **tty1** con login root automático (`getty@tty1.service.d/autologin.conf`) y banner SUSEJ OS (`motd`). **El escritorio Hyprland no inicia solo.**
- Diagnóstico de solo lectura (2026-11-21): en `profiles/perfil-wayland/airootfs` **no existe** `/root/.zprofile`, `/root/.bash_profile`, `/etc/skel/.zprofile` ni `.bash_profile`; `/root/.zlogin` solo llama a `.automated_script.sh` (maneja `script=` del cmdline). No hay servicio systemd que ejecute Hyprland ni display manager; `packages.x86_64` incluye `hyprland` pero nada lo lanza. La config `hyprland.conf` tiene `exec-once` para swaybg/waybar/mako, pero eso solo corre **después** de iniciar Hyprland.
- Spec WM confirmada por el usuario: Wofi, Hyprpaper, Hyprlock, Hypridle, PipeWire, WirePlumber, Grim, Slurp, portales Wayland, Firefox/Chromium, VSCodium, Neovim, VLC, stack web/BBDD, Docker/Podman, TUI y OpenCLI. Documentada en `PLAN.md` y `DECISIONES.md`.
- **Cambios aplicados en el repo (2026-11-21, autorizados):**
  - `airootfs/root/.zprofile`: lanza `/usr/bin/Hyprland` en tty1 **sin `exec`**, con `XDG_SESSION_TYPE=wayland`, `WLR_RENDERER_ALLOW_SOFTWARE=1` y `WLR_NO_HARDWARE_CURSORS=1`.
  - `efiboot/loader/entries/04-susej-virtualbox-linux.conf`: entrada «SUSEJ (VirtualBox)» con `noapic`. `loader.conf` sigue con `default 01-archiso-linux.conf`.
  - `syslinux/archiso_sys-linux.cfg` y `grub/{grub.cfg,loopback.cfg}`: entrada equivalente «SUSEJ (VirtualBox)» con `noapic`; la entrada por defecto no se tocó.
  - `profiledef.sh`: permisos explícitos para `/root/.zprofile`. Respaldos en `docs/backups/perfil-wayland-autostart-20261121/`.
  - `packages.x86_64`: Fase 3 completada con la spec WM (178 paquetes, verificados con `pacman -Si`, sin duplicados). `vscodium` → `code`; `opencli` → `opencode`.
- **Fase 4 completada (2026-11-21):** configs mínimas y funcionales en `configs/wayland/` y copiadas a `profiles/perfil-wayland/airootfs/etc/skel/.config/`: `hypr/hyprland.lua`, `waybar/config`, `waybar/style.css`, `kitty/kitty.conf`, `mako/config`, `wofi/config`, `hyprpaper/hyprpaper.conf`, `hyprlock/hyprlock.conf`, `hypridle/hypridle.conf`.
- Hallazgo importante: Hyprland 0.57.2 lee `~/.config/hypr/hyprland.lua` con sintaxis **Lua** (no `hyprland.conf`). Verificado con `hyprland --config ... --verify-config` → `config ok`. Super+Enter lanza Kitty y Super+D lanza `wofi --show drun`; `hl.on("hyprland.start")` lanza Hyprpaper, Waybar, Mako e Hypridle.
- No se borró lo viejo: `hyprland.conf`, `rofi/config.rasi` y `swaylock/config` siguen en el repo y en el `skel`, pero ya no son referenciados por la config activa. Respaldos completos en `docs/backups/wayland-configs-20261121/`.
- **ISO Wayland terminada el 2026-11-22**: `out/susej-2026.11.22-x86_64.iso` (SHA-256 `ffa3828bdf4c7194f93b71fcd4d0237572b3240185805efc801432a2172041a4`). No construir la X11 sin permiso. Ver `docs/CONTEXTO_IA.md` §7.

---

## 1. DOCUMENTO ORIGINAL DEL USUARIO (requisitos)

### 1. Visión general
- Desarrollar una distribución Linux propia basada en **Arch Linux**.
- No limitarse a instalar Arch y cambiar el fondo: crear un sistema con identidad visual, herramientas, configuraciones, scripts y experiencia de usuario completa.
- Uso previsto: sistema principal para programación, desarrollo web, administración de bases de datos y tareas generales.
- Cumplir los requisitos del documento universitario de Sistemas Operativos.
- Tecnologías: Arch Linux, Archiso, Pacman, VirtualBox, OpenCode, Bash y Python.

### 2. Filosofía visual
- Apariencia familiar para usuarios de Windows 10/11, sin copiarlo exactamente.
- Interfaz sencilla para principiantes + herramientas avanzadas para desarrolladores.
- Diseño moderno, menús organizados, accesos rápidos, personalización, buen rendimiento, automatización y configuración sencilla.

### 3. Personalización del escritorio
- Fondos: cambiar, colección incluida, imágenes propias, por perfil/tema, cambio automático, fondos con logo.
- Iconos: temas, cambio de conjunto, coherencia, iconos propios.
- Temas: oscuro, claro, azul inspirado en Windows 11, tecnológico, minimalista; cambiar sin editar archivos manualmente.
- Barra de tareas tipo Windows: abajo, apps abiertas y favoritas, reloj/fecha, volumen/red, batería, menú de aplicaciones, tamaño/posición, colores y transparencia.
- Menú Inicio: buscador, favoritos, categorías, accesos rápidos, configuración, cerrar sesión/reiniciar/apagar.
- Ventanas: minimizar, maximizar, restaurar, cerrar, mover, redimensionar, organizar. En i3 configurar modo flotante.
- Explorador de archivos: evaluar **Thunar**; documentos, descargas, imágenes, crear/copiar/mover/renombrar/eliminar, unidades, vistas.
- Widgets: evaluar **Conky** (reloj, calendario, CPU, RAM, disco, red, info del sistema).
- Animaciones/efectos: transparencias, sombras, animaciones, esquinas redondeadas, transiciones, sin gastar recursos de más.

### 4. Dos ediciones obligatorias
- **Edición A — Wayland:** Hyprland; evaluar Waybar, Rofi, Kitty, Mako, Swaylock, gestor de archivos, capturas.
- **Edición B — X11:** i3; evaluar Polybar, Rofi, Picom, Alacritty, Thunar, Feh, capturas; barra inferior, menú, ventanas flotantes.
- Ambas comparten el mismo entorno de desarrollo.
- **No usar GNOME, KDE Plasma ni XFCE como escritorio completo** en la distro.

### 5. Centro de personalización
- Aplicación propia para cambiar apariencia sin editar archivos: fondo, iconos, temas, colores, modo oscuro/claro, barra, transparencias, info del sistema.
- Versión simple primero; módulos independientes probados uno por uno. Python + GTK o Qt.

### 6. Identidad de marca
- Nombre original, logo SVG/PNG/ASCII, fondo de bienvenida, pantalla de inicio, icono del sistema, tema visual, nombre en `uname`/info del sistema, identidad en el menú de arranque.
- Proponer nombres/conceptos **antes** de implementar; el usuario los elige.
- No reemplazar archivos del sistema sin respaldo.

### 7. Aplicaciones preinstaladas
- General: Firefox, gestor de archivos, terminal, visor de imágenes, reproductor multimedia, capturador, gestor de comprimidos, herramienta de configuración.
- Desarrollo: VSCodium o VS Code, Neovim, Vim, Git, LazyGit, Btop, Yazi, OpenCode, Node.js, npm/pnpm, PHP, Composer.

### 8. Stack web y servicios obligatorios
- Apache o Nginx, PHP 8.x + extensiones, MariaDB, PostgreSQL, phpMyAdmin, Node.js, npm/pnpm, Composer, Docker o Podman, Git, OpenSSH, servidor FTP, Vim, Neovim, VSCodium/VSCode, LazyGit, Btop, Yazi o Lazydocker, OpenCode CLI.
- Servicios configurados y documentados; **no iniciar automáticamente todos** si no hace falta.

### 9. Automatización
- `dev-setup.sh` con perfiles `web`, `editors`, `services`, `full` y selector de WM `hyprland`/`i3`.
- Reconocer Arch, usar Pacman, estructura modular, validaciones, mensajes de error y registro de operaciones.

### 10. Construcción de ISOs
- Archiso, dos perfiles independientes: `perfil-wayland` y `perfil-x11`.
- Partir de copia del perfil oficial apropiado; personalizar nombre, sistema, paquetes, configs, fondos, iconos, usuarios, servicios, menú de arranque y bienvenida.
- **No modificar `/usr/share/archiso`**; perfiles dentro del repo.

### 11. Instalador
- Investigar Calamares: idioma, teclado, usuario, contraseña, disco, instalar, reiniciar.
- No asumir que funciona solo por instalar el paquete; comprobar compatibilidad y módulos.
- Verificar que el sistema instalado conserve configuración y programas.

### 12. Blog con Hugo
- Blog local en `http://localhost/blog` y público en servicio compatible con dominio `.io`.
- Contenido: info de la distro, instalación, características, personalización, herramientas, capturas, manual, actualizaciones.

### 13. Documentación y reproducibilidad
- `build.sh`, `dev-setup.sh`, `README.md`, `AGENTS.md`, `docs/PLAN.md`, `docs/CHANGELOG.md`, `docs/DECISIONES.md`, documentación técnica en LaTeX.
- Construcción repetible desde perfil limpio.

### 14. Pruebas antes de terminar una versión
- Arranque ISO, login, entorno gráfico, teclado/ratón, red, explorador, barra, menú, fondos, iconos, temas, ventanas, terminal, apps, servicios web, BBDD, blog local, instalación, persistencia tras reinicio.
- Cada ISO en una VM independiente.

### 15. Posible uso como sistema principal
- Considerar Wi-Fi, Bluetooth, audio, cámara, micrófono, teclas de función, brillo, suspensión, batería, gráficos Intel, impresoras, actualizaciones y recuperación.
- **No instalar sobre el disco físico durante el desarrollo.** Primero VirtualBox; después fase independiente en hardware real con respaldo y medio de recuperación.

### 16. Reglas de trabajo para la IA
1. Leer primero este documento y los requisitos universitarios.
2. Inspeccionar antes de modificar.
3. No suponer paquetes instalados.
4. No repetir tareas terminadas.
5. Comandos compatibles con Arch.
6. Explicar antes de modificaciones importantes.
7. Autorización para operaciones destructivas.
8. No borrar archivos sin autorización.
9. No modificar particiones.
10. No formatear discos.
11. Respaldar configuraciones importantes.
12. Comprobar cada instalación.
13. Probar cada componente.
14. Documentar errores y soluciones.
15. Actualizar progreso al terminar cada tarea.
16. No afirmar que algo está terminado sin haberlo probado.
- **Los nombres, colores, logos y decisiones de estilo los elige el usuario.**

### 17. Primera misión (ya cumplida)
- Inspeccionar Arch, herramientas, archiso, OpenCode, Git, RAM/disco, entorno gráfico, carpeta del proyecto y viabilidad de dos perfiles. Informe y plan entregados.

---

## 2. ENTORNO VERIFICADO

- Sistema: **Arch Linux x86_64**, kernel `7.3.4-arch1-2`, pacman `7.1.0`.
- Idioma del sistema: `es_ES.UTF-8`; teclado `us` variante `intl` (teclas muertas).
- Escritorio del equipo de desarrollo: KDE Plasma 6.8.3 sobre Wayland (KWin). **Esto es solo el equipo de desarrollo; la distro no usa Plasma.**
- **Esta máquina ya es una invitada de VirtualBox**: `systemd-detect-virt` = `oracle`, DMI `innotek GmbH / VirtualBox`, dispositivos `/dev/vboxguest` y `/dev/vboxuser`.
- **No expone VT-x** (`vmx` ausente en `/proc/cpuinfo`): no se puede anidar otro VirtualBox aquí. Las ISOs se prueban en el VirtualBox del **anfitrión**. No instalar VirtualBox dentro de esta VM.
- No hay carpeta compartida montada actualmente (`mount | grep vboxsf` vacío). Para entregar las ISOs al anfitrión, activar una carpeta compartida en VirtualBox.
- Recursos al preparar la build: 87 GiB libres en `/` y `/home`; 4,5 GiB RAM disponibles; 3,8 GiB swap zram; 4 CPU; `/tmp` es tmpfs de 3,8 GiB.
- OpenCode `v2.3.2` en `~/.opencode/bin/opencode` (no es paquete de pacman).
- Paquetes instalados al inicio: `archiso 92-1`, `git 2.56.1-1`, `base-devel`, `vim`, `nano`, `curl`, `wget`, `rsync 3.5.2-3`, `squashfs-tools 4.7.5-1`, `xorriso 1.5.8.2-1` (vía `libisoburn`), `dosfstools 4.2-5`, `hyprland 0.57.2-1`, `kitty 0.50.0-1`, `openssh 10.6p2-1`, `python 3.14.10-1`, `gtk3`, `qt6-base`.
- Nota: en los repos actuales el WM se llama **`i3-wm`** (no `i3`); `rofi` ya soporta Wayland (no existe `rofi-wayland` en Arch).

---

## 3. DECISIONES TOMADAS

| Fecha | Decisión |
|---|---|
| 2026-11-18 | Nombre del repositorio/proyecto: **susej**. |
| 2026-11-18 | Perfil base de Archiso: **releng** (copiado, nunca modificado el original). |
| 2026-11-18 | No modificar `/usr/share/archiso`. |
| 2026-11-19 | Marca: **SUSEJ OS** (el usuario escribió «Susec OS» una vez, pero confirmó SUSEJ OS). |
| 2026-11-19 | Eslogan: **Ligero, tuyo y sin límites** (se corrigió ortografía del original). |
| 2026-11-19 | Colores: acento `#00E5FF`, secundario `#3B82F6`, fondo `#0B0F19`, superficie `#131927`. |
| 2026-11-19 | Logo: monograma **S** prismático rotado 30°, inspirado en Arch Linux; mejorado con degradado y versión insignia. |
| 2026-11-19 | Menú de arranque: títulos «SUSEJ OS Live» (identificadores internos `archlinux` se conservaron para no romper el arranque). |
| 2026-11-19 | No instalar VirtualBox dentro de la VM de desarrollo; pruebas en el anfitrión. |

---

## 4. TRABAJO YA COMPLETADO

1. **Estructura del repo** en `/home/carmen/Projects/susej`: `profiles/`, `airootfs/`, `scripts/`, `docs/`, `assets/{logos,wallpapers,icons}`, `configs/{common,wayland,x11}`, `tests`. Git inicializado (rama `master`; aún sin commits).
2. **Perfiles copiados**: `/usr/share/archiso/configs/releng` → `profiles/perfil-wayland` y `profiles/perfil-x11`, con permisos de escritura.
3. **Documentación inicial**: `README.md`, `AGENTS.md`, `docs/PLAN.md`, `docs/CHANGELOG.md`, `docs/DECISIONES.md` (y ahora `docs/HANDOFF.md`).
4. **Identidad visual**: `assets/logos/logo.svg`, `logo-badge.svg`, `logo.txt` (ASCII), `logo.png`, `logo-badge.png` (512×512), `assets/wallpapers/welcome.svg` y `welcome.png` (1920×1080). Convertido con `rsvg-convert`.
5. **`profiledef.sh` de ambos perfiles**: `iso_name="susej"`, `iso_label="SUSEJ_YYYYMM"`, `iso_publisher="SUSEJ OS"`, `iso_application="SUSEJ OS Live/Rescue DVD"`, `install_dir="susej"`. Sintaxis validada.
6. **`motd`** de ambos perfiles con el logo ASCII, eslogan y «Basado en Arch Linux».
7. **Listas de paquetes**: comunes (`git base-devel curl wget`) + Wayland (`hyprland waybar rofi kitty mako swaylock swaybg thunar`) + X11 (`i3-wm polybar rofi picom alacritty thunar feh`). Validados con `pacman -Si`; sin duplicados.
8. **Configs del usuario live** copiadas a `airootfs/etc/skel/.config/`:
   - Wayland: `hypr/hyprland.conf`, `waybar/config`, `waybar/style.css`, `rofi/config.rasi`, `kitty/kitty.conf`, `mako/config`, `swaylock/config`.
   - X11: `i3/config`, `polybar/config.ini`, `picom.conf`, `alacritty/alacritty.toml`, `fehbg` (ejecutable).
   - Fondo `welcome.png` copiado a `airootfs/usr/share/backgrounds/` en ambos perfiles.
   - `configs/common/colors.css` con la paleta.
9. **Menú de arranque Wayland** actualizado a «SUSEJ OS Live» en `efiboot/`, `grub/` y `syslinux/`. Respaldos de los originales en `docs/backups/perfil-wayland-boot/`.
10. **`scripts/personaliza.py`**: módulos `--wallpaper`, `--info`, `--gui` (GTK3). Probado: compilación OK, `--info` funciona, errores bien reportados; `--wallpaper` avisa si falta `swaybg` en desarrollo (sí está en la ISO).
11. **`scripts/dev-setup.sh`**: perfiles `web|editors|services|full`, `--wm hyprland|i3`, detección de Arch, logs en `logs/dev-setup.log`, modo `--dry-run`. Validado con `bash -n` y simulaciones. No instala nada por ahora.
12. **`scripts/build.sh`**: llama a `mkarchiso -v -o out profiles/<perfil>`; corregido para hacer `cd "$ROOT"` antes de llamar a `mkarchiso` (así `./work` queda en el proyecto, no en `/root` ni en `/tmp`). Validado con `bash -n` y rechazo de perfiles inválidos.
13. **Pre-build de Wayland**: espacio, RAM, perfil, paquetes y menú verificados; usuario autorizó nombre y menú; usuario autorizó construir **solo** la ISO Wayland.
14. **Menú de arranque X11** actualizado el 2026-11-19 a «SUSEJ OS Live» con los mismos 7 archivos que Wayland (`efiboot/`, `grub/`, `syslinux/`); respaldos en `docs/backups/perfil-x11-boot/`. Verificado: archivos idénticos a Wayland, respaldos idénticos a `releng` e identificadores internos `archlinux` conservados. **No se ha construido la ISO X11.**

---

## 5. EN CURSO / NO TERMINADO

- ISO Wayland terminada, verificada y **probada en arranque** con `noapic` (sección 0).
- Falta validar el escritorio Hyprland, la red, las apps y los servicios dentro de esa VM.
- No se ha construido la ISO X11.
- No se ha creado aún la VM X11 en el anfitrión.
- ISO Wayland **entregada al anfitrión** el 2026-11-19 (ver §0). Compartida correcta: `susej_compartido`; montaje manual con `modprobe vboxsf` + `mount -t vboxsf` (no hay Guest Additions instaladas). Original intacto en `out/`.
- Los cambios del repo **no están commiteados** (`git status` muestra todo como untracked).

---

## 6. PENDIENTE (en este orden)

1. ~~ISO Wayland terminada, verificada y entregada~~ **HECHO**. ~~Fase 0: arranque con `noapic`~~ **HECHO (2026-11-21)**.
2. ~~Aplicar a `perfil-x11` el mismo tratamiento de menú de arranque + respaldos~~ **HECHO (2026-11-19)**. Construir la ISO X11 **solo con autorización**.
3. ~~Instalar/activar carpeta compartida y copiar la ISO Wayland al anfitrión~~ **HECHO (2026-11-19)**.
4. ~~Autorizar e implementar el autostart y la entrada «SUSEJ (VirtualBox)»~~ **HECHO (2026-11-21)**; sin reconstruir la ISO todavía.
5. ~~Fase 3: verificar e integrar los paquetes de la spec WM~~ **HECHO (2026-11-21)**.
6. ~~Fase 4: adaptar dotfiles/configs a Wofi, Hyprpaper, Hyprlock, Hypridle, portales, PipeWire, Grim y Slurp~~ **HECHO (2026-11-21)**; portales/PipeWire/Grim/Slurp quedan para una fase de ajuste fino.
7. Fase 5: añadir perfil `wm` a `dev-setup.sh` y probar `--dry-run`.
8. Fase 6: Calamares: investigar compatibilidad real y configurar módulos; no asumir que funciona.
9. Fase 7: reconstruir la ISO **solo con autorización explícita**, verificar SHA-256 y re-entregarla.
10. Fase 8: ejecutar el checklist de pruebas, blog Hugo local `localhost/blog` y público `.io`, documentación final en LaTeX. La edición X11 se valida después de Wayland.
11. Fase futura: hardware real con respaldo y medio de recuperación; **nunca instalar sobre el disco físico durante el desarrollo**.

---

## 7. REGLAS PARA LA SIGUIENTE IA

- Hablar en español, tono directo y paso a paso; el usuario elige nombres y estilos.
- No instalar VirtualBox dentro de esta VM (no hay VT-x).
- No tocar particiones, no formatear, no instalar en el disco físico, no borrar archivos sin autorización.
- Para root usar `pkexec` y pedir aprobación al usuario (polkit). `sudo -n` pide contraseña y falla.
- Antes de cada cambio importante, explicar qué se hará. Después de cada tarea, actualizar `docs/CHANGELOG.md`.
- No afirmar que algo funciona sin haberlo probado.
- Si la build falla: detenerse, leer el log indicado en la sección 0, explicar el error y no reintentar a ciegas.
- No iniciar la construcción X11 ni pruebas en VMs sin autorización explícita.

---

## 8. ARCHIVOS Y COMANDOS ÚTILES

Ruta del proyecto: `/home/carmen/Projects/susej`

```bash
cd /home/carmen/Projects/susej

# Estado del repo
git status --short

# Verificar scripts
bash -n scripts/build.sh scripts/dev-setup.sh
python3 -m py_compile scripts/personaliza.py

# Construir (solo con autorización)
pkexec bash -c 'cd /home/carmen/Projects/susej && ./scripts/build.sh perfil-wayland'
pkexec bash -c 'cd /home/carmen/Projects/susej && ./scripts/build.sh perfil-x11'

# Verificar ISO terminada
ls -lh out/
file out/*.iso
sha256sum out/*.iso

# Ver progreso de la build en curso (una sola vez)
tail -20 /home/carmen/.local/share/opencode/shell/16c711bd7db28f6bbb024c1368e3163b5593db66/sh_1f20a6738001ptnPf6HMy3aw0X.out
pgrep -af 'mkarchiso|build.sh perfil-wayland'
```

---

## 9. CHECKLIST DE PRUEBAS (sin ejecutar aún)

1. Arranque de cada ISO en su VM.
2. Inicio de sesión del usuario live.
3. Entorno gráfico: Hyprland / i3.
4. Teclado y ratón (us intl con teclas muertas).
5. Red.
6. Explorador de archivos (Thunar).
7. Barra de tareas y menú de aplicaciones.
8. Fondos, iconos y temas.
9. Ventanas: minimizar, maximizar, mover, flotar.
10. Terminal.
11. Aplicaciones preinstaladas.
12. Servicios web y bases de datos.
13. Blog local `localhost/blog`.
14. Instalación con Calamares.
15. Persistencia después del reinicio.
