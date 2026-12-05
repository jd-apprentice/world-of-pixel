---
id: ART-runs
kind: execution-log
title: Executed art runs (exact prompts)
version: 1.0.0
updated: 2026-12-05
---

Every image generated from here, with the exact prompt sent.
Template prompts live in `_sprite-pipeline.md` v2.0.0 and
`_zone-bg-run.md` v1.0.0. This file records what actually ran.

## Knight (approved, wired)

- Sheet: model sheet prompt from `BRIEF-knight-sheet.md`, no
  reference images.
- Strip (v1, superseded): image edit on `knight_ref.jpg`, 4-frame
  row prompt from `BRIEF-knight-sprite-v2.md`.
- Portrait: image edit on `knight_ref.jpg`, head and shoulders
  with eyes visible through the visor.
- idle2 / runB / attack / hurt: single-figure edits on
  `knight_ref.jpg` per the v2.0.0 pipeline templates.
- Assembly: `tools/assemble_cells.py` 6-frame, portrait cropped
  from the approved sheet and keyed at 64x64.

## Brawler (approved, wired)

- Sheet: model sheet prompt from `BRIEF-brawler-sheet.md` with
  `knight_ref.jpg` attached as the style anchor.
- Strip + idle2 + runB + attack + hurt: same v2.0.0 pipeline
  templates, `brawler_sheet.webp` as reference.
- Portrait: cropped from the approved sheet head close-up,
  keyed at 64x64.

## Third-party packs (integrated, user-confirmed free licenses)

- Ember Keep (skeleton, slime): `tools/pack_to_strip.py` converts
  per-animation strips to the 6-frame contract. Picks recorded in
  the tool calls, frame JSON in the packs.
- Severed Fang (elite): same converter, hurt frame 1 (frame 0 is a
  white flash in these packs).
- DuskBorne Elf (hunter): same converter, blue attack background
  keyed. 160x144 cells.
- Renames: goblin to skeleton, slinger to elf_hunter, Dire Brute
  display to Severed Fang, broodmother summons skeletons now.
  Slime added to the wave encounter. Bat held in reserve.
- Icons: generated 4x3 matching set instead of the pack (no fantasy
  matches), split to 32x32, wired into every `.tres` and shown in
  ItemSlot. Credits in `docs/THIRD_PARTY.md`.

## Archer (approved, wired)

- Sheet v1 (rejected): knight-anchored run redrew the knight in a
  hood. Lesson recorded: description-only for different silhouettes.
- Sheet v2 (approved): description-only run, design locked in
  `archer-design-locked.md`, ref pinned as `archer_ref.webp`.
- Strip + idle2 + runB + attack + hurt: same v2.0.0 pipeline
  templates, `archer_sheet2.webp` as reference.
