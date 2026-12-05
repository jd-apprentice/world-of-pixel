---
id: PIPELINE-sprite
title: Character sprite pipeline (proven on knight)
version: 2.0.0
status: done (knight)
updated: 2026-12-05
supersedes: v1.0.0 (4-frame strip + white-silhouette hit)
---

Repeatable recipe for every unit. Placeholders in [BRACKETS].
Proven output: 6-cell 64px strip, one locked scale, shared baseline.

## Step 0. Reference sheet (once per character)

Image tool, no reference. Adapt `BRIEF-*-sheet.md`.

## Step 1. Base strip (composition + first poses)

Image edit on the approved sheet. Adapt `BRIEF-*-sprite.md`:

```text
Using the attached [CHARACTER] sprite sheet as the character
reference ([DESIGN NOTES]), draw a clean game-ready combat sprite
strip: 4 frames in ONE horizontal row, each frame a small pixel-art
cell of identical size with a fully transparent background.
1) idle guard stance facing [RIGHT for heroes | LEFT for enemies].
2) mid-step [run/walk] moving [direction], [cape/cloak] flowing back.
3) [ATTACK DESCRIPTION] extended to the [direction].
4) hit flash: same pose rendered as a white silhouette.
Same design and colors in all frames. Feet aligned on one shared
ground line, identical character size across frames. True pixel art:
clean clusters, no blur, no anti-aliasing, no background, no text,
no watermark.
```

## Step 2. Missing frames (one generation each, sheet as reference)

Idle variant (breathing, do not redraw the pose):

```text
Using the attached [CHARACTER] as exact reference, draw ONE single
small pixel-art figure: the SAME [CHARACTER] [idle stance facing
direction] with a subtle breathing variation ([ONE distinctive
detail shifted]). Same size, same colors, plain white background,
no grid, no text, no other figures.
```

Opposite stride (legs swapped, everything else identical):

```text
Using the attached [CHARACTER] as exact reference, draw ONE single
small pixel-art figure: the SAME [CHARACTER] [moving direction] on
the OPPOSITE stride from a [run/walk] pose, the other [leg/arm]
forward, [cape/cloak] flowing back. Same size, same colors, plain
white background, no grid, no text, no other figures.
```

Clean attack (nothing touching the figure, full body visible):

```text
Using the attached [CHARACTER] as exact reference, draw ONE single
small pixel-art figure: the SAME [CHARACTER] [ATTACK DESCRIPTION]
fully visible, nothing cropped, nothing touching the figure. Same
size, same colors, plain white background, no grid, no text, no
other figures, no white silhouette shapes nearby.
```

Hurt pose (replaces the white blob; flash becomes a tint):

```text
Using the attached [CHARACTER] as exact reference, draw ONE single
small pixel-art figure: the SAME [CHARACTER] recoiling from a hit,
leaning [back/away], [DEFENSIVE GESTURE], eyes squeezed shut, [cape
thrown forward]. Same size, same colors, plain white background, no
grid, no text, no other figures.
```

## Step 3. Assemble (no hand work)

```sh
python3 tools/assemble_cells.py STRIP IDLE2 RUNB ATTACK HURT OUT.png
```

Flood-fills white from the edges, splits figures, dark-edge cut
separates neighbors, height-normalizes every figure to 52px (one
locked scale), bottom-anchors the shared baseline, 6 cells in order
idle, idle2, runA, runB, attack, hurt. Hit flash is engine-side
overbright tint, not a cell.

## Step 4. Portrait

Image edit on the approved sheet: head and shoulders, eyes visible,
square, plain background. Key to transparent, 64x64.

## Step 5. Wire and verify

- `sprite_sheet` path in the unit `.tres` pulls the strip in.
- `BattleUnit._sprite_frame()`: idle 0/1, move 2/3 (6 Hz sim
  clock), attack/cast 4, hit/stun 5, dead gray 0.
- Checks: `test_ui.gd` strip size plus frame mapping.
- Human verifies in the editor at 640x360 before approval.

## Knight run log (proof the recipe works)

2026-12-05: sheet, 4-frame strip, idle2, runB, clean attack, hurt,
portrait. 6-cell strip, all cells one scale, shared baseline.
Failures fixed along the way: white-blob duplication (dark-edge
cut), drifting scales (height normalize), clipped sword (same fix).
