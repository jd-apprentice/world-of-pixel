---
id: PIPELINE-sprite-v1
kind: process
title: Model sheet to game strip pipeline
version: 1.0.0
status: done (knight)
updated: 2026-12-05
---

Repeatable process used for the knight. Same steps for every unit.
Placeholders in [BRACKETS]. Record each run in the changelog.

## Step 1. Model sheet (reference lock)

Generate with the image tool. Paste the matching `BRIEF-*-sheet.md`.

## Step 2. Combat strip (image edit on the sheet)

Generate with the image tool, attaching the approved sheet as
reference. Template (filled example: knight v2 run 2026-12-05):

```text
Using the attached [CHARACTER] sprite sheet as the character
reference ([DESIGN NOTES]), draw a clean game-ready combat sprite
strip: 4 frames in ONE horizontal row, each frame a small pixel-art
cell of identical size with a fully transparent background.
1) idle guard stance facing RIGHT. 2) mid-step run moving right.
3) weapon attack extended to the right. 4) hit flash: same pose
rendered as a white silhouette. Same design and colors in all
frames. Feet aligned on one shared ground line, identical character
size across frames. True pixel art: clean clusters, no blur, no
anti-aliasing, no background, no text, no watermark.
```

## Step 3. Grid processing

```sh
python3 tools/process_strip.py /tmp/<char>_strip.webp assets/characters/<kind>/<id>/<id>.png
```

Flood-fills white from the edges, splits figures, applies one
uniform scale (fits the largest figure in 60x56), bottom-anchors on
the shared baseline, rebuilds the last frame as a white silhouette
of frame 1. Fixes the two classic model failures: clipped weapons and
drifting scales.

Current game contract: 6 cells per strip in order idle, idle2,
runA, runB, attack, hit. `BattleUnit._sprite_frame()` alternates
idle and move on a 6 Hz sim-time clock. `assemble_cells.py` builds
the strip from mixed sources under one uniform scale.

## Step 4. Portrait

Crop the head close-up out of the approved sheet, square it, key the
sheet background to transparent, downscale to 64x64:

target `assets/characters/<kind>/<id>/portrait.png`.

## Step 5. Wire and verify

- `sprite_sheet` path already in the unit `.tres` pulls the strip in.
- Roster, battle and HUD draw it with no code changes.
- Checks: `test_ui.gd` strip size plus frame mapping.
- Human verifies in the editor at 640x360 before approval.

## Run log (exact prompts executed)

2026-12-05 menu_bg: menu illustration prompt (BRIEF-bg-menu.md),
no reference images.
2026-12-05 knight_sheet: model sheet prompt (BRIEF-knight-sheet.md),
no reference images.
2026-12-05 knight_v2 strip: image edit on `knight_ref.jpg`,
4-in-a-row strip prompt (BRIEF-knight-sprite-v2.md).
2026-12-05 knight_portrait_gen: image edit on `knight_ref.jpg`,
head-and-shoulders with eyes visible through the visor.
2026-12-05 knight 6-frame set (image edits on `knight_ref.jpg`):
- idle2: same guard stance, breathing variation, cape shifted.
- runB: opposite stride, other leg forward, cape flowing back.
- attack: clean sword thrust right, full body, nothing cropped,
  no white silhouette shapes nearby.
