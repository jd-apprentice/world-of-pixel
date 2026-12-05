---
id: META-decisions
title: Pre-production decisions
version: 1.0.0
status: in-progress
updated: 2026-12-05
---

Decisions to close before mass content production. Camera, resolution and sprite scale affect almost all assets and UI layout, so they were locked first.

## Approved 2026-12-05

1. Resolution: `640x360` viewport, `canvas_items` stretch, `keep` aspect, integer scale, window override `1280x720`, nearest filter.
2. Camera: fixed lateral battle camera, party left and enemies right.
3. Player agency: 100 percent auto for the slice. Consumables only in preparation, no mid-battle activation.
4. Formation: fixed slots (2 front, 2 back) for the slice.
5. Data format: custom Resources (`.tres`), filename equals id.
6. Run continue: meta only for the slice. Run snapshot continue arrives with the run loop.
7. Speed behavior: sim and animation scale, audio pitch unchanged.
8. Sprite scale: heroes `48x48` or `64x64` (both to be tested on the real background), boss `128x128`.
9. Template levels (`level_1..3`): kept untouched, excluded from the battler flow.

## Open (from the pack, still to decide)

1. Camera: lateral (recommended) vs top-down or isometric for shop and arena views.
2. Player control: 100 percent auto vs manual ability and consumable activation in combat (post-slice).
3. Structure: short roguelite run vs persistent floor or campaign progression.
4. Formation: fixed positions, rows and columns, or free placement (post-slice).
5. Look: dark fantasy, colorful fantasy, or a mix of both.
6. Sprite scale: 48x48, 64x64, or other, per the internal resolution (to be tested).
7. Platform: PC only at first, or future Steam Deck and controller support.
