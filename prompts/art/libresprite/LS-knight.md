---
id: LS-knight
kind: libresprite-pass
target: assets/characters/heroes/knight/
status: ready
---

# Knight (tank) LibreSprite pass

Source: MUSE `BRIEF-knight-sprite.md` output. Procedure: `_workflow.md`.

## Frames (64x64, fps in parentheses)

- `idle` 4f (6fps): shield wall breathing, plume sway 1px.
- `move` 4f (8fps): shield-first march, cloak drag.
- `attack` 4f (10fps): shield dip, sword thrust to the right edge,
  recover. Thrust tip must reach x=60 on frame 3.
- `hit` 2f (12fps): lean back, white overlay layer on.
- `death` 6f (8fps): kneel, shield drop, fall. End pose inside cell.

## Notes

- Plume is 3 disconnected pixels max, never a blur.
- Shield covers torso on idle frame 1 exactly; keep that silhouette
  as the recognition shape.
- Baseline y=60, pivot center-bottom.
