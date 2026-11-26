# Instalación

## Obtener la ISO

La ISO se construye desde este repositorio. No se versiona en Git por su
tamaño (~3 GB). Para generarla:

```bash
cd /home/carmen/Projects/susej
pkexec bash scripts/build.sh perfil-wayland
```

El resultado se escribe en:

```
out/susej-2026.11.24-DIAGFIX2-x86_64.iso
```

El nombre se define en `profiles/perfil-wayland/profiledef.sh` mediante
`iso_name`, `iso_version` y ` Architecture = auto` en `pacman.conf` (x86_64).

## Verificación

Se recomienda contrastar el SHA-256 indicado en `docs/CHANGELOG.md` para la
versión correspondiente:

```bash
sha256sum out/susej-2026.11.24-DIAGFIX2-x86_64.iso
```

En el historial se registran los hashes de las builds verificadas. Si la ISO
se distribuye por GitHub Releases, publicar también su `.sha256`.

## Iniciar en modo Live

1. Grabar la ISO en un USB con `dd`, `cat` o una herramienta equivalente, o
   montarla como unidad óptica en VirtualBox.
2. Arrancar el equipo.
3. En el menú elegir:
   - **SUSEJ OS Live (x86_64, BIOS)**: entrada estándar.
   - **SUSEJ (VirtualBox)**: entrada con `noapic`, necesaria en VirtualBox;
     sin este parámetro aparece el panic `IO-APIC + timer doesn't work!`.
4. El sistema entra automáticamente como `root` en `tty1` y lanza Hyprland.

## Uso en máquina virtual

- Probar en una VM con 2 CPU y 4 GB de RAM o más.
- Desactivar 3D acelerado: la ISO usa `llvmpipe` y renderizado software.
- Si se usa VirtualBox, compartir una carpeta con el nombre
  `susej_compartido` para recoger los diagnósticos de `susej-diag.service`.

## Resolución de pantalla

La interfaz calcula su escala automáticamente a partir del alto y ancho de la
pantalla, con 1920×1080 como referencia. Para forzar otro valor, crear o
editar en la sesión Live:

```bash
mkdir -p /root/.config/sea-shell
cat > /root/.config/sea-shell/appearance.json << 'EOF'
{
  "scale": 0.8,
  "edge": "top",
  "accent": "#a855f7",
  "matugen": false
}
EOF
qs -c sea-shell ipc call shell restart
```

`edge` admite `top`, `bottom`, `left` y `right`. El script
`ui-patch/set-edge.sh` automatiza este cambio.

## Instalación permanente

**La ISO no incluye un instalador gráfico.** El script
`/usr/local/bin/Installation_guide` abre la guía oficial de Arch Linux:

```
https://wiki.archlinux.org/title/Installation_guide
```

Por tanto, la instalación permanente se realiza siguiendo esa guía desde el
entorno Live. El proyecto no ha documentado aún un procedimiento propio ni ha
validado una instalación en disco real. No se recomienda instalar sobre el
disco físico durante el desarrollo; véase `AGENTS.md`.

## Problemas de arranque

Si Hyprland no aparece:

```bash
cat /tmp/hyprland.log
```

El servicio `susej-diag` también escribe ese registro en
`/media/susej_compartido/susej-diag.txt` si la compartida está montada.
Véase `docs/troubleshooting.md`.
