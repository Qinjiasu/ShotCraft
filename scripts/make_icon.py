"""Render the ShotCraft app icon: the cream aperture mark on a vermilion shutter tile.
App Store wants a 1024 × 1024 opaque PNG with no rounded corners.

    python3 scripts/make_icon.py
"""
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
OUT = ROOT / "Resources" / "AppIcon-1024.png"
ASSETS = ROOT / "Resources" / "Assets.xcassets" / "AppIcon.appiconset" / "AppIcon-1024.png"
WEB = ROOT / "docs" / "icon.png"

S = 2  # supersample
SIZE = 1024 * S


def hex_rgb(value):
    value = value.lstrip("#")
    return tuple(int(value[i:i + 2], 16) for i in (0, 2, 4))


def main():
    # diagonal vermilion gradient, light at top-left -> deep at bottom-right
    yy, xx = np.mgrid[0:SIZE, 0:SIZE].astype(np.float32)
    t = np.clip((xx + yy) / (2 * SIZE), 0, 1)[..., None]
    top = np.array(hex_rgb("#F07A4E"), dtype=np.float32)
    bottom = np.array(hex_rgb("#A33112"), dtype=np.float32)
    base = top * (1 - t) + bottom * t

    # warm highlight top-left, soft dark vignette bottom-right
    cx, cy = SIZE * 0.25, SIZE * 0.2
    dist = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2) / (SIZE * 0.8)
    glow = np.clip(1 - dist, 0, 1) ** 2
    base += glow[..., None] * np.array([38, 26, 18], dtype=np.float32)

    img = Image.fromarray(np.clip(base, 0, 255).astype(np.uint8), "RGB").convert("RGBA")

    # faint concentric shutter rings
    overlay = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    od = ImageDraw.Draw(overlay)
    for r, alpha in ((0.63, 26), (0.76, 18), (0.90, 12)):
        rad = SIZE * r
        od.ellipse([SIZE / 2 - rad, SIZE / 2 - rad, SIZE / 2 + rad, SIZE / 2 + rad],
                   outline=(255, 248, 245, alpha), width=int(SIZE * 0.011))
    img = Image.alpha_composite(img, overlay)

    # aperture mark: outer ring + six blades from the centre + filled centre dot
    mark = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    md = ImageDraw.Draw(mark)
    cx = cy = SIZE / 2
    ring_r = SIZE * 0.285
    cream = (255, 248, 245, 255)
    md.ellipse([cx - ring_r, cy - ring_r, cx + ring_r, cy + ring_r],
               outline=cream, width=int(SIZE * 0.038))
    blade_w = int(SIZE * 0.030)
    for i in range(6):
        ang = -math.pi / 2 + i * math.pi / 3
        x2 = cx + math.cos(ang) * ring_r
        y2 = cy + math.sin(ang) * ring_r
        md.line([(cx, cy), (x2, y2)], fill=cream, width=blade_w)
    dot_r = SIZE * 0.075
    md.ellipse([cx - dot_r, cy - dot_r, cx + dot_r, cy + dot_r], fill=cream)

    # soft shadow under the mark
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    alpha_mask = mark.split()[3]
    shadow.paste((60, 16, 8, 130), (0, 0), alpha_mask)
    shadow = shadow.filter(ImageFilter.GaussianBlur(SIZE * 0.022))
    shifted = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    shifted.paste(shadow, (0, int(SIZE * 0.03)))
    img = Image.alpha_composite(img, shifted)
    img = Image.alpha_composite(img, mark)

    final = img.convert("RGB").resize((1024, 1024), Image.LANCZOS)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    final.save(OUT)
    ASSETS.parent.mkdir(parents=True, exist_ok=True)
    final.save(ASSETS)
    WEB.parent.mkdir(parents=True, exist_ok=True)
    final.resize((512, 512), Image.LANCZOS).save(WEB)
    print("wrote", OUT, ASSETS, WEB)


if __name__ == "__main__":
    main()
