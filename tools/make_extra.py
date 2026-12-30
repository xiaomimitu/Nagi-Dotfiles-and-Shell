#!/usr/bin/env python3
"""make_extra.py OUTDIR : renders the neon and nebula wallpapers on this PC (needs only Pillow and ffmpeg)."""
import math, random, subprocess, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

W, H, FPS, N = 1280, 720, 30, 240
TAU = math.tau

def encode(out, name, frame):
    final, tmp = out / f"{name}.mp4", out / f"{name}.tmp.mp4"
    if final.is_file():
        return
    p = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}",
        "-r", str(FPS), "-i", "-", "-c:v", "libx264", "-crf", "22", "-pix_fmt", "yuv420p", str(tmp)], stdin=subprocess.PIPE)
    for i in range(N):
        p.stdin.write(frame(i / N).tobytes())
    p.stdin.close()
    if p.wait():
        sys.exit(f"ffmpeg failed for {name}")
    tmp.replace(final)

def glow(sharp):
    soft = sharp.resize((W // 4, H // 4)).filter(ImageFilter.GaussianBlur(5)).resize((W, H))
    return Image.merge("RGB", [c.point(lambda v: min(255, v)) for c in soft.split()]), sharp

def neon(out):
    rng = random.Random(5)
    horizon = int(H * .6)
    sky = Image.new("RGB", (W, H))
    d = ImageDraw.Draw(sky)
    for y in range(H):
        k = min(1, y / horizon)
        d.line((0, y, W, y), fill=(int(14 + 60 * k), int(4 + 8 * k), int(40 + 55 * k)) if y < horizon else (12, 3, 26))
    stars = [(rng.uniform(0, W), rng.uniform(0, horizon * .7), rng.random()) for _ in range(160)]
    ridge = [(0, horizon)]
    for x in range(0, W + 40, 40):
        side = abs(x - W / 2) / (W / 2)
        ridge.append((x, horizon - rng.uniform(20, 160) * side ** 2))
    ridge.append((W, horizon))

    def frame(t):
        img = sky.copy()
        d = ImageDraw.Draw(img)
        for x, y, ph in stars:
            v = int(90 + 160 * (.5 + .5 * math.sin(TAU * (t * 3 + ph))))
            d.rectangle((x, y, x + 1, y + 1), fill=(v, v, v))
        r, cx, cy = 150, W // 2, horizon - 90
        for y in range(-r, r):
            k = (y + r) / (2 * r)
            if y > 0 and ((y - t * 8 * 24) % 24) < 3 + y / 18:
                continue
            half = math.sqrt(r * r - y * y)
            d.line((cx - half, cy + y, cx + half, cy + y), fill=(255, int(220 - 180 * k), int(80 + 90 * k)))
        d.polygon(ridge, fill=(20, 4, 38))
        d.line(ridge[1:-1], fill=(0, 230, 255), width=2)
        d.rectangle((0, horizon, W, H), fill=(12, 3, 26))
        lines = Image.new("RGB", (W, H))
        ld = ImageDraw.Draw(lines)
        for i in range(14):
            u = ((i + t * 14) % 14) / 14
            y = horizon + (H - horizon) * u * u
            ld.line((0, y, W, y), fill=(255, 40, 190), width=1 + int(u * 3))
        for i in range(-16, 17):
            ld.line((W / 2 + i * 30, horizon, W / 2 + i * 210, H), fill=(255, 40, 190), width=2)
        ld.line((0, horizon, W, horizon), fill=(0, 230, 255), width=3)
        soft, sharp = glow(lines)
        from PIL import ImageChops
        return ImageChops.add(ImageChops.add(img, soft), sharp)
    encode(out, "neon", frame)

def nebula(out):
    from PIL import ImageChops
    rng = random.Random(9)
    base = Image.new("RGB", (W // 8, H // 8), (4, 3, 14))
    d = ImageDraw.Draw(base)
    for _ in range(70):
        x, y, r = rng.gauss(W / 16, 40), rng.gauss(H / 16, 18), rng.uniform(5, 22)
        d.ellipse((x - r, y - r, x + r, y + r), fill=rng.choice(((70, 20, 110), (20, 60, 130), (130, 30, 90), (10, 90, 100))))
    base = base.filter(ImageFilter.GaussianBlur(9)).resize((W, H), Image.BICUBIC)
    stars = [(rng.uniform(0, TAU), rng.random(), rng.choice(((255, 255, 255), (150, 210, 255), (255, 170, 220))))
             for _ in range(520)]

    def frame(t):
        lay = Image.new("RGB", (W, H))
        d = ImageDraw.Draw(lay)
        for a, ph, col in stars:
            u = (ph + t * 2) % 1
            r, r2 = 30 + u ** 2.2 * 780, 30 + max(0, u - .03) ** 2.2 * 780
            fill = tuple(int(c * min(1, u * 2)) for c in col)
            d.line((W / 2 + math.cos(a) * r2, H / 2 + math.sin(a) * r2, W / 2 + math.cos(a) * r, H / 2 + math.sin(a) * r),
                   fill=fill, width=1 + int(u * 3))
        soft, sharp = glow(lay)
        return ImageChops.add(ImageChops.add(base, soft), sharp)
    encode(out, "nebula", frame)

if __name__ == "__main__":
    out = Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    for fn in (neon, nebula):
        print(f"rendering the {fn.__name__} wallpaper (about a minute)...", flush=True)
        fn(out)
