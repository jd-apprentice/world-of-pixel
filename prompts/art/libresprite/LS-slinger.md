---
id: LS-slinger
kind: libresprite-pass
target: assets/characters/enemies/slinger/
status: ready
---

# Slinger (ranged) LibreSprite pass

Facing LEFT. Procedure: `_workflow.md`.

## Frames (64x64)

- `idle` 4f (6fps): sling swaying, stone visible in pouch.
- `move` 4f (8fps): sideways shuffle, sling trailing.
- `attack` 4f (10fps): two wind-up spins (motion pixels, no blur),
  release toward the left edge on frame 4.
- `hit` 2f (12fps): flash layer on.
- `death` 5f (8fps): tangle in own sling, fall.

Lean build, wrap goggles, pouch with 3 visible stones on idle.
Baseline y=60, pivot center-bottom.
