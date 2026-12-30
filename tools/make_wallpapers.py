#!/usr/bin/env python3
"""Renders the three original looping wallpapers: koi, aurora, hanami."""
import math, random, subprocess, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

W, H, FPS, SECONDS = 1920, 1080, 30, 10
N = FPS * SECONDS
TAU = math.tau
OUT = Path(__file__).resolve().parent.parent / "wallpapers"

def gradient(top, bottom):
    t = np.linspace(0, 1, H)[:, None, None]
    col = np.array(top) * (1 - t) + np.array(bottom) * t
    return Image.fromarray(np.repeat(col, W, axis=1).astype(np.uint8), "RGB")

def encode(name, frame):
    OUT.mkdir(exist_ok=True)
    p = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24",
        "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-c:v", "libx264", "-preset", "veryfast",
        "-crf", "23", "-pix_fmt", "yuv420p", str(OUT / f"{name}.mp4")], stdin=subprocess.PIPE)
    for i in range(N):
        p.stdin.write(frame(i / N).convert("RGB").tobytes())
    p.stdin.close()
    if p.wait():
        sys.exit(f"ffmpeg failed for {name}")

def koi():
    rng = random.Random(7)
    base = gradient((6, 40, 56), (3, 14, 30)).convert("RGBA")
    fish = [dict(cx=rng.uniform(300, W - 300), cy=rng.uniform(220, H - 220),
                 rx=rng.uniform(180, 520), ry=rng.uniform(90, 260), ph=rng.random(),
                 d=rng.choice((-1, 1)), s=rng.uniform(.75, 1.35),
                 col=rng.choice(((255, 122, 62), (246, 240, 228), (232, 70, 56), (255, 188, 70))))
            for _ in range(9)]
    pads = [(rng.uniform(0, W), rng.uniform(0, H), rng.uniform(45, 100), rng.random()) for _ in range(12)]
    rings = [(rng.uniform(0, W), rng.uniform(0, H), rng.random()) for _ in range(10)]

    def at(f, u):
        a = TAU * (u * f["d"] + f["ph"])
        return f["cx"] + f["rx"] * math.cos(a), f["cy"] + f["ry"] * math.sin(a)

    def body(dr, f, t, off, fill=None):
        pts = []
        for k in range(16):
            x, y = at(f, t - k * .0055 * f["s"])
            x2, y2 = at(f, t - k * .0055 * f["s"] + .001)
            h = math.atan2(y2 - y, x2 - x)
            wig = math.sin(TAU * 14 * t - k * .55) * k * 1.3 * f["s"]
            x += -math.sin(h) * wig + off
            y += math.cos(h) * wig + off
            pts.append((x, y, h))
        for k in range(15, -1, -1):
            x, y, h = pts[k]
            r = f["s"] * (30 * math.sin(math.pi * (k + 2.2) / 19))
            col = fill or (f["col"] + (255,))
            if not fill and k in (3, 4, 9):
                col = (250, 244, 236, 255) if f["col"][2] < 150 else (232, 70, 56, 255)
            dr.ellipse((x - r, y - r, x + r, y + r), fill=col)
            if k in (4, 15):
                L = f["s"] * (34 if k == 4 else 46)
                for side in (-1, 1):
                    a = h + math.pi - side * (.75 if k == 4 else .42)
                    dr.polygon([(x, y), (x + L * math.cos(a), y + L * math.sin(a)),
                                (x + L * .7 * math.cos(a + side * .6), y + L * .7 * math.sin(a + side * .6))],
                               fill=fill or (f["col"] + (170,)))
        x, y, h = pts[0]
        if not fill:
            for side in (-1, 1):
                ex = x + 12 * f["s"] * math.cos(h + side * 1.0)
                ey = y + 12 * f["s"] * math.sin(h + side * 1.0)
                dr.ellipse((ex - 3, ey - 3, ex + 3, ey + 3), fill=(20, 16, 20, 255))

    def frame(t):
        img = base.copy()
        lay = Image.new("RGBA", (W // 2, H // 2))
        dr = ImageDraw.Draw(lay)
        for x, y, ph in rings:
            u = (t * 2 + ph) % 1
            r = 10 + u * 90
            dr.ellipse((x / 2 - r, y / 2 - r * .6, x / 2 + r, y / 2 + r * .6),
                       outline=(170, 230, 235, int(90 * (1 - u))), width=2)
        img.alpha_composite(lay.resize((W, H)))
        shadow = Image.new("RGBA", (W, H))
        sd = ImageDraw.Draw(shadow)
        for f in fish:
            body(sd, f, t, 34, fill=(0, 6, 12, 110))
        img.alpha_composite(shadow.filter(ImageFilter.BoxBlur(9)))
        top = Image.new("RGBA", (W, H))
        td = ImageDraw.Draw(top)
        for f in fish:
            body(td, f, t, 0)
        for x, y, r, ph in pads:
            x += math.sin(TAU * (t + ph)) * 14
            y += math.cos(TAU * (t + ph)) * 9
            a = (ph * 360 + math.sin(TAU * (t + ph)) * 8) % 360
            td.pieslice((x - r, y - r, x + r, y + r), a + 18, a + 342, fill=(38, 120, 92, 235))
        img.alpha_composite(top)
        return img
    encode("koi", frame)

def aurora():
    rng = np.random.default_rng(3)
    w, h = W // 4, H // 4
    x = np.linspace(0, 1, w)[None, :]
    y = np.linspace(0, 1, h)[:, None]
    stars = [(rng.uniform(0, W), rng.uniform(0, H * .75), rng.uniform(0, 1)) for _ in range(420)]
    ridge = [(0, H)] + [(i, H * .8 + math.sin(i / 190) * 70 + math.sin(i / 67 + 2) * 28) for i in range(0, W + 40, 40)] + [(W, H)]
    bands = ((.30, (60, 255, 170), 0.0, 1), (.42, (90, 140, 255), .37, 2), (.22, (210, 90, 255), .71, 1))

    def frame(t):
        col = np.zeros((h, w, 3)) + np.array((6, 9, 24)) + y[..., None] * np.array((4, 16, 30))
        for mid, c, ph, sp in bands:
            wave = mid + .09 * np.sin(TAU * (x * 1.3 + t * sp + ph)) + .045 * np.sin(TAU * (x * 3.7 - t + ph))
            d = y - wave
            glow = np.where(d < 0, np.exp(d * 9), np.exp(-d * 34))
            curtain = .62 + .38 * np.sin(TAU * (x * 23 + 2.2 * np.sin(TAU * (x * 2 + t)) + ph))
            col += (glow * curtain * .72)[..., None] * np.array(c)
        img = Image.fromarray(np.clip(col, 0, 255).astype(np.uint8)).resize((W, H), Image.BICUBIC)
        dr = ImageDraw.Draw(img)
        for sx, sy, ph in stars:
            v = int(90 + 150 * (.5 + .5 * math.sin(TAU * (t * 3 + ph))))
            dr.ellipse((sx, sy, sx + 2, sy + 2), fill=(v, v, v))
        dr.polygon(ridge, fill=(4, 6, 14))
        return img
    encode("aurora", frame)

def hanami():
    rng = random.Random(11)
    base = gradient((255, 214, 226), (196, 160, 222)).convert("RGBA")
    d = ImageDraw.Draw(base)
    d.ellipse((1330, 110, 1650, 430), fill=(255, 244, 232, 255))
    for cx, cy, n in ((140, 90, 380), (430, 30, 240), (1820, 1010, 280)):
        for _ in range(n):
            px, py, r = rng.gauss(cx, 150), rng.gauss(cy, 90), rng.uniform(10, 27)
            d.ellipse((px - r, py - r, px + r, py + r),
                      fill=rng.choice(((244, 143, 177, 255), (248, 172, 200, 255), (255, 205, 220, 255))))
    petals = [(rng.uniform(0, W), rng.uniform(0, H + 80), rng.uniform(7, 17), rng.random(), rng.choice((1, 2)))
              for _ in range(170)]

    def frame(t):
        img = base.copy()
        lay = Image.new("RGBA", (W, H))
        dr = ImageDraw.Draw(lay)
        for x, y, r, ph, sp in petals:
            yy = (y + t * (H + 80) * sp) % (H + 80) - 40
            xx = (x + math.sin(TAU * (t * 2 + ph)) * 60) % W
            a = TAU * (t * 3 * sp + ph)
            pts = [(xx + math.cos(a + k * TAU / 10) * r * (1 if k % 5 else .55),
                    yy + math.sin(a + k * TAU / 10) * r * .55 * abs(math.cos(a))) for k in range(10)]
            dr.polygon(pts, fill=(240, 118, 162, 225))
        img.alpha_composite(lay)
        return img
    encode("hanami", frame)

for fn in (koi, aurora, hanami):
    fn()
    print("rendered", fn.__name__)
