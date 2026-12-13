"""Generates MeasureKit's launcher icons and splash artwork.

Run from the repo root:  python3 tool/generate_icons.py
Needs Pillow. Everything is drawn from code, so the mark stays sharp at
every density and can be tweaked here in one place.

The mark: a protractor arc with degree ticks, a ruler along its base and an
amber measuring needle swung to 40 degrees, on a deep teal tile.
"""
import math
import os

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, "android", "app", "src", "main", "res")
ASSETS = os.path.join(ROOT, "assets", "branding")

TEAL_TOP = (20, 150, 160)
TEAL_BOTTOM = (6, 70, 80)
WHITE = (255, 255, 255, 255)
AMBER = (255, 179, 0, 255)
INK = (6, 60, 68, 255)

S = 1024  # master canvas


def gradient(size, top, bottom):
    img = Image.new("RGBA", (size, size))
    d = ImageDraw.Draw(img)
    for y in range(size):
        t = y / (size - 1)
        c = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        d.line([(0, y), (size, y)], fill=c + (255,))
    # soft highlight in the top-left corner
    glow = Image.new("L", (size, size), 0)
    ImageDraw.Draw(glow).ellipse(
        [-size * 0.35, -size * 0.45, size * 0.75, size * 0.55], fill=70
    )
    glow = glow.filter(ImageFilter.GaussianBlur(size * 0.12))
    white = Image.new("RGBA", (size, size), (255, 255, 255, 255))
    img = Image.composite(white, img, glow)
    return img


def draw_mark(size, scale=1.0, colour=WHITE, needle=AMBER, hub_fill=None):
    """The measuring mark on a transparent canvas.

    scale shrinks the drawing toward the centre (1.0 fills ~80% of size).
    """
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    u = size / 100.0 * scale  # one design unit
    cx, cy = size / 2, size / 2
    # Pivot of the protractor: lower-left of the mark's box.
    px, py = cx - 27 * u, cy + 25 * u
    r = 58 * u
    stroke = max(2, int(6.5 * u))

    # Arc (quarter circle, from 0 deg to 90 deg)
    d.arc([px - r, py - r, px + r, py + r], 270, 360, fill=colour, width=stroke)
    # Degree ticks on the arc
    for deg in range(0, 91, 10):
        a = math.radians(deg)
        long = deg % 30 == 0
        r1 = r - stroke / 2
        r2 = r1 - (11 if long else 6.5) * u
        x1, y1 = px + r1 * math.cos(a), py - r1 * math.sin(a)
        x2, y2 = px + r2 * math.cos(a), py - r2 * math.sin(a)
        d.line([(x1, y1), (x2, y2)], fill=colour, width=max(2, int((3.6 if long else 2.6) * u)))
    # Vertical leg
    d.line([(px, py), (px, py - r)], fill=colour, width=stroke)
    # Ruler along the base
    rh = 11 * u
    d.rounded_rectangle(
        [px - 4 * u, py - 1 * u, px + r + 6 * u, py + rh],
        radius=3 * u,
        fill=colour,
    )
    for i in range(0, 13):
        x = px + 2 * u + i * (r / 12.5)
        h = (7 if i % 4 == 0 else 4) * u
        d.line([(x, py + rh - 1.5 * u), (x, py + rh - 1.5 * u - h)],
               fill=INK, width=max(1, int(1.8 * u)))
    # Needle at 40 degrees
    a = math.radians(40)
    nl = r - 15 * u
    nx, ny = px + nl * math.cos(a), py - nl * math.sin(a)
    d.line([(px, py), (nx, ny)], fill=needle, width=max(2, int(6 * u)))
    tip = 5.5 * u
    d.ellipse([nx - tip, ny - tip, nx + tip, ny + tip], fill=needle)
    # Hub
    hub = 8 * u
    d.ellipse([px - hub, py - hub, px + hub, py + hub], fill=needle)
    d.ellipse([px - hub * 0.42, py - hub * 0.42, px + hub * 0.42, py + hub * 0.42],
              fill=hub_fill or INK)
    return img


def rounded_mask(size, radius_ratio):
    m = Image.new("L", (size, size), 0)
    ImageDraw.Draw(m).rounded_rectangle(
        [0, 0, size - 1, size - 1], radius=int(size * radius_ratio), fill=255
    )
    return m


def legacy_icon(round_icon=False):
    bg = gradient(S, TEAL_TOP, TEAL_BOTTOM)
    bg.alpha_composite(draw_mark(S, scale=0.9))
    mask = Image.new("L", (S, S), 0)
    if round_icon:
        ImageDraw.Draw(mask).ellipse([0, 0, S - 1, S - 1], fill=255)
    else:
        mask = rounded_mask(S, 0.22)
    out = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    out.paste(bg, (0, 0), mask)
    return out


def save(img, path, px):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.resize((px, px), Image.LANCZOS).save(path, optimize=True)


def main():
    densities = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
    legacy = legacy_icon()
    legacy_round = legacy_icon(round_icon=True)
    # Adaptive icon: 108dp canvas, art inside the 66dp safe zone.
    fg = draw_mark(S, scale=0.62)
    bg = gradient(S, TEAL_TOP, TEAL_BOTTOM)
    # Android 12+ splash icon: art inside the 2/3 circle of a 288dp canvas.
    splash12 = draw_mark(S, scale=0.55)
    # Pre-Android 12 splash bitmap (centred on a teal window).
    splash_legacy = draw_mark(S, scale=0.9)

    for name, f in densities.items():
        d = os.path.join(RES, f"mipmap-{name}")
        save(legacy, os.path.join(d, "ic_launcher.png"), int(48 * f))
        save(legacy_round, os.path.join(d, "ic_launcher_round.png"), int(48 * f))
        save(fg, os.path.join(d, "ic_launcher_foreground.png"), int(108 * f))
        save(bg, os.path.join(d, "ic_launcher_background.png"), int(108 * f))
        dd = os.path.join(RES, f"drawable-{name}")
        save(splash_legacy, os.path.join(dd, "splash_logo.png"), int(144 * f))
        save(splash12, os.path.join(dd, "splash_logo_android12.png"), int(288 * f))

    # Monochrome layer for Android 13 themed icons.
    mono = draw_mark(S, scale=0.62, colour=WHITE, needle=WHITE,
                     hub_fill=(0, 0, 0, 0))
    for name, f in densities.items():
        save(mono, os.path.join(RES, f"mipmap-{name}", "ic_launcher_monochrome.png"), int(108 * f))

    os.makedirs(ASSETS, exist_ok=True)
    legacy.save(os.path.join(ASSETS, "app_icon.png"))  # 1024 store icon
    legacy.resize((512, 512), Image.LANCZOS).save(
        os.path.join(ASSETS, "play_store_icon_512.png"))
    print("icons written")


if __name__ == "__main__":
    main()
