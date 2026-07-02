"""App-Icon aus dem Original-Figma-Logo (assets/icon/app_logo_raw.png).

- app_icon_circle.png : Logo 1:1 rund zugeschnitten auf beigem Grund (iOS / Web)
- ic_bg.png           : grüner Verlauf passend zum Logo (Android-Hintergrund)
- ic_fg.png           : echtes Windrad aus dem Logo freigestellt (Android-Vordergrund)
- _preview_android.png : Vorschau, wie das Android-Icon aussieht (nur Kontrolle)
"""
import math
from PIL import Image, ImageDraw

src = Image.open("assets/icon/app_logo_raw.png").convert("RGBA")
w, h = src.size
S = 1024
BEIGE = (245, 240, 232, 255)


def sample(yf):
    y = int(h * yf)
    cols = [src.getpixel((x, y)) for x in range(0, w, 6)]
    cols = [(r, g, b) for r, g, b, a in cols if a > 240]
    if not cols:
        return (70, 100, 82)
    n = len(cols)
    return tuple(sum(c[i] for c in cols) // n for i in range(3))


light = sample(0.22)
dark = sample(0.92)

# ---- Android-Hintergrund: Radial-Verlauf (heller Kern -> dunkler Rand) ----
bg = Image.new("RGB", (S, S))
px = bg.load()
cx, cy, RR = 0.5 * S, 0.46 * S, 0.66 * S
for y in range(S):
    for x in range(S):
        d = min(1.0, math.hypot(x - cx, y - cy) / RR) ** 1.2
        px[x, y] = tuple(int(light[i] + (dark[i] - light[i]) * d) for i in range(3))
bg.save("assets/icon/ic_bg.png")

# ---- Windrad weich freistellen (cremefarben auf grün) ----
wm = Image.new("RGBA", (w, h), (0, 0, 0, 0))
sp = src.load()
wp = wm.load()
lo, hi = 165.0, 212.0
for y in range(h):
    for x in range(w):
        r, g, b, a = sp[x, y]
        if a < 200:
            continue
        t = (min(r, g, b) - lo) / (hi - lo)
        if t <= 0:
            continue
        wp[x, y] = (r, g, b, int(255 * min(1.0, t)))
# Ecken säubern: die hellen Rundungen des Logo-Rahmens werden sonst mit
# freigestellt. Das Windrad ist mittig -> Eckboxen treffen es nicht.
d = ImageDraw.Draw(wm)
c = int(min(w, h) * 0.22)
for box in ([0, 0, c, c], [w - c, 0, w, c],
            [0, h - c, c, h], [w - c, h - c, w, h]):
    d.rectangle(box, fill=(0, 0, 0, 0))

crop = wm.crop(wm.getbbox())
box = int(S * 0.62)                      # in die Safe-Zone, mit Rand
scale = min(box / crop.width, box / crop.height)
nw, nh = max(1, int(crop.width * scale)), max(1, int(crop.height * scale))
crop = crop.resize((nw, nh), Image.LANCZOS)
fg = Image.new("RGBA", (S, S), (0, 0, 0, 0))
fg.alpha_composite(crop, ((S - nw) // 2, (S - nh) // 2))
fg.save("assets/icon/ic_fg.png")

# ---- iOS / Web: komplettes Logo rund zugeschnitten ----
icon = src.resize((S, S), Image.LANCZOS)
mask = Image.new("L", (S, S), 0)
ImageDraw.Draw(mask).ellipse((0, 0, S - 1, S - 1), fill=255)
out = Image.new("RGBA", (S, S), BEIGE)
out.paste(icon, (0, 0), mask)
out.convert("RGB").save("assets/icon/app_icon_circle.png")

# ---- Vorschau: so zeigt der Launcher das Android-Icon (bg+fg, rund) ----
prev = bg.convert("RGBA")
prev.alpha_composite(fg)
pv = Image.new("RGBA", (S, S), (0, 0, 0, 0))
pv.paste(prev, (0, 0), mask)
pv.save("assets/icon/_preview_android.png")
print("light", light, "dark", dark)
