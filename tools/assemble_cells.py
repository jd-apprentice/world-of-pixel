#!/usr/bin/env python3
"""Assemble a 6-cell game strip from mixed sources.
Usage: assemble_cells.py STRIP_WEBP IDLE2 RUNB ATTACK OUT
Cells: idle, idle2, runA, runB, attack, hit(white silhouette of idle).
Uniform scale locked across all figures, bottom-anchored baseline.
"""
import sys
from collections import deque
from PIL import Image


def key_white(img):
    w, h = img.size
    px = img.load()
    near = bytearray(w * h)
    for y in range(h):
        for x in range(w):
            r, g, b, _a = px[x, y]
            if r > 235 and g > 235 and b > 235:
                near[y * w + x] = 1
    seen = bytearray(w * h)
    queue = deque()
    for x in range(w):
        queue.extend([(x, 0), (x, h - 1)])
    for y in range(h):
        queue.extend([(0, y), (w - 1, y)])
    while queue:
        x, y = queue.popleft()
        if not (0 <= x < w and 0 <= y < h):
            continue
        i = y * w + x
        if seen[i] or not near[i]:
            continue
        seen[i] = 1
        queue.extend([(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)])
    for y in range(h):
        for x in range(w):
            if seen[y * w + x]:
                px[x, y] = (0, 0, 0, 0)
    return img


def trim(img):
    w, h = img.size
    px = img.load()
    xs, ys = [], []
    for y in range(0, h, 2):
        for x in range(0, w, 2):
            if px[x, y][3] > 0:
                xs.append(x)
                ys.append(y)
    return img.crop((max(min(xs) - 4, 0), max(min(ys) - 4, 0), min(max(xs) + 5, w), min(max(ys) + 5, h)))


def blobs(img):
    w, h = img.size
    px = img.load()
    out, inb, start = [], False, 0
    for x in range(w):
        has = any(px[x, y][3] > 0 for y in range(0, h, 3))
        if has and not inb:
            inb, start = True, x
        elif not has and inb:
            inb = False
            if x - start > 20:
                out.append((start, x))
    return out


def main() -> None:
    strip_path, idle2_p, runb_p, attack_p, out = sys.argv[1:6]
    strip = key_white(Image.open(strip_path).convert("RGBA"))
    parts = blobs(strip)
    figs = [trim(strip.crop((x0, 0, x1, strip.size[1]))) for x0, x1 in [parts[0], parts[1]]]
    for p in [idle2_p, runb_p, attack_p]:
        figs.append(trim(key_white(Image.open(p).convert("RGBA"))))
    order = [figs[0], figs[2], figs[1], figs[3], figs[4]]
    max_h = max(f.size[1] for f in order)
    max_w = max(f.size[0] for f in order)
    scale = min(56.0 / max_h, 60.0 / max_w)
    print("uniform scale:", scale, "max:", max_w, max_h)
    cells = []
    for fig in order:
        nw, nh = max(1, int(fig.size[0] * scale)), max(1, int(fig.size[1] * scale))
        cells.append(fig.resize((nw, nh), Image.LANCZOS))
    white = cells[0].copy()
    wp = white.load()
    for y in range(white.size[1]):
        for x in range(white.size[0]):
            if wp[x, y][3] > 0:
                wp[x, y] = (255, 255, 255, wp[x, y][3])
    cells.append(white)
    sheet = Image.new("RGBA", (64 * 6, 64), (0, 0, 0, 0))
    for i, cell in enumerate(cells):
        sheet.paste(cell, (i * 64 + (64 - cell.size[0]) // 2, 64 - 4 - cell.size[1]), cell)
    sheet.save(out)
    print("saved", out, sheet.size)


main()
