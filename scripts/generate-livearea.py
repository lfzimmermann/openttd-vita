#!/usr/bin/env python3
"""Generate PS Vita LiveArea 8-bit indexed PNG assets from OpenTTD icons."""

from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
SRC_ICON_256 = ROOT / "openttd" / "media" / "openttd.256.png"
SCE_SYS = ROOT / "vita" / "sce_sys"
LIVEAREA = SCE_SYS / "livearea" / "contents"


def save_vita_png(img: Image.Image, dest: Path) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    # PS Vita LiveArea requires 8-bit indexed (palette) PNGs.
    quantized = img.convert("RGB").quantize(colors=256, method=Image.Quantize.MEDIANCUT)
    quantized.save(dest, format="PNG", optimize=True)


def make_icon0(logo: Image.Image) -> Image.Image:
    w, h = 128, 128
    canvas = Image.new("RGBA", (w, h), (22, 42, 68, 255))
    draw = ImageDraw.Draw(canvas)
    for y in range(h):
        t = y / (h - 1)
        r = int(20 + 22 * t)
        g = int(48 + 38 * t)
        b = int(84 + 34 * t)
        draw.line([(0, y), (w, y)], fill=(r, g, b, 255))
    icon = logo.resize((104, 104), Image.Resampling.LANCZOS)
    canvas.alpha_composite(icon, (12, 12))
    return canvas


def make_bg(logo: Image.Image) -> Image.Image:
    w, h = 840, 500
    canvas = Image.new("RGBA", (w, h), (14, 24, 38, 255))
    draw = ImageDraw.Draw(canvas)
    for y in range(h):
        t = y / (h - 1)
        r = int(16 + 24 * t)
        g = int(32 + 44 * t)
        b = int(56 + 48 * t)
        draw.line([(0, y), (w, y)], fill=(r, g, b, 255))

    # Subtle isometric transport grid lines
    grid_color = (255, 255, 255, 18)
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    odraw = ImageDraw.Draw(overlay)
    step = 48
    for x in range(-h, w + h, step):
        odraw.line([(x, 0), (x + h * 2, h)], fill=grid_color, width=1)
        odraw.line([(x, h), (x + h * 2, 0)], fill=grid_color, width=1)
    canvas = Image.alpha_composite(canvas, overlay)

    badge = logo.resize((160, 160), Image.Resampling.LANCZOS)
    canvas.alpha_composite(badge, (64, 56))
    return canvas


def make_startup(logo: Image.Image) -> Image.Image:
    w, h = 280, 158
    canvas = Image.new("RGBA", (w, h), (26, 62, 104, 255))
    draw = ImageDraw.Draw(canvas)
    for y in range(h):
        t = y / (h - 1)
        r = int(32 + 24 * t)
        g = int(78 + 38 * t)
        b = int(128 + 28 * t)
        draw.line([(0, y), (w, y)], fill=(r, g, b, 255))
    draw.rounded_rectangle([6, 6, w - 7, h - 7], radius=16, outline=(245, 200, 75, 255), width=3)
    badge = logo.resize((96, 96), Image.Resampling.LANCZOS)
    canvas.alpha_composite(badge, ((w - 96) // 2, (h - 96) // 2))
    return canvas


def main() -> None:
    logo = Image.open(SRC_ICON_256).convert("RGBA")
    save_vita_png(make_icon0(logo), SCE_SYS / "icon0.png")
    save_vita_png(make_bg(logo), LIVEAREA / "bg.png")
    save_vita_png(make_startup(logo), LIVEAREA / "startup.png")
    print("Generated 8-bit indexed LiveArea assets in", SCE_SYS)


if __name__ == "__main__":
    main()
