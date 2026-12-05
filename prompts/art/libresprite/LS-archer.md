---
id: LS-archer
kind: libresprite-pass
target: assets/characters/heroes/archer/
status: ready
---

# Archer (ranged DPS) LibreSprite pass

Source: MUSE `BRIEF-archer-sprite.md` output. Procedure: `_workflow.md`.

## Frames (64x64, fps in parentheses)

- `idle` 4f (6fps): bow lowered diagonal, scarf drift 1px.
- `move` 4f (10fps): crouched run, bow flat against body.
- `attack` 4f (10fps): raise, full draw (string 6px back),
  release with string vibration line + arrow leaving right edge.
- `hit` 2f (12fps): shoulder turn, flash layer on.
- `death` 6f (8fps): bow drop first, then fall. Bow lands inside cell.

## Notes

- Hood peak keeps the same triangle in all frames.
- Bow curve identical in idle and draw; only the string moves.
- Baseline y=60, pivot center-bottom.
