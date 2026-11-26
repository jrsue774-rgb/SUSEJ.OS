# Resolución de problemas

## La VM muestra `IO-APIC + timer doesn't work!`

Causa conocida en VirtualBox. Arranca con la entrada **«SUSEJ (VirtualBox)»**,
que añade `noapic`. La entrada por defecto se deja limpia a propósito.

## Llega a tty1 pero no aparece el escritorio

Hyprland se lanza desde `/root/.zprofile` sin `exec`. Si falla, queda la consola.
Revisa:

```bash
cat /tmp/hyprland.log
journalctl -b -p warning | tail -60
```

Si la compartida `susej_compartido` está montada, el servicio `susej-diag`
guarda ambos datos en `/media/susej_compartido/susej-diag.txt`.

## Pantalla negra o parpadeos en VirtualBox

La configuración usa renderizado por software:

- `MESA_LOADER_DRIVER_OVERRIDE=llvmpipe`
- `LIBGL_ALWAYS_SOFTWARE=1`
- `WLR_RENDERER_ALLOW_SOFTWARE=1`
- `WLR_NO_HARDWARE_CURSORS=1`
- `Hyprland --i-am-really-stupid`

Si aun así falla, se puede probar:

```bash
env QT_QUICK_BACKEND=software qs -c sea-shell
```

## La interfaz se ve demasiado grande o pequeña

La escala es automática. Para fijarla, edita `/root/.config/sea-shell/appearance.json`:

```json
{ "scale": 0.75 }
```

Valores orientativos: `1.0` = 100 %, `0.8` = 80 %, `0.6` = 60 %.
El intervalo admitido es 0.6–2.0. Reinicia con:

```bash
qs -c sea-shell ipc call shell restart
```

## Los botones de Apagar/Reiniciar/Cerrar sesión parecen no responder

Por diseño en Sea Shell son acciones de «mantener pulsado» (~750 ms).
El texto visible lo indica: «Mantén pulsado para …». `Bloquear` y `Suspender`
sí actúan con un clic.

## El centro de control no muestra todas las opciones

Los paneles tienen límite de altura según la pantalla y barra de desplazamiento
cuando hace falta. Si falta contenido, baja la resolución o fija `scale` a un
valor menor y reinicia la shell.

## Tablero o paneles recortados en resoluciones pequeñas

Comprueba `appearance.json`:

- `edge`: `top`, `bottom`, `left` o `right`.
- `scale`: `"auto"` o un número.

El script `ui-patch/set-edge.sh` cambia `edge` y reinicia la shell.

## Cian en lugar de violeta

El acento se lee de `/root/.config/sea-shell/appearance.json`. Si existe un
archivo anterior con `"accent": "#63c7dd"` o matugen activo, sobrescribe el
valor por defecto `#a855f7`. Ajusta:

```json
{ "accent": "#a855f7", "matugen": false }
```

## No se ve la carpeta compartida

En la VM de prueba:

```bash
modprobe vboxsf 2>/dev/null
mount -t vboxsf susej_compartido /media/susej_compartido
```

El nombre de la compartida es `susej_compartido` y en el anfitrión corresponde
a `D:\susej_compartido`.

## Build de ISO fallido

- Si aparece `target not found: locales`: el paquete ya no existe; `locale-gen`
  lo aporta `glibc` y se genera con `susej-locale.service`.
- Si `work/` queda con `proc` montado, el error menciona `mksquashfs` leyendo
  `/proc`. Desmonta y elimina `work/` antes de reintentar.
- Si falla un paquete por 404, revisa el mirror; no se ejecuta `pacman -Syu`
  automáticamente.

## Limitaciones conocidas

- No hay instalador gráfico propio.
- No se han documentado pruebas en hardware real.
- Quedan cientos de cadenas de la interfaz en inglés.
- `personaliza.py` usa `swaybg`/`feh` y una paleta cian heredada; no refleja
  la configuración actual de la ISO.
