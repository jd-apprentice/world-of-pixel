---
id: LS-workflow
kind: libresprite-procedure
status: ready
---

# LibreSprite standard pass

Local install confirmed: LibreSprite 1.2-dev with a working CLI
(`--batch`, `--script`, `--sheet`, `--trim`, `--frame-tag`).
Scripts are JavaScript (QuickJS), not Lua.

That corrects the earlier no-CLI claim: the agent can run the
mechanical parts headlessly (sheet export per tag, trims, batch
converts). Hand pixel judgment stays manual. Prefer CLI plus
checked-in `.js` scripts over GUI clicks whenever the step is
deterministic.

Manual work, same steps for every unit. The per-asset files below only
fill in the design specifics.

## 1. Setup

- New sprite: canvas = cell size (64x64 units, 128x128 boss),
  grid enabled at cell size, opaque background ON while drawing.
- Import the MUSE reference as a locked bottom layer, redraw every
  pixel by hand on layers above. Never upscale or trace-blur the
  reference.

## 2. Draw rules

- Feet baseline at y = H-4 (60 for 64px cells, 124 for 128px).
- Pivot: center-bottom. Same pivot on all frames of all animations.
- Weapon, cloak and effects never leave the cell. Shrink the design,
  never crop it.
- Light from top-left. Shadow and light clusters shared across frames.
- Hit frame = attack frame 1 with white flash overlay kept as a
  separate layer (game can tint instead).

## 3. Animate

- One `.aseprite` source per unit with named tags (names matter,
  the importer reads them): `idle`, `move`, `attack`, `hit`,
  `cast` (casters and heavies), `death`. Boss adds `telegraph`
  and `phase_change`.
- Frame counts and fps are fixed per asset file. No in-between
  scaling: redraw or shift pixels only.

## 4. Export

- Keep the `.aseprite` next to the art:
  `assets/characters/<kind>/<id>/<id>.aseprite`.
- Export one horizontal PNG strip per tag:
  `assets/characters/<kind>/<id>/anim_<tag>.png`.
- Export `portrait.png` 64x64 (head and shoulders, same palette).
- Transparent background on all exports. Preview each strip over a
  light and a dark background before calling it done.

## 5. Done criteria

- All cells identical, grid aligned, no stray pixels at 400% zoom.
- No scale drift between frames (onion skin check).
- Feet glued to the baseline, pivot identical.
- Tags named exactly, fps recorded in the asset file header below.
- Portrait reads at 64x64 next to the unit.
