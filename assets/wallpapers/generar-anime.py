#!/usr/bin/env python3
"""SUSEJ — genera 7 fondos originales de ambiente anime, uno por color (SVG procedural).

Paisajes nocturnos y crepusculares, sin personajes ni recursos externos:
  rojo      — torii carmesí bajo una luna roja, mar de nubes y brasas
  azul      — ciudad neón bajo la lluvia, calle mojada con reflejos
  verde     — aurora sobre un bosque de pinos y un lago
  amarillo  — festival de faroles sobre un valle con río y luna dorada
  violeta   — cumbres bajo la Vía Láctea con un santuario iluminado
  naranja   — atardecer sobre el mar con un santuario en un islote
  rosa      — sendero de cerezos hacia un torii, pétalos y luna rosa

Solo biblioteca estándar; semillas fijas → imágenes reproducibles.
Uso:  python3 generar-anime.py carpeta/   →   carpeta/susej-<color>.svg
      rsvg-convert -w 2560 carpeta/susej-rojo.svg -o susej-rojo.png
Licencia: CC0 / dominio público (obra original del proyecto SUSEJ).
"""
import math
import os
import random
import sys

W, H = 2560, 1440


class Svg:
    def __init__(self, seed):
        self.rnd = random.Random(seed)
        self.defs = []
        self.body = []
        self.n = 0

    def uid(self, p):
        self.n += 1
        return "%s%d" % (p, self.n)

    def add(self, s):
        self.body.append(s)

    # ------------------------------------------------------------ definiciones
    def lin(self, stops, x1=0, y1=0, x2=0, y2=1):
        i = self.uid("l")
        st = "".join('<stop offset="%.3f" stop-color="%s" stop-opacity="%.3f"/>' % (o, c, a) for (o, c, a) in norm(stops))
        self.defs.append('<linearGradient id="%s" x1="%s" y1="%s" x2="%s" y2="%s">%s</linearGradient>' % (i, x1, y1, x2, y2, st))
        return "url(#%s)" % i

    def rad(self, stops, cx=0.5, cy=0.5, r=0.5):
        i = self.uid("r")
        st = "".join('<stop offset="%.3f" stop-color="%s" stop-opacity="%.3f"/>' % (o, c, a) for (o, c, a) in norm(stops))
        self.defs.append('<radialGradient id="%s" cx="%s" cy="%s" r="%s">%s</radialGradient>' % (i, cx, cy, r, st))
        return "url(#%s)" % i

    def blur(self, sd):
        i = self.uid("b")
        self.defs.append('<filter id="%s" x="-50%%" y="-50%%" width="200%%" height="200%%"><feGaussianBlur stdDeviation="%s"/></filter>' % (i, sd))
        return "url(#%s)" % i

    def svg(self):
        return ('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d"><defs>%s</defs>%s</svg>'
                % (W, H, W, H, "".join(self.defs), "".join(self.body)))

    # ------------------------------------------------------------ elementos
    def sky(self, stops):
        self.add('<rect width="%d" height="%d" fill="%s"/>' % (W, H, self.lin(stops)))

    def glow(self, cx, cy, r, color, a=1.0, ry=None):
        f = self.rad([(0, color, a), (0.35, color, a * 0.45), (1, color, 0)])
        self.add('<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="%s"/>' % (cx, cy, r, ry or r, f))

    def stars(self, n, ymax, color="#ffffff", seed=0, big=0.04, ymin=0):
        r = random.Random(seed)
        out = []
        for _ in range(n):
            x, y = r.uniform(0, W), ymin + (ymax - ymin) * r.random() ** 1.4
            s = r.choice((0.7, 0.9, 1.1, 1.4, 1.8)) if r.random() > big else r.uniform(2.2, 3.2)
            out.append('<circle cx="%.1f" cy="%.1f" r="%.2f" fill="%s" opacity="%.2f"/>' % (x, y, s, color, r.uniform(0.35, 1)))
            if s > 2.1:   # estrella brillante: cruz de luz
                L = s * r.uniform(5, 9)
                out.append('<path d="M%.1f,%.1f h%.1f M%.1f,%.1f v%.1f" stroke="%s" stroke-width="0.9" opacity="0.55"/>'
                           % (x - L, y, 2 * L, x, y - L, 2 * L, color))
        self.add("<g>%s</g>" % "".join(out))

    def moon(self, cx, cy, r, core, edge, halo, craters=True, halo_r=4.2, seed=7):
        self.glow(cx, cy, r * halo_r, halo, 0.55)
        self.glow(cx, cy, r * 1.9, halo, 0.6)
        self.add('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s"/>' % (cx, cy, r, self.rad([(0, core, 1), (0.75, core, 1), (1, edge, 1)], 0.42, 0.40, 0.65)))
        if craters:
            rr = random.Random(seed)
            for _ in range(14):
                a, d = rr.uniform(0, 6.283), r * 0.78 * math.sqrt(rr.random())
                cr = r * rr.uniform(0.04, 0.16)
                self.add('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" opacity="%.2f"/>'
                         % (cx + d * math.cos(a), cy + d * math.sin(a), cr, edge, rr.uniform(0.12, 0.3)))

    def clouds(self, y, n, color, a, seed, spread=180, thick=26, xr=(0, W), blur=14):
        r = random.Random(seed)
        f = self.blur(blur)
        out = []
        for _ in range(n):
            cx, cy = r.uniform(*xr), y + r.uniform(-spread, spread) * 0.5
            out.append('<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="%s" opacity="%.2f"/>'
                       % (cx, cy, r.uniform(160, 520), r.uniform(thick * 0.5, thick * 1.4), color, a * r.uniform(0.5, 1)))
        self.add('<g filter="%s">%s</g>' % (f, "".join(out)))

    def ridge(self, base, amp, rough, seed, fill, peaks=(), step=8, bottom=H + 5):
        r = random.Random(seed)
        so = r.uniform(0, 10)
        pts = []
        for x in range(-20, W + 40, step):
            y = base - amp * 0.35 * math.sin(x / 310.0 + so) - amp * 0.2 * math.sin(x / 127.0 + so * 2.1)
            y -= rough * math.sin(x / 41.0 + so * 3.7) * math.sin(x / 17.0)
            for (px, ph, pw) in peaks:
                y -= ph * math.exp(-((x - px) / pw) ** 2)
            pts.append((x, y + r.uniform(-rough, rough) * 0.5))
        d = "M-20,%d " % bottom + " ".join("L%.1f,%.1f" % p for p in pts) + " L%d,%d Z" % (W + 40, bottom)
        self.add('<path d="%s" fill="%s"/>' % (d, fill))
        return pts

    def peaks(self, base, spec, fill, snow=None, seed=1):
        """Cumbres afiladas: spec = [(x, altura, anchura)]. Nieve opcional en las cimas."""
        r = random.Random(seed)
        pts = [(-20, base)]
        for (px, ph, pw) in sorted(spec):
            pts += [(px - pw, base - ph * 0.15), (px - pw * 0.35, base - ph * 0.72 + r.uniform(-12, 12)), (px, base - ph),
                    (px + pw * 0.3, base - ph * 0.78 + r.uniform(-12, 12)), (px + pw, base - ph * 0.12)]
        pts.append((W + 20, base))
        d = "M-20,%d " % (H + 5) + " ".join("L%.1f,%.1f" % p for p in pts) + " L%d,%d Z" % (W + 20, H + 5)
        self.add('<path d="%s" fill="%s"/>' % (d, fill))
        for (px, ph, pw) in spec:   # cara en sombra (luz desde la izquierda): da volumen
            t = base - ph
            self.add('<path d="M%.1f,%.1f L%.1f,%.1f L%.1f,%.1f L%.1f,%.1f Z" fill="#000" opacity="0.28"/>'
                     % (px, t, px + pw * 0.3, base - ph * 0.78, px + pw, base - ph * 0.12, px + pw * 0.1, base))
        if snow:
            for (px, ph, pw) in spec:
                t = base - ph
                self.add('<path d="M%.1f,%.1f L%.1f,%.1f L%.1f,%.1f L%.1f,%.1f L%.1f,%.1f Z" fill="%s" opacity="0.85"/>'
                         % (px, t, px + pw * 0.16, t + ph * 0.2, px + pw * 0.05, t + ph * 0.16, px - pw * 0.06, t + ph * 0.23,
                            px - pw * 0.13, t + ph * 0.17, snow))

    def pine(self, x, base, h, color):
        w = h * 0.34
        tiers = 5
        d = ""
        for i in range(tiers):
            ty = base - h + i * h / tiers * 0.95
            tw = w * (0.35 + 0.65 * (i + 1) / tiers)
            d += "M%.1f,%.1f L%.1f,%.1f L%.1f,%.1f Z " % (x, ty, x - tw, ty + h / tiers * 1.5, x + tw, ty + h / tiers * 1.5)
        d += "M%.1f,%.1f h%.1f v%.1f h%.1f Z" % (x - w * 0.06, base - h * 0.1, w * 0.12, h * 0.12, -w * 0.12)
        self.add('<path d="%s" fill="%s"/>' % (d, color))

    def forest(self, base, n, hmin, hmax, color, seed, xr=(-40, W + 40)):
        r = random.Random(seed)
        for _ in range(n):
            self.pine(r.uniform(*xr), base + r.uniform(-8, 14), r.uniform(hmin, hmax), color)

    def torii(self, cx, base, s, color, glow=None):
        if glow:
            self.glow(cx, base - 160 * s, 260 * s, glow, 0.35)
        p = ['<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s"/>' % (cx - 120 * s, base - 300 * s, 22 * s, 300 * s, color),
             '<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s"/>' % (cx + 98 * s, base - 300 * s, 22 * s, 300 * s, color),
             '<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s"/>' % (cx - 150 * s, base - 252 * s, 300 * s, 18 * s, color),
             '<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s"/>' % (cx - 9 * s, base - 300 * s, 18 * s, 50 * s, color),
             '<path d="M%.1f,%.1f Q%.1f,%.1f %.1f,%.1f L%.1f,%.1f Q%.1f,%.1f %.1f,%.1f Z" fill="%s"/>'
             % (cx - 190 * s, base - 318 * s, cx, base - 296 * s, cx + 190 * s, base - 318 * s, cx + 176 * s, base - 296 * s,
                cx, base - 280 * s, cx - 176 * s, base - 296 * s, color),
             '<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s"/>' % (cx - 160 * s, base - 296 * s, 320 * s, 14 * s, color)]
        self.add("".join(p))

    def pagoda(self, cx, base, s, color, light=None, tiers=5):
        out = []
        y = base
        w = 150 * s
        for i in range(tiers):
            hh = 62 * s * (1 - i * 0.06)
            out.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s"/>' % (cx - w * 0.55, y - hh, w * 1.1, hh, color))
            if light:
                for k in range(3):
                    out.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" opacity="0.9"/>'
                               % (cx - w * 0.38 + k * w * 0.3, y - hh * 0.7, w * 0.14, hh * 0.38, light))
            y -= hh
            out.append('<path d="M%.1f,%.1f Q%.1f,%.1f %.1f,%.1f L%.1f,%.1f L%.1f,%.1f Q%.1f,%.1f %.1f,%.1f Z" fill="%s"/>'
                       % (cx - w * 1.15, y - 6 * s, cx - w * 0.6, y + 6 * s, cx - w * 0.5, y + 10 * s, cx + w * 0.5, y + 10 * s,
                          cx + w * 0.6, y + 6 * s, cx + w * 1.15, y - 6 * s, cx, y - 26 * s, color))
            y -= 18 * s
            w *= 0.84
        out.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s"/>' % (cx - 3 * s, y - 90 * s, 6 * s, 90 * s, color))
        for k in range(5):
            out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s"/>' % (cx, y - 18 * s - k * 15 * s, 7 * s, color))
        self.add("".join(out))

    def lantern(self, x, y, s, core, halo, a=1.0):
        self.glow(x, y, 46 * s, halo, 0.45 * a)
        self.add('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="%.1f" fill="%s" opacity="%.2f"/>'
                 % (x - 9 * s, y - 13 * s, 18 * s, 26 * s, 7 * s, core, a))

    def petals(self, n, color, seed, ymin=0, ymax=H, smin=4, smax=11, a=(0.5, 0.95)):
        r = random.Random(seed)
        out = []
        for _ in range(n):
            x, y, s = r.uniform(0, W), r.uniform(ymin, ymax), r.uniform(smin, smax)
            out.append('<ellipse cx="0" cy="0" rx="%.1f" ry="%.1f" fill="%s" opacity="%.2f" transform="translate(%.1f %.1f) rotate(%.0f)"/>'
                       % (s, s * 0.55, color, r.uniform(*a), x, y, r.uniform(0, 180)))
        self.add("<g>%s</g>" % "".join(out))

    def water(self, top, stops):
        self.add('<rect x="0" y="%.1f" width="%d" height="%.1f" fill="%s"/>' % (top, W, H - top, self.lin(stops)))

    def shimmer(self, cx, top, width, color, n, seed, depth=None, a=0.8):
        """Reflejo de una luz sobre el agua: trazos horizontales que se abren hacia abajo."""
        r = random.Random(seed)
        depth = depth or (H - top)
        out = []
        for _ in range(n):
            t = r.random() ** 0.8
            y = top + 6 + t * depth
            w = width * (0.25 + t * 0.9) * r.uniform(0.3, 1)
            x = cx + r.gauss(0, width * 0.18 * (0.4 + t))
            out.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="1.5" fill="%s" opacity="%.2f"/>'
                       % (x - w / 2, y, w, r.uniform(1.6, 3.6), color, a * (1 - t * 0.7) * r.uniform(0.4, 1)))
        self.add("<g>%s</g>" % "".join(out))

    def branch(self, x, y, ang, length, width, depth, color, blossoms, r):
        if depth == 0 or length < 8:
            blossoms.append((x, y))
            return
        x2, y2 = x + math.cos(ang) * length, y + math.sin(ang) * length
        mx, my = (x + x2) / 2 + r.uniform(-length, length) * 0.15, (y + y2) / 2 + r.uniform(-length, length) * 0.15
        self.add('<path d="M%.1f,%.1f Q%.1f,%.1f %.1f,%.1f" stroke="%s" stroke-width="%.1f" fill="none" stroke-linecap="round"/>'
                 % (x, y, mx, my, x2, y2, color, width))
        for k in range(2 if depth > 3 else r.choice((2, 3))):
            self.branch(x2, y2, ang + r.uniform(-0.65, 0.65), length * r.uniform(0.66, 0.8), width * 0.68, depth - 1, color, blossoms, r)
        if r.random() < 0.3:
            blossoms.append((x2, y2))

    def sakura(self, x, base, ang, length, trunk, colors, seed, depth=7, puff=28):
        r = random.Random(seed)
        blossoms = []
        self.branch(x, base, ang, length, trunk, depth, colors[0], blossoms, r)
        out = []
        for (bx, by) in blossoms:
            for _ in range(5):
                out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" opacity="%.2f"/>'
                           % (bx + r.gauss(0, puff), by + r.gauss(0, puff * 0.8), r.uniform(puff * 0.3, puff * 0.75),
                              r.choice(colors[1:]), r.uniform(0.55, 0.95)))
        self.add("<g>%s</g>" % "".join(out))


