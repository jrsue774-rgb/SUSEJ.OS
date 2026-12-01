#!/usr/bin/env python3
"""SUSEJ — genera el fondo original «Noche SUSEJ» (SVG procedural, sin recursos externos).

Paisaje nocturno: cielo con estrellas, luna, montañas nevadas, pagoda iluminada,
torii, cerezo en primer plano y lago con reflejos. Solo biblioteca estándar.

Uso:  python3 generar-noche.py salida.svg   →   rsvg-convert -w 2560 salida.svg -o noche.png
Licencia: CC0 / dominio público (obra original del proyecto SUSEJ).
"""
import math
import random
import sys

W, H = 2560, 1440
HORIZON = 1010          # línea del agua
rnd = random.Random(1185)   # semilla fija → imagen reproducible

out = []
add = out.append


def ridge(y_base, amp, rough, step, seed_off=0.0, peaks=()):
    """Silueta de montaña: suma de senos + picos gaussianos. Devuelve lista de (x, y)."""
    pts = []
    for x in range(-20, W + 40, step):
        y = y_base
        y -= amp * 0.35 * math.sin(x / 310.0 + seed_off)
        y -= amp * 0.20 * math.sin(x / 127.0 + seed_off * 2.1)
        y -= rough * math.sin(x / 41.0 + seed_off * 3.7) * math.sin(x / 17.0)
        for (px, ph, pw) in peaks:
            y -= ph * math.exp(-((x - px) / pw) ** 2)
        y += rnd.uniform(-rough, rough) * 0.5
        pts.append((x, y))
    return pts


def poly(pts, bottom=HORIZON + 2):
    d = "M-20,%d " % bottom + " ".join("L%.1f,%.1f" % p for p in pts) + " L%d,%d Z" % (W + 40, bottom)
    return d


