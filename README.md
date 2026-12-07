# SUSEJ

Distribución Linux basada en **Arch Linux**, con escritorio **Hyprland** (Wayland) y una shell propia,
**susej-shell**, hecha con Quickshell/QML. Se construye con Archiso de forma reproducible.

> **En desarrollo.** La ISO es una sesión live para probar el escritorio, sobre todo en VirtualBox.
> «Instalar SUSEJ» abre `archinstall`, que instala Arch Linux: el escritorio todavía no se copia al disco.

![Escritorio SUSEJ](docs/capturas/v07-1920x1080-dock.png)

| Carrusel de fondos (filtro de 7 colores) | Color de acento a elegir |
|---|---|
| ![](docs/capturas/fondos-carrusel-7colores.png) | ![](docs/capturas/acento-1366x768-naranja-sobre-fondo-azul.png) |
| **Fondos propios de ambiente anime** | **Pantalla completa con la barra mostrada** |
| ![](docs/capturas/fondos-anime-hoja.png) | ![](docs/capturas/v07-1366x768-fs-barra.png) |

Capturas de la vista previa de desarrollo; las de la ISO arrancada están pendientes.

## Versión actual
| | |
|---|---|
| ISO de prueba | `susej-2026.12.06-shell0.7-x86_64.iso` (2 119 729 152 bytes, x86_64) |
| SHA-256 | `f43c7dc2f772998013450fae3c7463f9dc51953da24c8cc6b6238eda87b2cde0` |
| Base | Arch Linux · Hyprland 0.57.2 · Quickshell 0.3.2 · Linux 7.3.6 |
| Descarga pública | Pendiente (la ISO no se guarda en el repositorio) |

Comprobar la descarga: `sha256sum susej-2026.12.06-shell0.7-x86_64.iso`.

## Qué incluye
- Barra superior y **un solo dock** abajo, centrado y flotante (apps, música, papelera, energía y apps
  abiertas con indicador; clic derecho «Cerrar»), adaptados a pantallas pequeñas, medianas y grandes.
- Reloj movible (Fino, Negrita, Geométrico), calendario, clima, notificaciones, lanzador y controles rápidos.
- Monitor del sistema (CPU, RAM, GPU, temperatura, disco, red), oculto por defecto: botón de la barra,
  X del panel o Super+Shift+M.
- Temas, colores sacados del fondo (Matugen) o **color de acento fijo** (7 colores); 8 fondos originales.
- Pantalla completa real (Super+F): la barra vuelve al tocar el borde superior o con Super+Esc.
- Lupa de pantalla (Super+= / Super+- / Super+0), captura y grabación, portapapeles, vista de ventanas,
  modo noche y bloqueo con botón «Desbloquear» en la sesión live.
- Todo en español. Lista de atajos: [DOCUMENTACION.md](docs/DOCUMENTACION.md).

## Estado
- Probada en VirtualBox. Abierto en la VM: el sonido no se oye y aparecen franjas horizontales (VMSVGA).
- En PC físico: pruebas iniciales en una laptop 1920×1080; requisitos reales aún sin medir.
- Sin instalador propio: «Instalar SUSEJ» abre `archinstall` (instala Arch, no el escritorio SUSEJ).

## Construir la ISO
En Arch Linux, con `archiso` instalado:
```
pkexec "$PWD/scripts/build.sh"
```
La imagen queda en `out/`. Las ISOs no se guardan en el repositorio.

## Probar
- **VirtualBox:** EFI, VMSVGA, 1 monitor, 4 GB de RAM. Arranca con «SUSEJ VirtualBox (noapic)».
- **Solo la shell, sin ISO:** `scripts/susej-preview.sh 1366x768` (necesita `quickshell`).

**Seguridad:** la sesión live es de `root` sin contraseña y lleva el servidor SSH activo, como la ISO
de Arch. No pongas una contraseña débil a `root` si está conectada a una red.

## Documentación
[Documentación completa](docs/DOCUMENTACION.md) · [Cambios](docs/CHANGELOG.md) ·
[La shell por dentro](configs/quickshell/susej/README.md) ·
[Código y recursos de terceros](configs/quickshell/susej/THIRD-PARTY.md)

La versión anterior al reinicio del 1 de diciembre de 2026 está en la etiqueta `v0-anterior`.

## Licencia
Copyright © 2026 Proyecto SUSEJ.

SUSEJ es software libre: puedes redistribuirlo y modificarlo bajo los términos de la
**GNU General Public License, versión 3 o (a tu elección) cualquier versión posterior**
(`SPDX-License-Identifier: GPL-3.0-or-later`). Se distribuye SIN NINGUNA GARANTÍA. Texto completo: [LICENSE](LICENSE).

Lo que cubre: lo propio de SUSEJ (la shell en `configs/`, los scripts, la configuración y el perfil de la ISO).
Cada programa incluido en la ISO (Linux, Hyprland, Firefox…) conserva su propia licencia.

Excepciones:
- **Fondos de pantalla** de SUSEJ (`configs/quickshell/susej/assets/wallpapers/`, `assets/wallpapers/`): CC0, dominio público.
- **Nombre y logotipo de SUSEJ** (`susej-logo.svg`, `susej-logo.png`): no están cubiertos por la GPL. Se pueden
  usar para referirse al proyecto oficial; las versiones modificadas deben usar otro nombre y otro logo para no
  presentarse como SUSEJ oficial.
- **Código y recursos de terceros** (fuentes OFL, código MIT de MC-shell, datos de Open-Meteo…): sus licencias, en
  [THIRD-PARTY.md](configs/quickshell/susej/THIRD-PARTY.md).