def norm(stops):
    return [(s[0], s[1], s[2] if len(s) > 2 else 1.0) for s in stops]


# ======================================================================== escenas
def rojo():
    g = Svg(101)
    g.sky([(0, "#0d0206"), (0.45, "#3a0712"), (0.72, "#8f1428"), (0.86, "#d42a3c"), (1, "#ff6a4d")])
    g.stars(260, 760, "#ffd9d9", seed=3)
    g.moon(2010, 470, 230, "#ffd7c9", "#ff4d3d", "#ff2e3f", seed=11, halo_r=3.6)   # a la derecha: el reloj queda libre
    g.clouds(520, 14, "#2a050c", 0.8, seed=5, spread=130, thick=18, xr=(1600, 2560), blur=9)
    g.clouds(400, 10, "#ff7a6a", 0.25, seed=6, spread=120, thick=10, xr=(1600, 2500), blur=6)
    g.ridge(1000, 220, 10, 1, g.lin([(0, "#7a1020"), (1, "#3a0610")]), peaks=((600, 260, 260), (2200, 200, 300)))
    g.ridge(1080, 160, 8, 2, g.lin([(0, "#4a0814"), (1, "#22030a")]), peaks=((1300, 120, 380),))
    g.clouds(1110, 40, "#ff8a7a", 0.35, seed=7, spread=90, thick=30, blur=18)   # mar de nubes
    g.clouds(1180, 30, "#c42438", 0.45, seed=8, spread=80, thick=34, blur=16)
    # colina con escalones hasta el torii
    g.add('<path d="M560,1440 C760,1250 940,1140 1240,1120 C1560,1100 1820,1230 2060,1440 Z" fill="#14020a"/>')
    for i in range(16):
        y = 1440 - i * 20
        w = 260 - i * 9
        g.add('<rect x="%.1f" y="%.1f" width="%.1f" height="6" fill="#3a0812" opacity="0.9"/>' % (1300 - w / 2, y - 6, w))
    g.torii(1300, 1122, 1.05, "#0e0105", glow="#ff3b4a")
    for (x, y) in ((1100, 1190), (1500, 1190), (1010, 1270), (1590, 1270)):
        g.lantern(x, y, 1.2, "#ffb08a", "#ff4a3d")
    g.petals(140, "#ff5a4a", 9, ymin=200, ymax=1440, smin=2.5, smax=6)          # brasas
    g.glow(1280, 1440, 900, "#ff2e3f", 0.18, ry=260)
    return g


