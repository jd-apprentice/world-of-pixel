---
id: LS-broodmother
kind: libresprite-pass
target: assets/characters/enemies/broodmother/
status: ready
---

# Broodmother (summoner) LibreSprite pass

Facing LEFT. Procedure: `_workflow.md`. Wide bloated body, egg sacs
on the back pulsing.

## Frames (64x64)

- `idle` 4f (6fps): sacs pulse, claws kneading.
- `cast` 4f (8fps): rear up, sac splits, goblin-shaped lump drops
  on frame 4 (the game spawns the real unit).
- `attack` 4f (10fps): claw swipe.
- `hit` 2f (12fps): flash layer on, sacs jiggle 1px.
- `death` 5f (8fps): deflate, sacs burst into pixels, husk.

Purples and sickly yellows, distinct from every hero. Sacs never
leave the cell. Baseline y=60, pivot center-bottom.
