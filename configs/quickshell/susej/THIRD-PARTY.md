> SUSEJ se distribuye bajo **GPL-3.0-or-later** (ver `LICENSE` en la raíz del proyecto). Esta lista recoge lo que viene de terceros y conserva su propia licencia.

# Código y recursos de terceros en susej-shell

| Origen | Licencia | Uso en SUSEJ |
|---|---|---|
| [MC-shell](https://github.com/Wglly/MC-shell) — © 2026 MC-shell contributors | MIT | `services/Stats.qml` deriva de `services/Stats.qml` (muestreo de /proc). Patrón de dispatch Lua `hl.dsp.*` de `services/Compositor.qml`. |
| [MacShell](https://github.com/0-ss/MacShell) — © 2026 Rickky | MIT | Referencia para el dock y el efecto cristal (etapa 2). No se copió código. |
| Prism Shell, teashopmanager/quickshell | Sin licencia | **Solo inspiración visual. No se copió código.** |
| Inter (rsms) | SIL OFL 1.1 | Tipografía (paquete `inter-font`). |
| [Michroma](https://github.com/googlefonts/Michroma-font) — © 2011 The Michroma Project Authors | SIL OFL 1.1 (`assets/fonts/Michroma-OFL.txt`) | Reloj «Geométrico». Archivo sin modificar. |
| Symbols Nerd Font | MIT | Iconos (paquete `ttf-nerd-fonts-symbols`). |

## Datos en línea

| Origen | Licencia | Uso en SUSEJ |
|---|---|---|
| [Open-Meteo](https://open-meteo.com/) — Weather data by Open-Meteo.com | Datos [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/); API gratuita para uso no comercial | Widget del clima (`services/Weather.qml`) y búsqueda de ciudades (geocodificación con datos de [GeoNames](https://www.geonames.org/), CC BY 4.0). Los datos se muestran redondeados. |

## Fondos de pantalla y logo (obras originales de SUSEJ, CC0 / dominio público)

| Archivo | Generado por |
|---|---|
| `assets/wallpapers/susej-noche.png` | `assets/wallpapers/generar-noche.py` (raíz del proyecto) |
| `assets/wallpapers/susej-rojo.png` | `assets/wallpapers/generar-anime.py` (raíz del proyecto) |
| `assets/wallpapers/susej-azul.png` | `assets/wallpapers/generar-anime.py` |
| `assets/wallpapers/susej-verde.png` | `assets/wallpapers/generar-anime.py` |
| `assets/wallpapers/susej-amarillo.png` | `assets/wallpapers/generar-anime.py` |
| `assets/wallpapers/susej-violeta.png` | `assets/wallpapers/generar-anime.py` |
| `assets/wallpapers/susej-naranja.png` | `assets/wallpapers/generar-anime.py` |
| `assets/wallpapers/susej-rosa.png` | `assets/wallpapers/generar-anime.py` |
| `assets/susej-logo.svg` | Dibujado a mano (SVG) |

Los generadores solo usan la biblioteca estándar de Python; el SVG resultante se convierte a
PNG con `rsvg-convert`. Ninguno usa imágenes de terceros.

---
Texto MIT de MC-shell (copia literal de su `LICENSE`, comprobada el 2026-12-01):

Copyright (c) 2026 MC-shell contributors

MC-shell is an independent, Minecraft-inspired desktop shell.  Its layout and
interaction model were informed by two MIT-licensed Quickshell projects:

  * quickshell-niri — Copyright (c) 2025 The Ink Serpent
    https://github.com/imiric/quickshell-niri
  * anomshell — Copyright (c) 2025 atif-1402
    https://github.com/atif-1402/anomshell

Their MIT license texts apply to any portion of this repository that derives
from them; the same permissions are granted for the whole work below.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
