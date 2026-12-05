---
id: LS-priest
kind: libresprite-pass
target: assets/characters/heroes/priest/
status: ready
---

# Priest (healer) LibreSprite pass

Source: MUSE `BRIEF-priest-sprite.md` output. Procedure: `_workflow.md`.

## Frames (64x64, fps in parentheses)

- `idle` 4f (6fps): staff vertical, ember pulses 2 brightness steps.
- `cast` 4f (8fps): staff raised overhead, free hand forward,
  ember at brightest on frame 3.
- `attack` 4f (10fps): defensive staff sweep, short reach.
- `hit` 2f (12fps): mantle swing, flash layer on.
- `death` 6f (8fps): sink to knees, staff plants upright, slump.
  Staff stays planted inside the cell.

## Notes

- Ember is 3x3 pixels, never larger; brightness steps only.
- Gold embroidery: single-pixel lines, identical across frames.
- Baseline y=60 (robe hem), pivot center-bottom.
