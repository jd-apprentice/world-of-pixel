---
id: BRIEF-knight-sprite-v2
kind: sprite
target: assets/characters/heroes/knight/knight.png
size: 64x64 per frame, 4 frames + death (game strip)
status: ready
supersedes: BRIEF-knight-sprite.md
---

Adapted from the user spec 2026-12-05 (12-frame 2x6 chibi sheet based
on `knight_ref.jpg`) to the locked game constraints. The reference
design (silver armor, crimson cape and plume, shield) is kept as the
knight's identity. Supersedes `BRIEF-knight-sprite.md` for the knight.

## Deltas vs the original spec

- Facing: hero faces RIGHT (original faces left). Flip or redraw.
- Cells: 64x64 game cells, transparent background, feet on a shared
  ground line, center-bottom pivot. No beige background.
- Frames: MVP game set, not 12. idle, move, attack, hit (white
  flash), plus death (reuse ref frame 12 pose). Extra frames
  (jump, kick) return in a later animation pass.
- Palette: keep the reference crimson and steel. The party briefs
  shift accent color toward crimson to match this anchor.
- Output: one horizontal strip, identical cells, order
  idle, move, attack, hit.

## Generation prompt (image edit, reference attached)

```text
Using the attached chibi knight sprite sheet as the character
reference (silver plate armor, crimson cape and plume, shield with
emblem), draw a clean game-ready combat sprite strip: 4 frames in
ONE horizontal row, each frame a 64x64 pixel-art cell with a fully
transparent background.

1. idle: guard stance facing RIGHT, shield forward.
2. move: mid-step running to the right, cape flowing back.
3. attack: sword thrust extended to the right.
4. hit: same guard pose as idle but rendered as a white silhouette.

Same character design and crimson/steel colors in all frames. Feet
aligned on one shared ground line, identical character size across
frames. True pixel art: clean clusters, no blur, no anti-aliasing,
no background, no text, no watermark.
```