# ---------------------------------------------------------------- defs
add(f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">')
add('''<defs>
  <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#01030c"/>
    <stop offset="0.35" stop-color="#060d33"/>
    <stop offset="0.62" stop-color="#1a1a63"/>
    <stop offset="0.78" stop-color="#3b1d6e"/>
    <stop offset="0.86" stop-color="#6b1f5e"/>
    <stop offset="1" stop-color="#14082a"/>
  </linearGradient>
  <radialGradient id="moon" cx="0.42" cy="0.40" r="0.62">
    <stop offset="0" stop-color="#f4f7ff"/>
    <stop offset="0.55" stop-color="#b9c8ff"/>
    <stop offset="0.85" stop-color="#7486e0"/>
    <stop offset="1" stop-color="#4a52b8"/>
  </radialGradient>
  <radialGradient id="halo">
    <stop offset="0" stop-color="#8fb0ff" stop-opacity="0.55"/>
    <stop offset="0.45" stop-color="#4b5fe0" stop-opacity="0.18"/>
    <stop offset="1" stop-color="#2a2a9a" stop-opacity="0"/>
  </radialGradient>
  <radialGradient id="redglow">
    <stop offset="0" stop-color="#ff2650" stop-opacity="0.55"/>
    <stop offset="1" stop-color="#ff2650" stop-opacity="0"/>
  </radialGradient>
  <radialGradient id="violetglow">
    <stop offset="0" stop-color="#9b3dff" stop-opacity="0.45"/>
    <stop offset="1" stop-color="#9b3dff" stop-opacity="0"/>
  </radialGradient>
  <linearGradient id="far" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#8a9cf0"/>
    <stop offset="0.18" stop-color="#4d58b8"/>
    <stop offset="1" stop-color="#1c1f5e"/>
  </linearGradient>
  <linearGradient id="mid" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#3a3f9a"/>
    <stop offset="1" stop-color="#11133f"/>
  </linearGradient>
  <linearGradient id="near" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#161a52"/>
    <stop offset="1" stop-color="#05061a"/>
  </linearGradient>
  <linearGradient id="water" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#1b1450"/>
    <stop offset="0.4" stop-color="#0a0b2e"/>
    <stop offset="1" stop-color="#020310"/>
  </linearGradient>
  <linearGradient id="mist" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#9aa8ff" stop-opacity="0"/>
    <stop offset="0.5" stop-color="#a7a0ff" stop-opacity="0.22"/>
    <stop offset="1" stop-color="#9aa8ff" stop-opacity="0"/>
  </linearGradient>
  <filter id="blur2" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="2"/></filter>
  <filter id="blur6" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="6"/></filter>
  <filter id="blur18" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="18"/></filter>
  <filter id="blur40" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="40"/></filter>
  <filter id="clouds" x="0" y="0" width="100%" height="100%">
    <feTurbulence type="fractalNoise" baseFrequency="0.0016 0.0055" numOctaves="5" seed="7"/>
    <feColorMatrix type="matrix" values="0 0 0 0 0.55  0 0 0 0 0.55  0 0 0 0 1  0 0 0 2.4 -1.25"/>
    <feGaussianBlur stdDeviation="3"/>
  </filter>
  <filter id="ripple" x="0" y="0" width="100%" height="100%">
    <feTurbulence type="fractalNoise" baseFrequency="0.002 0.09" numOctaves="2" seed="3" result="n"/>
    <feDisplacementMap in="SourceGraphic" in2="n" scale="26" xChannelSelector="R" yChannelSelector="G"/>
    <feGaussianBlur stdDeviation="1.6"/>
  </filter>
  <linearGradient id="cloudfade" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#fff" stop-opacity="0"/><stop offset="0.35" stop-color="#fff" stop-opacity="1"/>
    <stop offset="0.75" stop-color="#fff" stop-opacity="1"/><stop offset="1" stop-color="#fff" stop-opacity="0"/>
  </linearGradient>
  <mask id="cloudmask" maskUnits="userSpaceOnUse" x="0" y="420" width="2560" height="560"><rect x="0" y="420" width="2560" height="560" fill="url(#cloudfade)"/></mask>
  <clipPath id="moonclip"><circle cx="1690" cy="400" r="290"/></clipPath>
</defs>''')

# ---------------------------------------------------------------- escena (se refleja después)
scene = []
S = scene.append

S(f'<rect width="{W}" height="{HORIZON}" fill="url(#sky)"/>')
# resplandores de nebulosa
S('<ellipse cx="900" cy="230" rx="700" ry="260" fill="url(#violetglow)" filter="url(#blur40)" opacity="0.7"/>')
S('<ellipse cx="1180" cy="120" rx="420" ry="180" fill="url(#redglow)" filter="url(#blur40)" opacity="0.6"/>')
S('<ellipse cx="2200" cy="860" rx="600" ry="200" fill="url(#redglow)" filter="url(#blur40)" opacity="0.55"/>')

# estrellas
for _ in range(520):
    x, y = rnd.uniform(0, W), rnd.uniform(0, HORIZON * 0.78) ** 1.0
    r = rnd.choice([0.6, 0.8, 0.9, 1.1, 1.4, 1.9])
    o = rnd.uniform(0.35, 1.0) * (1 - y / HORIZON * 0.6)
    col = rnd.choice(["#ffffff", "#dfe6ff", "#c5d2ff", "#ffd9e6"])
    S(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r}" fill="{col}" opacity="{o:.2f}"/>')
for _ in range(14):   # estrellas brillantes con destello
    x, y = rnd.uniform(0, W), rnd.uniform(20, 560)
    S(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="7" fill="#cfe0ff" opacity="0.35" filter="url(#blur6)"/>'
      f'<circle cx="{x:.0f}" cy="{y:.0f}" r="1.8" fill="#ffffff"/>')

# luna
S('<circle cx="1690" cy="400" r="620" fill="url(#halo)"/>')
S('<circle cx="1690" cy="400" r="290" fill="url(#moon)"/>')
S('<g clip-path="url(#moonclip)" opacity="0.55">')
for _ in range(70):
    a, d = rnd.uniform(0, 2 * math.pi), rnd.uniform(0, 280) ** 0.9 * 1.6
    cx, cy = 1690 + math.cos(a) * min(d, 285), 400 + math.sin(a) * min(d, 285)
    r = rnd.choice([4, 6, 8, 11, 15, 22, 34])
    S(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{r}" fill="#5b67c4" opacity="{rnd.uniform(0.25, 0.6):.2f}" filter="url(#blur2)"/>'
      f'<circle cx="{cx - r * 0.25:.0f}" cy="{cy - r * 0.25:.0f}" r="{r * 0.8:.1f}" fill="none" stroke="#e8eeff" stroke-width="1" opacity="0.08"/>')
for (mx, my, mr) in [(1600, 330, 85), (1780, 470, 110), (1720, 300, 50), (1590, 500, 60)]:   # mares
    S(f'<circle cx="{mx}" cy="{my}" r="{mr}" fill="#5560c0" opacity="0.35" filter="url(#blur18)"/>')
S('</g>')
S('<circle cx="1690" cy="400" r="292" fill="none" stroke="#dbe4ff" stroke-width="3" opacity="0.5" filter="url(#blur2)"/>')

# nubes iluminadas
S(f'<g mask="url(#cloudmask)"><rect x="0" y="420" width="{W}" height="560" filter="url(#clouds)" opacity="0.5"/></g>')
S('<ellipse cx="500" cy="760" rx="700" ry="90" fill="#b6a8ff" opacity="0.10" filter="url(#blur40)"/>')

# montañas: lejanas (nevadas), medias, cercanas
far_pts = ridge(800, 160, 14, 6, 0.4, peaks=((640, 330, 150), (1150, 210, 120), (1460, 160, 160), (2250, 260, 170)))
S(f'<path d="{poly(far_pts)}" fill="url(#far)"/>')
# nieve: trazo claro en la cresta
S('<path d="' + "M" + " L".join("%.1f,%.1f" % p for p in far_pts) +
  '" fill="none" stroke="#dfe6ff" stroke-width="3" opacity="0.3" filter="url(#blur2)"/>')
S(f'<rect x="0" y="760" width="{W}" height="260" fill="url(#mist)"/>')
mid_pts = ridge(900, 90, 10, 6, 2.2, peaks=((300, 120, 220), (980, 70, 160), (1900, 150, 260)))
S(f'<path d="{poly(mid_pts)}" fill="url(#mid)"/>')
near_pts = ridge(975, 40, 6, 5, 5.0, peaks=((2150, 190, 300), (120, 60, 160)))
S(f'<path d="{poly(near_pts)}" fill="url(#near)"/>')

# pinos en la colina derecha
for _ in range(90):
    x = rnd.uniform(1720, W)
    base = min(p[1] for p in near_pts if abs(p[0] - x) < 6) + rnd.uniform(4, 40)
    h = rnd.uniform(28, 70)
    w = h * 0.32
    S(f'<path d="M{x:.0f},{base - h:.0f} L{x - w:.0f},{base:.0f} L{x + w:.0f},{base:.0f} Z" fill="#05061a"/>')


# pagoda (5 tejados) iluminada
def pagoda(cx, base, scale):
    g = []
    tiers = 5
    y = base
    width = 190 * scale
    for i in range(tiers):
        hb = 46 * scale * (1 - i * 0.07)
        wb = width * (1 - i * 0.13)
        # cuerpo con ventanas rojas
        g.append(f'<rect x="{cx - wb / 2:.0f}" y="{y - hb:.0f}" width="{wb:.0f}" height="{hb:.0f}" fill="#120a22"/>')
        nwin = max(3, int(5 - i * 0.5))
        for k in range(nwin):
            wx = cx - wb / 2 + (k + 0.5) * wb / nwin - 6 * scale
            g.append(f'<rect x="{wx:.0f}" y="{y - hb * 0.78:.0f}" width="{12 * scale:.0f}" height="{hb * 0.55:.0f}" fill="#ff2d55"/>')
        g.append(f'<rect x="{cx - wb / 2:.0f}" y="{y - hb * 0.85:.0f}" width="{wb:.0f}" height="{hb * 0.7:.0f}" fill="#ff2650" opacity="0.35" filter="url(#blur6)"/>')
        y -= hb
        # tejado curvo
        rw = wb * 0.78 + 40 * scale
        rh = 30 * scale
        g.append(f'<path d="M{cx - rw:.0f},{y + 4 * scale:.0f} Q{cx - rw * 0.55:.0f},{y - rh * 0.2:.0f} {cx - wb * 0.35:.0f},{y - rh:.0f} '
                 f'L{cx + wb * 0.35:.0f},{y - rh:.0f} Q{cx + rw * 0.55:.0f},{y - rh * 0.2:.0f} {cx + rw:.0f},{y + 4 * scale:.0f} Z" fill="#0b0618"/>')
        g.append(f'<path d="M{cx - rw:.0f},{y + 4 * scale:.0f} Q{cx - rw * 0.55:.0f},{y - rh * 0.2:.0f} {cx - wb * 0.35:.0f},{y - rh:.0f}" '
                 f'fill="none" stroke="#ff3b62" stroke-width="{2.4 * scale:.1f}" opacity="0.8"/>')
        g.append(f'<path d="M{cx + wb * 0.35:.0f},{y - rh:.0f} Q{cx + rw * 0.55:.0f},{y - rh * 0.2:.0f} {cx + rw:.0f},{y + 4 * scale:.0f}" '
                 f'fill="none" stroke="#ff3b62" stroke-width="{2.4 * scale:.1f}" opacity="0.8"/>')
        y -= rh
    # aguja
    g.append(f'<rect x="{cx - 3 * scale:.0f}" y="{y - 90 * scale:.0f}" width="{6 * scale:.0f}" height="{90 * scale:.0f}" fill="#0b0618"/>')
    for k in range(5):
        g.append(f'<ellipse cx="{cx:.0f}" cy="{y - 18 * scale - k * 15 * scale:.0f}" rx="{10 * scale:.0f}" ry="{3 * scale:.0f}" fill="#0b0618"/>')
    return "".join(g)


S('<ellipse cx="2020" cy="760" rx="260" ry="300" fill="url(#redglow)" filter="url(#blur40)" opacity="0.8"/>')
S(pagoda(2020, 905, 1.0))
# escalera y plataforma
S('<path d="M1890,905 L2150,905 L2190,930 L1850,930 Z" fill="#0a0716"/>')
for k in range(9):
    S(f'<rect x="{1900 - k * 9}" y="{930 + k * 9}" width="{80 + k * 6}" height="5" fill="#140c26"/>')
# faroles a lo largo de la orilla
for k in range(16):
    x = 1300 + k * 70 + rnd.uniform(-10, 10)
    col = "#ff2d55" if k % 3 else "#5b8cff"
    S(f'<circle cx="{x:.0f}" cy="{HORIZON - 8}" r="10" fill="{col}" opacity="0.6" filter="url(#blur6)"/>'
      f'<circle cx="{x:.0f}" cy="{HORIZON - 8}" r="2.6" fill="#ffd6e0"/>')
# ciudad/aldea lejana: luces pequeñas
for _ in range(80):
    x = rnd.uniform(700, 1700)
    y = HORIZON - rnd.uniform(2, 26)
    S(f'<rect x="{x:.0f}" y="{y:.0f}" width="3" height="2" fill="{rnd.choice(["#ff4d6d", "#8fb0ff", "#ffb3c1"])}" opacity="0.8"/>')

# torii en el agua (se refleja junto con la escena)
tx, ty = 1240, HORIZON + 6
S(f'<g fill="#e3173f"><rect x="{tx - 70}" y="{ty - 150}" width="13" height="150"/><rect x="{tx + 57}" y="{ty - 150}" width="13" height="150"/>'
  f'<rect x="{tx - 92}" y="{ty - 128}" width="184" height="10"/>'
  f'<path d="M{tx - 112},{ty - 158} Q{tx},{ty - 150} {tx + 112},{ty - 158} L{tx + 104},{ty - 146} Q{tx},{ty - 140} {tx - 104},{ty - 146} Z"/></g>')
S(f'<rect x="{tx - 100}" y="{ty - 170}" width="200" height="180" fill="#ff1f4b" opacity="0.18" filter="url(#blur18)"/>')

scene_svg = "".join(scene)

# ---------------------------------------------------------------- composición
add(f'<g id="scene">{scene_svg}</g>')
# agua + reflejo invertido y ondulado
add(f'<rect x="0" y="{HORIZON}" width="{W}" height="{H - HORIZON}" fill="url(#water)"/>')
add(f'<g filter="url(#ripple)" opacity="0.55"><g transform="translate(0,{2 * HORIZON}) scale(1,-1)">{scene_svg}</g></g>')
add(f'<rect x="0" y="{HORIZON}" width="{W}" height="{H - HORIZON}" fill="url(#water)" opacity="0.45"/>')
# reflejo de la luna: columna de destellos
for k in range(46):
    y = HORIZON + 12 + k * 9
    w = rnd.uniform(30, 160) * (1 + k / 40)
    S2 = f'<rect x="{1690 - w / 2:.0f}" y="{y}" width="{w:.0f}" height="2.4" fill="#cdd8ff" opacity="{max(0.08, 0.6 - k / 70):.2f}"/>'
    add(S2)
# reflejos rojos de la pagoda
for k in range(30):
    y = HORIZON + 10 + k * 12
    w = rnd.uniform(20, 120)
    x = 2020 + rnd.uniform(-90, 90)
    add(f'<rect x="{x - w / 2:.0f}" y="{y}" width="{w:.0f}" height="2.2" fill="#ff2d55" opacity="{max(0.06, 0.55 - k / 50):.2f}"/>')
add(f'<rect x="0" y="{HORIZON - 30}" width="{W}" height="70" fill="url(#mist)" opacity="0.8"/>')

# primer plano: roca y cerezo a la izquierda
add('<path d="M-20,1440 L-20,1010 Q120,960 260,1000 Q420,1040 560,1120 Q700,1180 820,1300 L900,1440 Z" fill="#03040f"/>')
add('<path d="M-20,1010 Q120,960 260,1000 Q420,1040 560,1120" fill="none" stroke="#3a3f9a" stroke-width="3" opacity="0.5"/>')


def branch(x, y, ang, length, width, depth, acc):
    if depth == 0 or length < 8:
        acc.append((x, y))
        return
    x2 = x + math.cos(ang) * length
    y2 = y + math.sin(ang) * length
    add(f'<path d="M{x:.0f},{y:.0f} L{x2:.0f},{y2:.0f}" stroke="#05030c" stroke-width="{width:.1f}" stroke-linecap="round"/>')
    for _ in range(rnd.choice([2, 2, 3])):
        branch(x2, y2, ang + rnd.uniform(-0.65, 0.65), length * rnd.uniform(0.62, 0.8), width * 0.66, depth - 1, acc)


tips = []
branch(140, 1010, -1.25, 230, 30, 7, tips)
branch(160, 1000, -0.55, 200, 22, 7, tips)
# flores: nubes de pétalos rosa/rojo
for (x, y) in tips:
    for _ in range(6):
        px, py = x + rnd.gauss(0, 28), y + rnd.gauss(0, 20)
        r = rnd.uniform(5, 16)
        col = rnd.choice(["#ff2d6f", "#ff4f8b", "#e0164f", "#ff7aa8", "#c2124a"])
        add(f'<circle cx="{px:.0f}" cy="{py:.0f}" r="{r:.1f}" fill="{col}" opacity="{rnd.uniform(0.55, 0.95):.2f}"/>')
add('<g filter="url(#blur18)" opacity="0.5">' + "".join(
    f'<circle cx="{x:.0f}" cy="{y:.0f}" r="34" fill="#ff2d6f"/>' for (x, y) in tips[::3]) + '</g>')
# pétalos cayendo
for _ in range(70):
    x, y = rnd.uniform(0, 1500), rnd.uniform(150, 1400)
    add(f'<ellipse cx="{x:.0f}" cy="{y:.0f}" rx="4" ry="2" fill="#ff4f8b" opacity="{rnd.uniform(0.3, 0.8):.2f}" '
        f'transform="rotate({rnd.uniform(0, 180):.0f} {x:.0f} {y:.0f})"/>')

# viñeta
add(f'<radialGradient id="vig" cx="0.5" cy="0.5" r="0.75"><stop offset="0.6" stop-color="#000" stop-opacity="0"/>'
    f'<stop offset="1" stop-color="#000" stop-opacity="0.55"/></radialGradient><rect width="{W}" height="{H}" fill="url(#vig)"/>')
add('</svg>')

with open(sys.argv[1] if len(sys.argv) > 1 else "noche.svg", "w") as f:
    f.write("\n".join(out))
