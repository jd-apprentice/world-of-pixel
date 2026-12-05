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
    bg = px[5, 5][:3]
    near = bytearray(w * h)
    for y in range(h):
        for x in range(w):
            r, g, b, _a = px[x, y]
            if abs(r - bg[0]) < 32 and abs(g - bg[1]) < 32 and abs(b - bg[2]) < 32:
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
    _clean_enclosed(img)
    return img


def _clean_enclosed(img):
    # White pockets fully ringed by the figure (bow interiors, armpits)
    # are background, not detail. Small sparkles survive.
    w, h = img.size
    px = img.load()
    bg = px[5, 5][:3]
    total = sum(1 for y in range(h) for x in range(w) if px[x, y][3] > 0)
    def white(p):
        r, g, b, a = p
        return a > 0 and abs(r - bg[0]) < 32 and abs(g - bg[1]) < 32 and abs(b - bg[2]) < 32
    seen = bytearray(w * h)
    for sy in range(h):
        for sx in range(w):
            if seen[sy * w + sx] or not white(px[sx, sy]):
                continue
            comp, open_air = [], True
            stack = [(sx, sy)]
            seen[sy * w + sx] = 1
            while stack:
                x, y = stack.pop()
                comp.append((x, y))
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    xx, yy = x + dx, y + dy
                    if not (0 <= xx < w and 0 <= yy < h):
                        continue
                    if px[xx, yy][3] == 0:
                        open_air = False
                    elif white(px[xx, yy]) and not seen[yy * w + xx]:
                        seen[yy * w + xx] = 1
                        stack.append((xx, yy))
            if open_air and len(comp) > max(300, total * 0.01):
                for x, y in comp:
                    px[x, y] = (0, 0, 0, 0)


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
    args = sys.argv[1:]
    figs = []
    if args[0] == "SINGLES":
        for p in args[1:7]:
            figs.append(trim(key_white(Image.open(p).convert("RGBA"))))
        out = args[7]
        order = figs
    else:
        strip_path, idle2_p, runb_p, attack_p, hurt_p, out = args[:6]
        strip = key_white(Image.open(strip_path).convert("RGBA"))
        parts = blobs(strip)
        figs = [trim(strip.crop((x0, 0, x1, strip.size[1]))) for x0, x1 in [parts[0], parts[1]]]
        for p in [idle2_p, runb_p, attack_p, hurt_p]:
            figs.append(trim(key_white(Image.open(p).convert("RGBA"))))
        # order: idle, idle2, runA, runB, attack, hurt
        order = [figs[0], figs[2], figs[1], figs[3], figs[4], figs[5]]
    # height-normalize: every figure to the same 52px height so all
    # cells read at the same size regardless of source image scale.
    cells = []
    for fig in order:
        s = 56.0 / fig.size[1]
        nw = max(1, int(fig.size[0] * s))
        if nw > 62:
            s = 62.0 / fig.size[0]
            nw = 62
        cells.append(fig.resize((nw, max(1, int(fig.size[1] * s))), Image.LANCZOS))
    print("widths:", [c.size[0] for c in cells])
    sheet = Image.new("RGBA", (64 * 6, 64), (0, 0, 0, 0))
    for i, cell in enumerate(cells):
        sheet.paste(cell, (i * 64 + (64 - cell.size[0]) // 2, 64 - 4 - cell.size[1]), cell)
    sheet.save(out)
    print("saved", out, sheet.size)


main()
