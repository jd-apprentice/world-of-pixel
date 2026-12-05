---
id: LS-frost-guardian
kind: libresprite-pass
target: assets/characters/bosses/frost_guardian/
status: ready
---

# Frost Guardian (boss, 2 phases) LibreSprite pass

Facing LEFT. Procedure: `_workflow.md`. Canvas 128x128, baseline
y=124, pivot center-bottom. Fill the cell: this must dwarf heroes.

## Design

Living glacier: jagged ice torso, boulder shoulders, ember core
(#ff9a3d) buried in the chest. Phase 2 = same body, core exposed
and cracked armor (separate layers, toggle for phase 2 frames).

## Frames (128x128)

- `idle` 4f (6fps): slow breathing, snow falling off shoulders.
- `telegraph` 3f (6fps): rear back, core brightens, ice cracks glow.
- `attack_1` 5f (10fps): overhead slam, shockwave pixels on frame 5.
- `attack_2` 5f (10fps): sweeping backhand across the whole width.
- `phase_change` 4f (6fps): armor plates burst off, core ignites.
- `hit` 3f (12fps): flash layer on.
- `death` 8f (6fps): crumble top-down, core dims last, rubble pile.

## Notes

- Slam frames must read at a glance: anticipation pose held 2
  frames minimum.
- Export `portrait.png` 64x64: head close-up, core glow visible.
