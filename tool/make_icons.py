"""Draws the BookTrack icon (open book + bookmark) with Pillow.

Writes assets/icon/: icon.png (full, legacy launcher), foreground.png
(adaptive foreground, transparent), splash.png (Android 12 splash icon,
content inside the 768 px circle of a 1152 px canvas).
Run: python tool/make_icons.py  (needs `pip install pillow`).
"""
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw

BROWN = (138, 75, 42)        # app seed colour 0xFF8A4B2A
DARK = (92, 46, 20)          # cover under the pages
CREAM = (255, 243, 224)
LINE = (214, 178, 140)
AMBER = (242, 169, 59)
SS = 4                        # supersampling


def bezier(p0, p1, p2, steps=40):
    return [((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0],
             (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1])
            for t in (i / steps for i in range(steps + 1))]


def book(size, scale):
    """Transparent image with the book centred; scale 1.0 = 600 px wide."""
    n = size * SS
    img = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = n / 2
    u = scale * SS  # one design unit

    def pt(x, y):
        return (c + x * u, c + y * u)

    def page(sign, dy=0, grow=0):
        w = 300 + grow
        top = bezier((0, -150 + dy), (sign * w * 0.5, -215 + dy), (sign * w, -185 + dy))
        bottom = bezier((sign * w, 215 + dy + grow * 0.3), (sign * w * 0.5, 245 + dy), (0, 255 + dy))
        return [pt(x, y) for x, y in top + bottom]

    # cover, a little larger and lower than the pages
    for s in (-1, 1):
        d.polygon(page(s, dy=22, grow=22), fill=DARK)
    for s in (-1, 1):
        d.polygon(page(s), fill=CREAM)
    # text lines on both pages
    for s in (-1, 1):
        for i in range(5):
            y = -95 + i * 62
            line = bezier((s * 45, y), (s * 150, y - 30), (s * 255, y - 18), 20)
            d.line([pt(x, yy) for x, yy in line], fill=LINE, width=int(14 * u))
    # spine
    d.line([pt(0, -150), pt(0, 255)], fill=DARK, width=int(10 * u))
    # bookmark ribbon on the right page
    x0, x1, top, bottom = 150, 215, -205, 60
    d.polygon([pt(x0, top), pt(x1, top), pt(x1, bottom), pt((x0 + x1) / 2, bottom - 42),
               pt(x0, bottom)], fill=AMBER)
    return img.resize((size, size), Image.LANCZOS)


def main(out):
    out.mkdir(parents=True, exist_ok=True)
    full = Image.new('RGBA', (1024, 1024), BROWN + (255,))
    full.alpha_composite(book(1024, 1.25))
    full.convert('RGB').save(out / 'icon.png')
    # adaptive: keep the book inside the safe circle after the 16 % inset
    book(1024, 1.15).save(out / 'foreground.png')
    # Android 12 splash: 1152 canvas, visible circle 768 px
    book(1152, 1.0).save(out / 'splash.png')


if __name__ == '__main__':
    main(Path(sys.argv[1] if len(sys.argv) > 1 else 'assets/icon'))
