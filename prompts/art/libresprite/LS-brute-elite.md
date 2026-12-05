---
id: LS-brute-elite
kind: libresprite-pass
target: assets/characters/enemies/brute_elite/
status: ready
---

# Dire Brute (elite) LibreSprite pass

Facing LEFT. Procedure: `_workflow.md`. Start from the finished
brute sheet, then differentiate: never redraw from scratch.

## Changes over the brute

- Ice spikes on shoulders and club (+6px silhouette, still in cell).
- Eyes: ember gold 2px instead of dark.
- Add a frost crack pattern on the club, same pixels every frame.
- Export scale stays 64x64 (the game scales elites 1.3x).

## Frames

Same set and counts as `LS-brute.md`. Verify spike pixels are
identical across frames: copy the spike layer, never redraw it.
