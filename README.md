# susej

Distribución Linux personalizada basada en Arch Linux, construida con Archiso.

## Estado actual

Fase 0 del plan: estructura del repositorio y perfiles de Archiso copiados.

## Estructura

- `profiles/perfil-wayland`: perfil Archiso para la edición Hyprland.
- `profiles/perfil-x11`: perfil Archiso para la edición i3.
- `configs/common`, `configs/wayland`, `configs/x11`: configuraciones compartidas y por edición.
- `assets/logos`, `assets/wallpapers`, `assets/icons`: identidad visual.
- `scripts`: `build.sh`, `dev-setup.sh`, `personaliza.py`.
- `docs`: plan, changelog y decisiones.
- `tests`: checklist de pruebas en VirtualBox.

## Construcción (pendiente de autorización)

```bash
./scripts/build.sh perfil-wayland
./scripts/build.sh perfil-x11
```

## Reglas

No instalar sobre el disco físico durante el desarrollo. No modificar particiones ni formatear discos. Toda prueba se hace primero en VirtualBox.
