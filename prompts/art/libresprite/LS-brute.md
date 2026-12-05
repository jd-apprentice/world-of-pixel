---
id: LS-brute
kind: libresprite-pass
target: assets/characters/enemies/brute/
status: ready
---

# Brute (tank) LibreSprite pass

Facing LEFT. Procedure: `_workflow.md`. Largest common: fill the
64x64 cell edge to edge, head near the top.

## Frames (64x64)

- `idle` 4f (6fps): club grounded, breathing shakes frame.
- `move` 4f (6fps): heavy stomp, dust pixels on contact frames.
- `attack` 4f (8fps): club raised high, overhead slam.
- `hit` 2f (12fps): barely flinches, flash layer on.
- `death` 5f (6fps): slow topple forward, stays down.

Gray hide, scarred knuckles, jaw plate. Baseline y=60,
pivot center-bottom.
