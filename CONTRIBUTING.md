# Contribuir a SUSEJ OS

Gracias por tu interés. Este documento explica cómo colaborar sin poner en
riesgo la ISO ni el sistema de construcción.

## Principios

- Una fase a la vez. No mezcles cambios funcionales, visuales y de documentación en la misma entrega sin describirlos por separado.
- Verifica antes de avanzar. Todo cambio en la interfaz se valida con `qmllint` y, si es posible, en la VM `SUSEJ-Wayland-Test`.
- Norompas la ISO. No se reconstruye sin autorización explícita del mantenedor.
- Respeta la identidad. El nombre `SUSEJ OS`, el acento violeta `#a855f7` y los créditos de Sea Shell no se cambian sin consulta.

## Cómo empezar

1. Haz un fork del repositorio.
2. Crea una rama descriptiva, por ejemplo `docs/mejora-readme` o `ui/parche-menu`.
3.lee `AGENTS.md` y `docs/DECISIONES.md` antes de tocar archivos funcionales.
4. Haz cambios pequeños y documentados.

## Cambios en la documentación

- Idioma: español técnico, conservando los nombres oficiales de comandos, paquetes y tecnologías.
- No afirmes que una función está traducida o probada sin verificarlo.
- Si añades capturas, deben ser reales de SUSEJ OS.

## Cambios en la interfaz (Sea Shell)

- Trabaja en `vendor/sea-shell/ui/`.
- Sincroniza con `sh scripts/sync-ui.sh`.
- Valida con `qmllint` los QML modificados.
- Conserva `vendor/sea-shell/LICENSE` y el crédito a MiyukiVigil.
- No traduzcas cadenas usadas como identificadores, claves IPC, rutas ni comparaciones de código.

## Cambios en la ISO

- No modifiques `hyprland.lua`, los atajos ni el arranque sin autorización.
- No instales paquetes nuevos sin verificarlos con `pacman -Si`.
- No borres respaldos ni archivos de construcción sin revisarlos.

## Commits

Usa mensajes cortos y descriptivos, por ejemplo:

```
docs: añadir guía de instalación
ui: traducir menú de energía al español
build: corregir permisos de locale.gen
```

## Problemas y sugerencias

Abre un issue con:

- Qué esperabas que ocurriera.
- Qué ocurrió realmente.
- Comandos ejecutados y salida relevante.
- Versión de la ISO y entorno (VM, hardware real, resolución).

No incluyas tokens, contraseñas ni datos personales en issues.
