# SUSEJ

Distribución Linux basada en **Arch Linux**, con escritorio **Hyprland** (Wayland) y una shell propia,
**susej-shell**, hecha con Quickshell/QML. Se construye con Archiso de forma reproducible.

> **En desarrollo.** La ISO es una sesión live para probar el escritorio, sobre todo en VirtualBox.
> «Instalar SUSEJ» abre `archinstall`, que instala Arch Linux: el escritorio todavía no se copia al disco.

![Escritorio SUSEJ](docs/capturas/reloj-geometrico-1920x1080.png)

| Carrusel de fondos | Temas |
|---|---|
| ![](docs/capturas/carrusel2-1366x768.png) | ![](docs/capturas/temas-1366x768.png) |
| **Controles rápidos** | **Lanzador** |
| ![](docs/capturas/herramientas-1920x1080.png) | ![](docs/capturas/etapa5-1366x768.png) |

## Qué incluye
- Barra, docks, reloj movible, monitor del sistema, notificaciones, lanzador y controles rápidos,
  adaptados a pantallas pequeñas, medianas y grandes.
- Temas propios y colores sacados del fondo (Matugen), carrusel de fondos, calendario y clima.
- Multimedia, captura y grabación, portapapeles, vista de ventanas, modo noche y bloqueo.
- Todo en español.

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
