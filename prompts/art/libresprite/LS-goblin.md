---
id: LS-goblin
kind: libresprite-pass
target: assets/characters/enemies/goblin/
status: ready
---

# Goblin (melee) LibreSprite pass

Facing LEFT (toward the party). Procedure: `_workflow.md`.

## Frames (64x64)

- `idle` 4f (8fps): knife tapping thigh, ear twitch frame 3.
- `move` 4f (10fps): scuttle, low to ground.
- `attack` 4f (12fps): crouch, lunge left, knife reaches x=4.
- `hit` 2f (12fps): flash layer on.
- `death` 5f (8fps): spin, drop, still. Ears flat on end pose.

Palette must read hostile next to heroes: sickly green skin, bone
knife, red eyes (2px). Baseline y=60, pivot center-bottom.
