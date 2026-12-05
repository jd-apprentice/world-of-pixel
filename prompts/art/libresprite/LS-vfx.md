---
id: LS-vfx
kind: libresprite-pass
target: assets/vfx/<name>/<name>.png (24x24 strips, 4 frames)
status: ready
---

# VFX LibreSprite pass

4-frame horizontal strips, 24x24 cells, transparent. Readable over
light and dark backgrounds: always pair a bright core with a dark
outline pixel.

## Effects

- impact: white core square expanding 6-10-14-18px, ochre outline,
  debris pixels on last frame only.
- heal: green plus-sign rising 3px per frame, fading on frame 4.
- ice: blue shard growing downward, sparkle pixels frame 3-4.
- shield: pale arc forming left to right, full arc frame 4.
- crit: red starburst, biggest contrast of the set.
- death: gray squares scattering down-out, gone by frame 4.

## Done criteria

- Start, peak and dissipation read in order at 10fps.
- No glow blur, no particles outside the 24x24 cells.
