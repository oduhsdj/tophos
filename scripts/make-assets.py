#!/usr/bin/env python3
"""TophOS marka görsellerini üretir (Pillow gerekir).

Kullanım:  python scripts/make-assets.py
"""
from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
ISO = ROOT / "iso" / "airootfs" / "usr" / "share" / "tophos"

GREEN = (198, 242, 107)
GOLD = (230, 199, 122)
IVORY = (230, 235, 232)
MUTED = (154, 168, 162)
DARK = (14, 17, 16)
DARK2 = (20, 28, 24)


def font(size: int, bold: bool = True) -> ImageFont.FreeTypeFont:
    candidates = [
        Path("C:/Windows/Fonts/seguisb.ttf") if bold else Path("C:/Windows/Fonts/segoeui.ttf"),
        Path("/usr/share/fonts/TTF/Inter-SemiBold.ttf"),
        Path("/usr/share/fonts/inter/Inter-SemiBold.ttf"),
        Path("/usr/share/fonts/TTF/DejaVuSans-Bold.ttf"),
        Path("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"),
    ]
    for path in candidates:
        if path.exists():
            return ImageFont.truetype(str(path), size)
    return ImageFont.load_default()


def mono(size: int) -> ImageFont.FreeTypeFont:
    for path in [
        Path("C:/Windows/Fonts/consola.ttf"),
        Path("/usr/share/fonts/TTF/JetBrainsMonoNerdFont-Regular.ttf"),
        Path("/usr/share/fonts/TTF/DejaVuSansMono.ttf"),
    ]:
        if path.exists():
            return ImageFont.truetype(str(path), size)
    return ImageFont.load_default()


