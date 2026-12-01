#!/usr/bin/env python3
"""SUSEJ — genera fondos abstractos originales (SVG procedural, solo biblioteca estándar).

Tres fondos con la paleta SUSEJ (azul profundo, azul eléctrico, violeta, rojo):
  aurora     — cielo nocturno con bandas de aurora y estrellas
  cumbre     — montañas minimalistas en capas bajo un degradado violeta
  medianoche — degradado oscuro casi liso con brillo suave (fondo tranquilo)

Uso:  python3 generar-abstractos.py carpeta/   →   carpeta/susej-<nombre>.svg
      rsvg-convert -w 1920 carpeta/susej-aurora.svg -o susej-aurora.png
Licencia: CC0 / dominio público (obra original del proyecto SUSEJ).
"""
import math
import os
import random
import sys

W, H = 2560, 1440


def head(defs):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">'
            '<defs>'
            '<filter id="b60" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="60"/></filter>'
            '<filter id="b120" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="120"/></filter>'
            '<filter id="b4" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="4"/></filter>'
            f'{defs}</defs>')


def stars(rnd, n, ymax, out):
    for _ in range(n):
        x, y = rnd.uniform(0, W), rnd.uniform(0, ymax)
        r = rnd.choice([0.6, 0.8, 1.0, 1.3, 1.7])
        o = rnd.uniform(0.3, 0.95) * (1 - y / ymax * 0.7)
        out.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{r}" fill="#e6ecff" opacity="{o:.2f}"/>')


def aurora():
    rnd = random.Random(2026)
    o = [head('''
  <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#01030c"/><stop offset="0.55" stop-color="#071040"/>
    <stop offset="1" stop-color="#120a35"/>
  </linearGradient>
  <linearGradient id="band" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#2f7bff" stop-opacity="0"/>
    <stop offset="0.5" stop-color="#2f7bff" stop-opacity="0.9"/>
    <stop offset="1" stop-color="#8a3dff" stop-opacity="0"/>
  </linearGradient>
  <linearGradient id="ground" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#0a0d2e"/><stop offset="1" stop-color="#02030c"/>
  </linearGradient>''')]
    o.append(f'<rect width="{W}" height="{H}" fill="url(#sky)"/>')
    stars(rnd, 420, H * 0.75, o)
    # bandas de aurora: curvas anchas difuminadas
    for k, (y0, amp, col, op) in enumerate([(520, 140, "url(#band)", 0.55), (640, 110, "#8a3dff", 0.30),
                                            (430, 90, "#4fa3ff", 0.35), (720, 70, "#ff2d55", 0.12)]):
        pts = []
        for x in range(-100, W + 200, 40):
            y = y0 - amp * math.sin(x / 420.0 + k * 1.7) - amp * 0.4 * math.sin(x / 170.0 + k)
            pts.append(f"{x},{y:.0f}")
        d = "M" + " L".join(pts)
        o.append(f'<path d="{d}" fill="none" stroke="{col}" stroke-width="{170 - k * 25}" opacity="{op}" filter="url(#b60)"/>')
    # colinas en primer plano
    pts = [f"{x},{1180 - 60 * math.sin(x / 380.0) - 30 * math.sin(x / 150.0 + 2):.0f}" for x in range(-20, W + 40, 20)]
    o.append(f'<path d="M-20,{H} L' + " L".join(pts) + f' L{W + 40},{H} Z" fill="url(#ground)"/>')
    o.append('</svg>')
    return "".join(o)


def cumbre():
    o = [head('''
  <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#05081a"/><stop offset="0.5" stop-color="#1b1060"/>
    <stop offset="0.8" stop-color="#4a1a7a"/><stop offset="1" stop-color="#7a1f5c"/>
  </linearGradient>''')]
    o.append(f'<rect width="{W}" height="{H}" fill="url(#sky)"/>')
    o.append('<circle cx="1820" cy="430" r="150" fill="#eaf0ff" opacity="0.9"/>')
    o.append('<circle cx="1820" cy="430" r="420" fill="#8fb0ff" opacity="0.18" filter="url(#b120)"/>')
    # capas de montañas: de la más lejana (clara) a la más cercana (oscura)
    layers = [("#5a4fb8", 820, 260, 0.0), ("#3a3596", 930, 220, 1.3), ("#232472", 1040, 180, 2.9),
              ("#121446", 1150, 150, 4.1), ("#05061a", 1260, 110, 5.6)]
    for col, base, amp, ph in layers:
        pts = []
        for x in range(-40, W + 80, 30):
            # picos triangulares suaves: valor absoluto de un seno
            y = base - amp * abs(math.sin(x / 520.0 + ph)) - amp * 0.25 * math.sin(x / 140.0 + ph * 2)
            pts.append(f"{x},{y:.0f}")
        o.append(f'<path d="M-40,{H} L' + " L".join(pts) + f' L{W + 80},{H} Z" fill="{col}"/>')
    o.append('</svg>')
    return "".join(o)


def medianoche():
    o = [head('''
  <radialGradient id="g" cx="0.3" cy="0.25" r="1">
    <stop offset="0" stop-color="#14205e"/><stop offset="0.45" stop-color="#070b2a"/>
    <stop offset="1" stop-color="#02030b"/>
  </radialGradient>''')]
    o.append(f'<rect width="{W}" height="{H}" fill="url(#g)"/>')
    o.append('<ellipse cx="2100" cy="1150" rx="700" ry="380" fill="#8a3dff" opacity="0.20" filter="url(#b120)"/>')
    o.append('<ellipse cx="600" cy="300" rx="800" ry="300" fill="#2f7bff" opacity="0.16" filter="url(#b120)"/>')
    o.append('</svg>')
    return "".join(o)


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else "."
    for name, fn in (("aurora", aurora), ("cumbre", cumbre), ("medianoche", medianoche)):
        path = os.path.join(out, f"susej-{name}.svg")
        with open(path, "w") as f:
            f.write(fn())
        print(path)
