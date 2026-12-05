#!/usr/bin/env python3
"""Convert third-party animation strips to our 6x64 game contract.
Usage: pack_to_strip.py OUT SPEC [SPEC ...]  (exactly 6 SPECs)
SPEC = path|cw|ch|idx   (cell size + frame index in that file)
Order: idle, idle2, runA, runB, attack, hurt.
Height-fit 56px each, bottom-anchored baseline. Backgrounds keyed
by corner flood fill. Nothing cropped, nothing scaled unevenly.
"""
import sys
from collections import deque
from PIL import Image


def key_any(img):
    w, h = img.size
    px = img.load()
    bg = px[5, 5][:3]
    def near(c):
        return abs(c[0] - bg[0]) < 40 and abs(c[1] - bg[1]) < 40 and abs(c[2] - bg[2]) < 40
    seen = bytearray(w * h)
    q = deque()
    for x in range(w):
        q.extend([(x, 0), (x, h - 1)])
    for y in range(h):
        q.extend([(0, y), (w - 1, y)])
    while q:
        x, y = q.popleft()
        if not (0 <= x < w and 0 <= y < h):
            continue
        i = y * w + x
        if seen[i] or not near(px[x, y][:3]):
            continue
        seen[i] = 1
        q.extend([(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)])
    for y in range(h):
        for x in range(w):
            if seen[y * w + x]:
                px[x, y] = (0, 0, 0, 0)
    return img


def trim(im):
    w, h = im.size
    px = im.load()
    xs, ys = [], []
    for y in range(0, h, 2):
        for x in range(0, w, 2):
            if px[x, y][3] > 0:
                xs.append(x)
                ys.append(y)
    if not xs:
        return im
    return im.crop((max(min(xs) - 2, 0), max(min(ys) - 2, 0), min(max(xs) + 3, w), min(max(ys) + 3, h)))


def main() -> None:
    out = sys.argv[1]
    specs = sys.argv[2:]
    assert len(specs) == 6, "need exactly 6 frame specs"
    figs = []
    for spec in specs:
        path, cw, ch, idx = spec.split("|")
        cw, ch, idx = int(cw), int(ch), int(idx)
        img = Image.open(path).convert("RGBA")
        cols = img.size[0] // cw
        cell = img.crop(((idx % cols) * cw, (idx // cols) * ch, ((idx % cols) + 1) * cw, (idx // cols) * ch + ch))
        figs.append(trim(key_any(cell)))
    sheet = Image.new("RGBA", (64 * 6, 64), (0, 0, 0, 0))
    for i, fig in enumerate(figs):
        s = 56.0 / fig.size[1]
        nw = max(1, int(fig.size[0] * s))
        if nw > 62:
            s = 62.0 / fig.size[0]
            nw = 62
        small = fig.resize((nw, max(1, int(fig.size[1] * s))), Image.LANCZOS)
        sheet.paste(small, (i * 64 + (64 - nw) // 2, 64 - 4 - small.size[1]), small)
    sheet.save(out)
    print("saved", out, sheet.size)


main()
