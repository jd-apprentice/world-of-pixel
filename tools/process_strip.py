#!/usr/bin/env python3
"""Flood-fill key-out + cell assembly for model-generated strips.
Usage: process_strip.py INPUT OUTPUT [--cells N] [--cell 64] [--white]
Turns free-floating figures on white into a game-ready horizontal strip.
Frame 4 (hit flash) is rebuilt as a white silhouette of frame 1.
"""
import sys
from collections import deque
from PIL import Image

def main() -> None:
    src = sys.argv[1]
    dst = sys.argv[2]
    cell = 64
    img = Image.open(src).convert("RGBA")
    w, h = img.size
    px = img.load()
    near = bytearray(w * h)
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if r > 235 and g > 235 and b > 235:
                near[y * w + x] = 1
    # flood fill from borders through near-white
    seen = bytearray(w * h)
    queue: deque = deque()
    for x in range(w):
        queue.extend([(x, 0), (x, h - 1)])
    for y in range(h):
        queue.extend([(0, y), (w - 1, y)])
    while queue:
        x, y = queue.popleft()
        i = y * w + x
        if not (0 <= x < w and 0 <= y < h) or seen[i] or not near[i]:
            continue
        seen[i] = 1
        queue.extend([(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)])
    for y in range(h):
        for x in range(w):
            if seen[y * w + x]:
                px[x, y] = (0, 0, 0, 0)
    # find figure blobs by columns with content
    blobs = []
    inb, start = False, 0
    for x in range(w):
        has = any(px[x, y][3] > 0 for y in range(0, h, 3))
        if has and not inb:
            inb, start = True, x
        elif not has and inb:
            inb = False
            if x - start > 20:
                blobs.append((start, x))
    print("blobs:", blobs)
    # split wide blobs on clean vertical gaps
    split = []
    for (x0, x1) in blobs:
        gap_start = None
        parts = []
        cur = x0
        for x in range(x0, x1):
            empty = not any(px[x, y][3] > 0 for y in range(0, h, 3))
            if empty:
                if gap_start is None:
                    gap_start = x
            else:
                if gap_start is not None and x - gap_start >= 25:
                    parts.append((cur, gap_start))
                    cur = x
                gap_start = None
        parts.append((cur, x1))
        split.extend([p for p in parts if p[1] - p[0] > 20])
    print("split:", split)
    # uniform scale: fit the largest figure, apply to all (locked design scale)
    sizes = []
    for (x0, x1) in split[:4]:
        if x1 - x0 > 700:
            # wide blob: cut at the last really-dark column (silhouette
            # shading is light gray, the figure has dark outlines)
            edge = x0
            for x in range(x0, x1):
                if any(sum(px[x, y]) < 300 for y in range(0, h, 4)):
                    edge = x
            x1 = edge + 4
        top, bot, left, right = h, 0, x1, x0
        for y in range(0, h, 2):
            for x in range(x0, x1, 2):
                if px[x, y][3] > 0:
                    top = min(top, y)
                    bot = max(bot, y)
                    left = min(left, x)
                    right = max(right, x)
        sizes.append((left, top, right, bot))
    max_h = max(b - t for (_, t, _, b) in sizes)
    max_w = max(r - l for (l, _, r, _) in sizes)
    scale = min(56.0 / max_h, 60.0 / max_w)
    print("uniform scale:", scale)
    figs = []
    for (x0, x1) in split[:4]:
        if x1 - x0 > 700:
            edge = x0
            for x in range(x0, x1):
                if any(sum(px[x, y]) < 300 for y in range(0, h, 4)):
                    edge = x
            x1 = edge + 4
        top, bot = h, 0
        for y in range(h):
            if any(px[x, y][3] > 0 for x in range(x0, x1, 2)):
                top = min(top, y)
                bot = max(bot, y)
        crop = img.crop((max(x0 - 4, 0), max(top - 4, 0), min(x1 + 4, w), min(bot + 4, h)))
        figs.append(crop)
    strip = Image.new("RGBA", (cell * 4, cell), (0, 0, 0, 0))
    for i, fig in enumerate(figs):
        nw = max(1, int(fig.size[0] * scale))
        nh = max(1, int(fig.size[1] * scale))
        small = fig.resize((nw, nh), Image.LANCZOS)
        ox = i * cell + (cell - nw) // 2
        oy = cell - 4 - nh
        strip.paste(small, (ox, oy), small)
    # frame 4: white silhouette of frame 1
    f1 = strip.crop((0, 0, cell, cell))
    white = Image.new("RGBA", (cell, cell), (0, 0, 0, 0))
    wp, fp = white.load(), f1.load()
    for y in range(cell):
        for x in range(cell):
            if fp[x, y][3] > 0:
                wp[x, y] = (255, 255, 255, fp[x, y][3])
    strip.paste(white, (3 * cell, 0), white)
    strip.save(dst)
    print("saved", dst, strip.size)

main()
