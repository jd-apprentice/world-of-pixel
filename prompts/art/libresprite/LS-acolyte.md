---
id: LS-acolyte
kind: libresprite-pass
target: assets/characters/enemies/acolyte/
status: ready
---

# Acolyte (support healer) LibreSprite pass

Facing LEFT. Procedure: `_workflow.md`. Mirror of the priest role,
hostile palette: ash-gray robe, pale green candle flames.

## Frames (64x64)

- `idle` 4f (6fps): censer swaying, smoke pixel rising loop.
- `cast` 4f (8fps): censer swung toward allies (right side),
  green glow brightest on frame 3.
- `attack` 4f (10fps): weak staff poke.
- `hit` 2f (12fps): flash layer on.
- `death` 5f (8fps): censer flies, robe collapses empty.

Must never read as the priest: no gold, no warm ember, colder
silhouette. Baseline y=60, pivot center-bottom.
