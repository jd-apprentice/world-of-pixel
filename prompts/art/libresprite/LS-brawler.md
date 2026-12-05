---
id: LS-brawler
kind: libresprite-pass
target: assets/characters/heroes/brawler/
status: ready
---

# Brawler (melee DPS) LibreSprite pass

Source: MUSE `BRIEF-brawler-sprite.md` output. Procedure: `_workflow.md`.

## Frames (64x64, fps in parentheses)

- `idle` 4f (8fps): boxer bounce, fists up at chest height.
- `move` 4f (10fps): long aggressive stride, lean forward.
- `attack` 4f (12fps): wind back, hook crossing body to the right,
  fist reaches x=58 on frame 3, ice spikes 2px longer that frame.
- `hit` 2f (12fps): head snap back, flash layer on.
- `death` 6f (8fps): stagger back, drop to knees, slump.

## Notes

- Shoulder scar stays on the same 4 pixels in every frame.
- Fists are the biggest shapes; keep them 10px wide minimum.
- Baseline y=60, pivot center-bottom.