def vertical_gradient(size, top, bottom):
    w, h = size
    img = Image.new("RGB", size)
    px = img.load()
    for y in range(h):
        t = y / max(1, h - 1)
        col = tuple(round(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        for x in range(w):
            px[x, y] = col
    return img


def add_glow(img, xy, radius, color, alpha=70):
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    x, y = xy
    d.ellipse((x - radius, y - radius, x + radius, y + radius), fill=(*color, alpha))
    layer = layer.filter(ImageFilter.GaussianBlur(radius * 0.55))
    img.alpha_composite(layer)


def draw_tracking(d, xy, text, fnt, fill, tracking=0):
    x, y = xy
    for ch in text:
        d.text((x, y), ch, font=fnt, fill=fill)
        x += d.textlength(ch, font=fnt) + tracking
    return x


def make_wallpaper(path: Path, size=(2560, 1440)):
    w, h = size
    img = vertical_gradient(size, (9, 12, 11), (17, 24, 20)).convert("RGBA")

    add_glow(img, (int(w * 0.78), int(h * 0.20)), int(w * 0.30), GREEN, 48)
    add_glow(img, (int(w * 0.16), int(h * 0.86)), int(w * 0.24), GOLD, 30)

    # Topografya çizgileri (toprak katmanları)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for i in range(26):
        base_y = int(h * 0.60) + i * 22
        points = []
        for x in range(0, w + 20, 12):
            y = (
                base_y
                + 34 * math.sin(x / 420 + i * 0.28)
                + 14 * math.sin(x / 130 + i * 0.9)
            )
            points.append((x, y))
        alpha = 14 + int(18 * (i / 26))
        d.line(points, fill=(*GREEN, alpha), width=2)

    # Sağ taraftaki halka motifi
    d.ellipse((w - 840, 170, w - 120, 890), outline=(*GREEN, 42), width=3)
    d.ellipse((w - 760, 250, w - 200, 810), outline=(*GOLD, 30), width=2)
    d.ellipse((w - 540, 470, w - 420, 590), outline=(*GREEN, 80), width=3)

    img.alpha_composite(layer)

    d = ImageDraw.Draw(img)

    # İnce dikey aksan
    d.rectangle((120, 430, 126, 1010), fill=(*GREEN, 190))

    title_font = font(168, bold=True)
    d.text((170, 470), "TophOS", font=title_font, fill=(*IVORY, 255))

    sub_font = mono(30)
    draw_tracking(d, (176, 700), "ARCH  ·  HYPRLAND  ·  BOULDER", sub_font, (*GREEN, 230), 6)

    body = font(28, bold=False)
    d.text((176, 780), "Sağlam temel. Akıcı masaüstü.", font=body, fill=(*MUTED, 235))

    foot = mono(20)
    d.text((176, h - 120), "tophos  ·  arch tabanlı  ·  2026", font=foot, fill=(*MUTED, 160))

    path.parent.mkdir(parents=True, exist_ok=True)
    img.convert("RGB").save(path, quality=95)


def make_logo(path: Path, size=512):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    pad = int(size * 0.03)
    radius = int(size * 0.22)
    d.rounded_rectangle(
        (pad, pad, size - pad, size - pad),
        radius=radius,
        fill=(*DARK2, 255),
        outline=(*GREEN, 255),
        width=max(3, size // 90),
    )
    # iç kontur
    d.rounded_rectangle(
        (pad + size * 0.075, pad + size * 0.075, size - pad - size * 0.075, size - pad - size * 0.075),
        radius=int(radius * 0.72),
        outline=(*GOLD, 90),
        width=max(1, size // 220),
    )
    fnt = font(int(size * 0.56), bold=True)
    text = "T"
    bbox = d.textbbox((0, 0), text, font=fnt)
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    d.text(
        ((size - tw) / 2 - bbox[0], (size - th) / 2 - bbox[1] - size * 0.03),
        text,
        font=fnt,
        fill=(*GREEN, 255),
    )
    d.rectangle(
        (size * 0.30, size * 0.735, size * 0.70, size * 0.735 + max(4, size // 80)),
        fill=(*GOLD, 220),
    )
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path)


def make_welcome(path: Path, size=(1000, 520)):
    w, h = size
    img = vertical_gradient(size, (11, 15, 13), (20, 29, 24)).convert("RGBA")
    add_glow(img, (int(w * 0.85), int(h * 0.1)), int(w * 0.35), GREEN, 45)
    add_glow(img, (int(w * 0.1), int(h * 1.0)), int(w * 0.3), GOLD, 26)
    d = ImageDraw.Draw(img)

    logo = Image.open(ASSETS / "tophos-logo.png").resize((220, 220), Image.LANCZOS).convert("RGBA")
    img.alpha_composite(logo, (70, int(h / 2 - 110)))

    fnt = font(96, bold=True)
    d.text((330, 150), "TophOS", font=fnt, fill=(*IVORY, 255))
    sub = mono(24)
    draw_tracking(d, (336, 285), "ARCH · HYPRLAND", sub, (*GREEN, 240), 5)
    body = font(24, bold=False)
    d.text((336, 345), "Hyprland odaklı, Arch tabanlı masaüstü.", font=body, fill=(*MUTED, 235))

    path.parent.mkdir(parents=True, exist_ok=True)
    img.convert("RGB").save(path, quality=95)


def make_splash(path: Path, size=(640, 480)):
    src = Image.open(ISO / "wallpapers" / "tophos-dark.png").resize(size, Image.LANCZOS)
    src = src.filter(ImageFilter.GaussianBlur(2)).convert("RGBA")
    overlay = Image.new("RGBA", size, (6, 9, 8, 120))
    src.alpha_composite(overlay)
    d = ImageDraw.Draw(src)
    fnt = font(64, bold=True)
    text = "TophOS"
    tw = d.textlength(text, font=fnt)
    d.text(((size[0] - tw) / 2, size[1] / 2 - 70), text, font=fnt, fill=(*IVORY, 255))
    sub = mono(18)
    line = "ARCH · HYPRLAND"
    tw2 = sum(d.textlength(c, font=sub) + 4 for c in line)
    x = (size[0] - tw2) / 2
    for c in line:
        d.text((x, size[1] / 2 + 14), c, font=sub, fill=(*GREEN, 255))
        x += d.textlength(c, font=sub) + 4
    path.parent.mkdir(parents=True, exist_ok=True)
    src.convert("RGB").save(path)


def main():
    for p in [ASSETS, ISO / "branding", ISO / "wallpapers"]:
        p.mkdir(parents=True, exist_ok=True)

    make_wallpaper(ISO / "wallpapers" / "tophos-dark.png")
    make_logo(ASSETS / "tophos-logo.png")
    make_logo(ISO / "branding" / "tophos-logo.png")
    make_logo(ISO / "branding" / "tophos-icon.png", 256)
    make_welcome(ISO / "branding" / "tophos-welcome.png")
    make_splash(ROOT / "iso" / "syslinux" / "splash.png")
    print("Görseller üretildi.")


if __name__ == "__main__":
    main()