def azul():
    g = Svg(202)
    g.sky([(0, "#01040f"), (0.5, "#06183d"), (0.8, "#0c3a7a"), (1, "#1c74d6")])
    g.stars(160, 520, "#cfe4ff", seed=21)
    g.glow(560, 260, 420, "#3d8bff", 0.4)                                    # luna creciente (máscara)
    g.defs.append('<mask id="crec"><circle cx="560" cy="260" r="90" fill="#fff"/><circle cx="604" cy="234" r="84" fill="#000"/></mask>')
    g.add('<circle cx="560" cy="260" r="90" fill="#e6f1ff" mask="url(#crec)"/>')
    r = random.Random(23)
    horizon = 1020

    def layer(n, hmin, hmax, wmin, wmax, base, color, win, wa, neon=0.0):
        x = -40
        while x < W + 40:
            w, h = r.uniform(wmin, wmax), r.uniform(hmin, hmax)
            g.add('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s"/>' % (x, base - h, w, h + 2, color))
            if r.random() < 0.3:
                g.add('<rect x="%.1f" y="%.1f" width="3" height="%.1f" fill="%s"/>' % (x + w / 2, base - h - 60, 60, color))
                g.add('<circle cx="%.1f" cy="%.1f" r="4" fill="#ff4d6d"/>' % (x + w / 2 + 1.5, base - h - 62))
            cols, rows = int(w // 18), int(h // 26)
            out = []
            for cx in range(cols):
                for cy in range(rows):
                    if r.random() < wa:
                        out.append('<rect x="%.1f" y="%.1f" width="9" height="13" fill="%s" opacity="%.2f"/>'
                                   % (x + 8 + cx * 18, base - h + 14 + cy * 26, r.choice(win), r.uniform(0.35, 1)))
            g.add("<g>%s</g>" % "".join(out))
            if neon and r.random() < neon:
                c = r.choice(("#28d7ff", "#3d8bff", "#7fdcff", "#ff4fb4"))
                ny = base - h * r.uniform(0.3, 0.8)
                g.glow(x + w / 2, ny, 120, c, 0.35)
                g.add('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="4" fill="none" stroke="%s" stroke-width="5"/>'
                      % (x + w * 0.2, ny - 40, w * 0.6, 80, c))
                g.add('<rect x="%.1f" y="%.1f" width="%.1f" height="10" rx="3" fill="%s"/>' % (x + w * 0.3, ny - 5, w * 0.4, c))
            x += w + r.uniform(4, 30)

    g.glow(1280, horizon, 1400, "#2a8dff", 0.35, ry=380)
    layer(0, 260, 620, 90, 200, horizon, "#071a3f", ("#3d8bff", "#7fb6ff"), 0.10)
    layer(0, 180, 460, 110, 230, horizon, "#041026", ("#9fd4ff", "#ffffff", "#28d7ff"), 0.22)
    layer(0, 90, 300, 140, 280, horizon + 4, "#020816", ("#ffe9b0", "#9fd4ff", "#28d7ff"), 0.28, neon=0.5)
    # calle mojada: reflejo difuminado de la ciudad
    g.water(horizon, [(0, "#0a2f66"), (0.4, "#041633"), (1, "#01060f")])
    for (cx, c) in ((300, "#28d7ff"), (820, "#3d8bff"), (1400, "#7fdcff"), (1900, "#28d7ff"), (2300, "#ff4fb4")):
        g.shimmer(cx, horizon, 260, c, 70, int(cx), depth=420, a=0.7)
    g.add('<rect x="0" y="%d" width="%d" height="5" fill="#5fb4ff" opacity="0.5"/>' % (horizon, W))
    rain = []
    for _ in range(700):                                                     # lluvia
        x, y, L = r.uniform(-200, W), r.uniform(0, H), r.uniform(30, 80)
        rain.append('<path d="M%.1f,%.1f l%.1f,%.1f" stroke="#a9d2ff" stroke-width="1.4" opacity="%.2f"/>' % (x, y, L * 0.25, L, r.uniform(0.12, 0.4)))
    g.add("<g>%s</g>" % "".join(rain))
    return g


def verde():
    g = Svg(303)
    g.sky([(0, "#010806"), (0.5, "#03241a"), (0.8, "#0a4a33"), (1, "#127a52")])
    g.stars(420, 900, "#e8fff4", seed=31)
    f = g.blur(26)
    r = random.Random(33)
    bands = []
    for k in range(7):                                                       # cortinas de aurora
        y0 = 260 + k * 55
        pts = " ".join("%.1f,%.1f" % (x, y0 + 120 * math.sin(x / 420.0 + k) + 50 * math.sin(x / 170.0 + k * 2)) for x in range(-100, W + 200, 60))
        c = r.choice(("#2bff9a", "#19e08a", "#5dffc0", "#1fcf9f"))
        bands.append('<polyline points="%s" fill="none" stroke="%s" stroke-width="%.0f" opacity="%.2f"/>' % (pts, c, r.uniform(40, 110), r.uniform(0.25, 0.55)))
        bands.append('<polyline points="%s" fill="none" stroke="%s" stroke-width="%.0f" opacity="%.2f" transform="translate(0 %.0f)"/>'
                     % (pts, c, r.uniform(140, 260), r.uniform(0.06, 0.14), r.uniform(80, 160)))
    g.add('<g filter="%s">%s</g>' % (f, "".join(bands)))
    g.peaks(1000, ((420, 420, 300), (1150, 560, 380), (1900, 470, 340), (2420, 380, 260)), g.lin([(0, "#1d5a49"), (1, "#0a2a22")]), snow="#bff5df", seed=34)
    g.ridge(1030, 120, 6, 35, "#06201a", peaks=((800, 80, 300),))
    g.forest(1040, 140, 90, 210, "#03140f", 36)
    horizon = 1050
    g.water(horizon, [(0, "#0f5a40"), (0.5, "#06281d"), (1, "#020c08")])
    g.add('<g filter="%s" opacity="0.5" transform="translate(0 %d) scale(1 -0.5) translate(0 -%d)">%s</g>' % (f, horizon, horizon, "".join(bands)))
    g.shimmer(1280, horizon, 900, "#5dffc0", 120, 37, depth=380, a=0.5)
    g.forest(1480, 22, 380, 620, "#010805", 38, xr=(-80, 420))
    g.forest(1480, 18, 360, 600, "#010805", 39, xr=(2200, 2660))
    # cabaña con luz cálida en la orilla
    g.add('<rect x="1880" y="1010" width="90" height="46" fill="#020c08"/><path d="M1868,1012 L1925,972 L1982,1012 Z" fill="#020c08"/>')
    g.add('<rect x="1900" y="1024" width="16" height="14" fill="#ffd27a"/>')
    g.glow(1908, 1031, 60, "#ffd27a", 0.35)
    return g


def amarillo():
    g = Svg(404)
    g.sky([(0, "#0c0a02"), (0.45, "#2e2506"), (0.75, "#7a6210"), (0.92, "#d4a91c"), (1, "#ffd84a")])
    g.stars(200, 600, "#fff6cc", seed=41)
    g.moon(1900, 380, 170, "#fff8d6", "#ffd23f", "#ffd84a", seed=42, halo_r=4.5)
    g.ridge(930, 200, 8, 43, g.lin([(0, "#6b5510"), (1, "#3a2e08")]), peaks=((500, 220, 300), (2300, 180, 260)))
    g.ridge(1000, 150, 6, 44, g.lin([(0, "#3a2f07"), (1, "#1c1704")]))
    horizon = 1090
    # pueblo: tejados curvos con ventanas encendidas
    r = random.Random(45)
    x = -40
    while x < W:
        w, h = r.uniform(110, 210), r.uniform(70, 150)
        base = horizon - r.uniform(0, 20)
        g.add('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="#120f03"/>' % (x, base - h, w, h + 30))
        g.add('<path d="M%.1f,%.1f Q%.1f,%.1f %.1f,%.1f L%.1f,%.1f Q%.1f,%.1f %.1f,%.1f Z" fill="#120f03"/>'
              % (x - 18, base - h + 6, x + w / 2, base - h - 4, x + w + 18, base - h + 6, x + w * 0.8, base - h - 40,
                 x + w / 2, base - h - 46, x + w * 0.2, base - h - 40))
        for k in range(int(w // 40)):
            if r.random() < 0.7:
                g.add('<rect x="%.1f" y="%.1f" width="16" height="20" fill="#ffd23f" opacity="%.2f"/>' % (x + 14 + k * 40, base - h + 34, r.uniform(0.6, 1)))
        x += w + r.uniform(10, 40)
    g.water(horizon, [(0, "#8a6d12"), (0.35, "#3a2e08"), (1, "#0c0a02")])
    g.shimmer(1900, horizon, 420, "#ffe066", 120, 46, depth=350)
    # faroles que suben: grandes y cerca abajo, pequeños y lejos arriba
    lr = random.Random(47)
    for _ in range(210):
        t = lr.random()
        x = lr.uniform(0, W)
        y = 120 + (horizon - 160) * t
        s = 0.35 + t * 1.25
        g.lantern(x, y, s, lr.choice(("#ffe066", "#ffd23f", "#fff0a0")), "#ffd23f", a=lr.uniform(0.55, 1))
        if y + 60 < horizon and lr.random() < 0.0:
            pass
    for _ in range(60):                                                     # reflejos de faroles
        x = lr.uniform(0, W)
        g.shimmer(x, horizon, 40, "#ffe066", 4, int(x), depth=300, a=0.6)
    return g


def violeta():
    g = Svg(505)
    g.sky([(0, "#05021a"), (0.45, "#1c0b47"), (0.75, "#4a1c8f"), (1, "#8a4ae0")])
    # Vía Láctea: banda diagonal de nebulosa y estrellas finas
    f = g.blur(60)
    g.add('<g filter="%s" transform="rotate(-24 1280 520)"><ellipse cx="1280" cy="520" rx="1700" ry="150" fill="#b77bff" opacity="0.30"/>'
          '<ellipse cx="1100" cy="500" rx="700" ry="90" fill="#ff8ad8" opacity="0.22"/><ellipse cx="1600" cy="560" rx="600" ry="70" fill="#7a5cff" opacity="0.30"/></g>' % f)
    g.add('<g filter="%s" transform="rotate(-24 1280 520)"><ellipse cx="1300" cy="525" rx="1500" ry="22" fill="#12052e" opacity="0.6"/></g>' % g.blur(16))
    r = random.Random(52)
    dots = []
    for _ in range(1600):
        x, y = r.gauss(1280, 900), r.gauss(520, 90)
        a = math.radians(-24)
        X = 1280 + (x - 1280) * math.cos(a) - (y - 520) * math.sin(a)
        Y = 520 + (x - 1280) * math.sin(a) + (y - 520) * math.cos(a)
        dots.append('<circle cx="%.1f" cy="%.1f" r="%.2f" fill="#f3e8ff" opacity="%.2f"/>' % (X, Y, r.uniform(0.5, 1.3), r.uniform(0.3, 0.9)))
    g.add("<g>%s</g>" % "".join(dots))
    g.stars(380, 1000, "#efe2ff", seed=53, big=0.05)
    g.peaks(1060, ((300, 480, 320), (980, 640, 420), (1700, 720, 440), (2350, 520, 330)), g.lin([(0, "#6b3fbf"), (1, "#2a1257")]), snow="#e6d6ff", seed=54)
    g.clouds(1020, 30, "#c9a6ff", 0.28, seed=55, spread=60, thick=30, blur=20)
    g.peaks(1180, ((520, 380, 380), (1400, 300, 420), (2100, 420, 380)), g.lin([(0, "#3a1a7a"), (1, "#170833")]), snow="#bfa4ff", seed=56)
    g.clouds(1190, 26, "#a77bff", 0.25, seed=57, spread=50, thick=26, blur=18)
    g.peaks(1440, ((200, 420, 520), (2400, 460, 520)), "#0b041c", seed=58)
    # santuario iluminado en la cresta central
    g.pagoda(1400, 884, 0.42, "#0b041c", light="#ffd6a0", tiers=3)
    g.glow(1400, 850, 120, "#ffb0e0", 0.35)
    return g


def naranja():
    g = Svg(606)
    g.sky([(0, "#1c0904"), (0.4, "#5a1e0a"), (0.66, "#c24a12"), (0.84, "#ff8a1f"), (1, "#ffc266")])
    horizon = 960
    g.glow(1280, horizon - 40, 900, "#ffb347", 0.5, ry=420)
    g.add('<circle cx="1280" cy="%d" r="230" fill="%s"/>' % (horizon - 60, g.rad([(0, "#fff1c4"), (0.6, "#ffcf66"), (1, "#ff9a2e")])))
    for i in range(6):                                                       # franjas de bruma sobre el sol
        g.add('<rect x="900" y="%d" width="760" height="%d" fill="#c24a12" opacity="0.55"/>' % (horizon - 120 + i * 26, 4 + i * 2))
    g.clouds(420, 22, "#3a1408", 0.9, seed=61, spread=220, thick=28, blur=10)
    g.clouds(400, 18, "#ff9a3c", 0.5, seed=62, spread=200, thick=10, blur=6)
    g.clouds(690, 16, "#5a1e0a", 0.8, seed=63, spread=120, thick=18, blur=8)
    g.clouds(670, 12, "#ffb45c", 0.45, seed=64, spread=110, thick=7, blur=5)
    g.ridge(horizon, 90, 6, 65, "#4a1a0a", peaks=((300, 120, 260), (2300, 140, 300)))
    g.water(horizon, [(0, "#ff9a3c"), (0.25, "#a8400f"), (0.6, "#3a1408"), (1, "#120502")])
    g.shimmer(1280, horizon, 700, "#ffe0a0", 220, 66, depth=480)
    # islote con santuario y pinos
    g.add('<path d="M1700,1010 C1760,900 1840,860 1960,850 C2080,860 2140,920 2190,1010 Z" fill="#160602"/>')
    g.pagoda(1950, 860, 0.5, "#160602", light="#ffcf66", tiers=4)
    for (x, h) in ((1790, 120), (1830, 160), (2110, 140), (2150, 110)):
        g.pine(x, 930, h, "#160602")
    g.torii(1520, 1060, 0.45, "#1c0703")
    g.add('<rect x="1440" y="1058" width="160" height="6" fill="#ffb45c" opacity="0.5"/>')
    r = random.Random(67)
    for _ in range(14):                                                      # aves lejanas
        x, y, s = r.uniform(600, 1900), r.uniform(240, 600), r.uniform(8, 16)
        g.add('<path d="M%.1f,%.1f q%.1f,%.1f %.1f,0 q%.1f,%.1f %.1f,0" stroke="#2a0e05" stroke-width="2.4" fill="none"/>'
              % (x, y, s / 2, -s / 2, s, s / 2, -s / 2, s))
    g.add('<path d="M0,1440 L0,1180 C200,1150 420,1220 620,1300 C700,1340 740,1400 760,1440 Z" fill="#0c0301"/>')
    return g


def rosa():
    g = Svg(707)
    g.sky([(0, "#100414"), (0.45, "#3d0f3a"), (0.75, "#9c2a6e"), (1, "#f06aa6")])
    g.stars(260, 700, "#ffe3f1", seed=71)
    g.moon(1960, 330, 170, "#fff0f6", "#ff9cc8", "#ff7eb6", seed=72, halo_r=4)   # arriba a la derecha, lejos del reloj
    g.ridge(980, 160, 6, 73, g.lin([(0, "#8a2a63"), (1, "#4a1238")]), peaks=((700, 140, 320), (1900, 160, 340)))
    g.clouds(1000, 30, "#ffb3d6", 0.35, seed=74, spread=60, thick=26, blur=18)
    # sendero de escalones hacia el torii
    g.add('<path d="M1080,1440 L1230,1050 L1330,1050 L1480,1440 Z" fill="#2a0a24"/>')
    for i in range(20):
        t = i / 20.0
        y = 1440 - t * 390
        hw = 200 - t * 150
        g.add('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="#4a1640" opacity="0.9"/>' % (1280 - hw, y - 5, 2 * hw, 5 - t * 3))
    g.torii(1280, 1052, 0.62, "#1c0618", glow="#ff7eb6")
    g.add('<path d="M0,1440 L0,1000 C300,1010 700,1060 1090,1100 L1080,1440 Z" fill="#1c0618"/>')
    g.add('<path d="M2560,1440 L2560,1000 C2260,1010 1860,1060 1470,1100 L1480,1440 Z" fill="#1c0618"/>')
    pinks = ("#2a0a24", "#ff7eb6", "#ff9cc8", "#ffc2dc", "#f25c9c")
    g.sakura(260, 1260, -1.2, 260, 34, pinks, 75, depth=7, puff=34)
    g.sakura(560, 1180, -1.85, 170, 22, pinks, 76, depth=6, puff=26)
    g.sakura(2300, 1260, -1.95, 260, 34, pinks, 77, depth=7, puff=34)
    g.sakura(2010, 1180, -1.3, 170, 22, pinks, 78, depth=6, puff=26)
    for (x, y) in ((1010, 1240), (1550, 1240), (1130, 1150), (1430, 1150)):
        g.lantern(x, y, 1.0, "#ffd6e8", "#ff7eb6")
    g.petals(420, "#ffb3d6", 79, smin=3, smax=10)
    return g


SCENES = (("rojo", rojo), ("azul", azul), ("verde", verde), ("amarillo", amarillo),
          ("violeta", violeta), ("naranja", naranja), ("rosa", rosa))

if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("uso: generar-anime.py carpeta/")
    os.makedirs(sys.argv[1], exist_ok=True)
    for name, fn in SCENES:
        p = os.path.join(sys.argv[1], "susej-%s.svg" % name)
        with open(p, "w") as f:
            f.write(fn().svg())
        print(p)
