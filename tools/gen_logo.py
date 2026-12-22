#!/usr/bin/env python3
"""Draw the logo: docs/logo.png (400 px, project page) and Media/Icons/vulobiom.tga
(64 px, addon list). A compass whose four quarters are biomes."""
import math, os, struct, zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BACK, EDGE, PURPLE, WHITE = (22, 17, 32), (54, 40, 82), (155, 108, 255), (245, 242, 255)
# quarter -> sky, land: forest, snow, desert, volcanic
LAND = {(-1, -1): ((46, 110, 62), (102, 204, 85)), (1, -1): ((84, 130, 172), (184, 230, 255)),
        (1, 1): ((176, 132, 66), (238, 213, 143)), (-1, 1): ((104, 34, 26), (255, 106, 51))}


def color(x, y):
    """x, y from -1 to 1; the colour there, alpha 0 or 1."""
    q = max(abs(x), abs(y)) - .97
    cx, cy = max(abs(x) - .97 + .24, 0), max(abs(y) - .97 + .24, 0)
    if q > 0 or math.hypot(cx, cy) > .24:
        return BACK + (0,)
    r = math.hypot(x, y)
    # the needle: a four-pointed star, one half of every point lit
    ax, ay = abs(x), abs(y)
    long, short = max(ax, ay), min(ax, ay)
    if long / .60 + short / .135 < 1:
        lit = (ax < ay) == (x * y > 0)
        return (WHITE if lit else (196, 178, 240)) + (1,)
    if .76 < r < .86:
        return PURPLE + (1,)
    if r < .70 and min(ax, ay) > .022:
        sky, land = LAND[(1 if x > 0 else -1, 1 if y > 0 else -1)]
        # hills: one line through all quarters, measured from each one's own floor
        floor = -.02 if y < 0 else .70
        h = {(-1, -1): .17 + .05 * math.sin(x * 14), (1, -1): .30 - abs(x - .34) * .75,
             (1, 1): .30 + .06 * math.sin(x * 8 + 1), (-1, 1): .52 - abs(x + .30) * 1.0}[(1 if x > 0 else -1, 1 if y > 0 else -1)]
        return (land if floor - y < h else sky) + (1,)
    if q > -.035 or math.hypot(cx, cy) > .205:
        return EDGE + (1,)
    return BACK + (1,)


def draw(size, sub):
    px = []
    for j in range(size):
        row = []
        for i in range(size):
            s = [color((i + (a + .5) / sub) / size * 2 - 1, (j + (b + .5) / sub) / size * 2 - 1)
                 for a in range(sub) for b in range(sub)]
            n = sum(c[3] for c in s)
            row.append(tuple(round(sum(c[k] * c[3] for c in s) / n) if n else 0 for k in range(3)) + (round(255 * n / len(s)),))
        px.append(row)
    return px


def main():
    px = draw(400, 3)
    raw = b"".join(b"\0" + bytes(v for p in r for v in p) for r in px)
    chunk = lambda t, b: struct.pack(">I", len(b)) + t + b + struct.pack(">I", zlib.crc32(t + b))
    with open(os.path.join(ROOT, "docs", "logo.png"), "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", 400, 400, 8, 6, 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))
    px = draw(64, 6)
    with open(os.path.join(ROOT, "Media", "Icons", "vulobiom.tga"), "wb") as f:
        f.write(struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, 64, 64, 32, 0x28)
                + bytes(v for r in px for p in r for v in (p[2], p[1], p[0], p[3])))


main()
