<div align="center">

<img src="assets/logos/logo.svg" alt="SUSEJ OS" width="120" height="120">

# SUSEJ OS

**Simple, libre y muy tuyo.**

Distribución GNU/Linux propia, basada en Arch Linux y construida con Archiso.
Sesión Wayland con Hyprland, interfaz Quickshell y una identidad visual violeta.

| | | |
|---|---|---|
| **Versión de desarrollo** | `2026.11.24-DIAGFIX2` | ISO probada en VM |
| **Entrega pública propuesta** | `v0.1.0` | En preparación |
| **Base** | Arch Linux | Rolling release |
| **Arquitectura** | `x86_64` | ISO `susej-*-x86_64.iso` |
| **Servidor gráfico** | Wayland | Sin display manager |
| **Gestor de ventanas** | Hyprland 0.57.2 | Configuración Lua |
| **Interfaz** | Quickshell + Sea Shell | MIT, MiyukiVigil |
| **Estado** | En desarrollo | Ver [estado](#estado-del-desarrollo) |

Repositorio: [github.com/jrsue774-rgb/SUSEJ.OS](https://github.com/jrsue774-rgb/SUSEJ.OS)

[Ver características](#características-principales) · [Instalación](#instalación) ·
[Arquitectura](#estructura-del-proyecto) · [Documentación](#documentación) ·
[Problemas conocidos](#problemas-conocidos)

</div>

<hr>

## Acerca del proyecto

SUSEJ OS es una distribución Live/Rescue construida desde cero con **Archiso**,
el mismo sistema que genera las imágenes oficiales de Arch Linux. No es una
distribución derivada con un gestor de paquetes propio: mantiene `pacman` y los
repositorios de Arch, y añade una capa de configuración, una interfaz gráfica y
una identidad visual propia.

El proyecto nace como un espacio de aprendizaje y experimentación sobre
sistemas operativos, empaquetado y escritorios Wayland. La edición principal es
la Wayland; la edición X11 existe como perfil en `build.sh` pero todavía no ha
sido construida.

La ISO actual arranca en modo Live, entra automáticamente como `root` en `tty1`
y lanza Hyprland directamente. No incluye un instalador gráfico: la instalación
permanente se realiza siguiendo la guía oficial de Arch.

<hr>

## Filosofía del sistema

- ** reproducibility**: el ISO se genera desde un perfil versionado con
  `profiledef.sh`, una lista fija de paquetes y un directorio `airootfs` que
  describe el sistema inicial.
- **Minimalismo funcional**: la configuración de Hyprland es deliberadamente
  pequeña. Waybar y Mako están instalados pero desactivados porque Sea Shell
  dibuja la barra y las notificaciones.
- **Identidad propia**: el acento violeta `#a855f7`, el monograma S y el texto
  «SUSEJ OS» están presentes en la barra, el asistente y la documentación.
- **Adaptabilidad**: la escala de la interfaz se calcula según la resolución
  real, y los paneles limitan su tamaño a la pantalla disponible.
- **Seguridad operativa**: durante el desarrollo no se instala sobre el disco
  físico; las pruebas se hacen primero en VirtualBox.
- **Trazabilidad**: cada cambio relevante se registra en `docs/CHANGELOG.md`.

<hr>

## Características principales

### Escritorio

Sesión Wayland con Hyprland y atajos propios. `Super+Q` y `Super+Return` abren
Kitty; `Super+Shift+D` abre Wofi; `Super+Shift+B` recupera Waybar como escape
de emergencia.

### Interfaz gráfica

Sea Shell, ejecutado por Quickshell, dibuja la barra, el centro de control, el
lanzador, los ajustes, el dashboard, las notificaciones y el asistente de
primer arranque. La barra admite las cuatro posiciones de pantalla y el color
de acento se deriva de un único valor.

### Personalización

El archivo `~/.config/sea-shell/appearance.json` controla acento, modo claro
u oscuro, escala, borde de pantalla, opacidad y carpeta de fondos. El asistente
permite configurar todo eso sin editar archivos a mano.

### Aplicaciones

Navegadores, editor de código, terminal, gestor de archivos, reproductor,
monitorización, contenedores y un stack web completo. La tabla detallada está
en `docs/applications.md`.

### Administración

`pacman`, `reflector`, `choose-mirror`, `Installation_guide` y los servicios
propios `susej-diag` y `susej-locale`.

### Herramientas

`build.sh` genera la ISO; `dev-setup.sh` instala perfiles de paquetes;
`personaliza.py` ofrece utilidades de personalización; `sync-ui.sh` sincroniza
la interfaz con el perfil Archiso.

### Rendimiento

Squashfs con zstd nivel 3, renderizado por software para entornos sin 3D y
fuentes optimizadas para reducir consumo de memoria.

### Seguridad

Sin display manager ni login automático fuera de `tty1` en el Live. No se ha
realizado una auditoría formal; véase `docs/troubleshooting.md`.

### Compatibilidad

`x86_64`, probado en VirtualBox con `noapic`. Sin pruebas documentadas en
hardware real.

<hr>

## Tecnologías utilizadas

| Tecnología | Función en SUSEJ OS |
|---|---|
| Arch Linux | Base del sistema y repositorios de paquetes |
| Archiso / mkarchiso | Construcción de la imagen ISO |
| Linux | Kernel rolling, sin versión congelada |
| Wayland | Protocolo gráfico del escritorio |
| Hyprland | Gestor de ventanas |
| Quickshell | Motor QML que ejecuta la interfaz |
| Sea Shell | Interfaz de usuario: barra, paneles y ajustes |
| PipeWire / WirePlumber | Audio |
| hyprpaper | Fondo de pantalla |
| hyprlock / hypridle | Bloqueo e inactividad |
| Kitty | Terminal |
| Wofi | Lanzador de aplicaciones |
| Thunar | Explorador de archivos |
| pacman | Gestor de paquetes |
| zstd | Compresión del squashfs |
| SYSLINUX / systemd-boot | Arranque BIOS y UEFI |
| Bash / Python | Scripts de construcción y personalización |

<hr>

## Aplicaciones y herramientas

La tabla completa, con categoría y función de cada programa confirmado, está en
`docs/applications.md`.

<hr>

## Beneficios

Frente a una instalación mínima de Arch, SUSEJ OS aporta:

- Una sesión Wayland lista para usar sin configurar Hyprland a mano.
- Una interfaz gráfica completa para el escritorio, no solo una barra.
- Atajos definidos y documentados.
- Un asistente de primer arranque.
- Escala automática y paneles que se adaptan a la pantalla.
- Renderizado por software configurado para máquinas virtuales.
- Identidad visual y documentación coherentes.

No se presentan garantías de rendimiento sobre hardware no probado.

<hr>

## Capturas de pantalla

Todavía no hay capturas reales publicadas en este repositorio. No se han
sustituido por imágenes de otros sistemas. El espacio se reserva para
`assets/screenshots/` y se completará con imágenes reales de SUSEJ OS.

<hr>

## Requisitos del sistema

### Confirmados

| Requisito | Valor |
|---|---|
| Arquitectura | `x86_64` |
| Arranque | BIOS o UEFI |
| Memoria | ISO probada en VM con 4 GB |
| Gráficos | Sin aceleración 3D requerida; usa llvmpipe |

### Recomendaciones pendientes de prueba

- 2 CPU o más.
- 8 GB de RAM para ejecutar el stack completo de aplicaciones.
- 10 GB libres para grabar la ISO y probar instalación permanente.
- Resolución mínima recomendada: 1366×768.

<hr>

## Instalación

```bash
pkexec bash scripts/build.sh perfil-wayland
```

La ISO se genera en `out/`. El procedimiento completo —verificación, arranque
en VM, entrada con `noapic` y uso del modo Live— está en
`docs/installation.md`.

**No se ejecuta `git push` ni se publica la ISO automáticamente.** La ISO no
se versiona: su tamaño supera el límite práctico de un repositorio Git.

<hr>

## Estructura del proyecto

| Ruta | Contenido |
|---|---|
| `README.md` | Presentación del proyecto |
| `LICENSE` | Licencia del código propio y aviso de terceros |
| `CONTRIBUTING.md` | Normas de colaboración |
| `AGENTS.md` | Reglas internas de trabajo por fases |
| `docs/CHANGELOG.md` | Historial de versiones |
| `docs/architecture.md` | Arquitectura del sistema y del build |
| `docs/features.md` | Características y estado de traducción |
| `docs/applications.md` | Aplicaciones confirmadas |
| `docs/installation.md` | Guía de ISO, VM y modo Live |
| `docs/troubleshooting.md` | Problemas conocidos |
| `docs/roadmap.md` | Estado y tareas pendientes |
| `profiles/perfil-wayland/` | Perfil Archiso: `profiledef.sh`, paquetes y `airootfs` |
| `configs/wayland/` | Copias legibles de configuraciones del escritorio |
| `vendor/sea-shell/` | Interfaz Sea Shell, licencia MIT conservada |
| `scripts/` | `build.sh`, `dev-setup.sh`, `personaliza.py`, `sync-ui.sh` |
| `assets/logos/` | Logotipo e insignia del proyecto |
| `assets/wallpapers/` | Fondo de bienvenida |
| `out/` | ISO generada; ignorada por Git |

<hr>

## Estado del desarrollo

| Elemento | Estado |
|---|---|
| ISO Wayland | Completado |
| Arranque en VM con `noapic` | Completado |
| Hyprland y atajos | Completado |
| Sea Shell integrado | Completado |
| Identidad violeta | Completado |
| Escala automática | Completado |
| Traducción del escritorio | En desarrollo |
| ISO con los últimos cambios | Pendiente de reconstrucción |
| Prueba en VM de la ISO final | En revisión |
| Edición X11 | Pendiente |
| Instalador propio | Pendiente |
| Hardware real | Pendiente |

<hr>

## Actualizaciones

El historial completo está en `docs/CHANGELOG.md`. La versión actual de
desarrollo es `2026.11.24-DIAGFIX2`; la primera entrega pública propuesta es
`v0.1.0`, todavía no publicada.

<hr>

## Problemas conocidos

- VirtualBox necesita la entrada «SUSEJ (VirtualBox)» con `noapic`.
- Los botones de energía requieren mantener pulsado (~750 ms).
- Quedan cientos de cadenas de la interfaz en inglés.
- Los recursos gráficos históricos y `personaliza.py` todavía usan cian
  `#00E5FF` mientras la interfaz usa violeta `#a855f7`.
- No hay instalador gráfico ni pruebas documentadas en hardware real.

Detalles en `docs/troubleshooting.md`.

<hr>

## Próximas funciones

Véase `docs/roadmap.md`: terminar la traducción, unificar eslogan y paleta,
reconstruir y probar la ISO definitiva, publicar el repositorio y decidir el
alojamiento de la ISO.

<hr>

## Contribuciones

Lee `CONTRIBUTING.md`. Resumen: una fase a la vez, verificar antes de avanzar,
no reconstruir la ISO sin permiso, conservar los créditos de Sea Shell y no
traducir claves IPC ni rutas.

<hr>

## Licencia y créditos

- Código, scripts, servicios y documentación propios de SUSEJ OS:
  **GPL-3.0-or-later**, salvo indicación contraria en cada archivo.
- Interfaz `vendor/sea-shell/`: **MIT**, Copyright 2026 MiyukiVigil.
  Crédito y licencia conservados en `vendor/sea-shell/LICENSE`.
- Paquetes de Arch Linux dentro de la ISO: sus propias licencias, distribuidas
  en `/usr/share/licenses/` y `/usr/share/doc/` del sistema.

El logotipo es una propuesta gráfica del proyecto basada en el monograma S
registrado en `docs/DECISIONES.md`. No se presenta como marca registrada.

<hr>

<div align="center">

SUSEJ OS — Simple, libre y muy tuyo.

</div>
