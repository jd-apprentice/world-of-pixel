# Asset import guide

## Engine integration (Prompt 09, done)

`AssetRegistry` builds every art path and SpriteFrames set from one
place. Missing files return empty and the game falls back to
placeholder rects instead of crashing.

- Units: 6-frame 64px strips driven by `AnimatedSprite2D`, speed tied
  to the battle clock, freeze on pause, flip for enemies.
- Backgrounds: 3 static layers with sim-time sway (fixed camera).
- VFX spawn on melee hits, projectile impacts and heals.
- Checker enforces existence, sizes and the nearest filter:
  `godot --headless --path . --script res://tools/check_assets.gd`

## Placeholders (checked in, replaceable)

`tools/gen_placeholders.gd` generates deterministic PNG and WAV
placeholders at locked sizes. MUSE and SUNO finals overwrite the same
paths. Rerun after any size change:
`godot --headless --path . --script res://tools/gen_placeholders.gd`

Mapping to the LibreSprite convention (`prompts/art/libresprite/`):
one `anim_<tag>.png` strip per tag later replaces the single
`<id>.png` MVP strip. Portraits, icons, VFX and backgrounds already
match final paths. Audio placeholders are `.wav`; SUNO finals arrive
as `.ogg` and the wiring switches extension in Prompt 10.

`audio/music/menu-song.mp3` is the approved AUDIO-01 main menu theme,
generated with SUNO. Prompt 10 wires it as the menu track (normalizing
the filename to the `menu.ogg` convention on final import).

## Choice: Resources (.tres) for data

Game content (heroes, enemies, abilities, items, encounters, zones,
rewards) is stored as custom `Resource` classes in `scripts/data/`
with one `.tres` file per entity under `data/`.
Reason: typed in the editor, reference-checked, cheap at runtime,
diff friendly. JSON is reserved for external balance export later,
never as the runtime source of truth.

## Pixel art import settings (LibreSprite output)

1. Export PNG with transparency plus the `.aseprite`/`.ase` source
   next to it: `assets/<kind>/<id>/<id>.aseprite` + `<id>.png`.
2. In Godot, select the PNG, Import tab:
   - Compress Mode: Lossless.
   - HDR Mode: Disabled.
   - Filter: Nearest (project default is already nearest).
   - Mipmaps: Disabled.
   - Fix Alpha Border: Disabled for clean pixel edges.
3. Snap pivots: feet on a shared baseline, same center across frames.
4. Tag animations: idle, move, attack, hit, cast, death, victory.
5. Sizes for the 640x360 slice: heroes 48x48 or 64x64 per frame,
   boss 128x128, icons 32x32, status icons 16x16.

## Backgrounds (MUSE output)

- One zone set: background, midground, foreground layers.
- Same palette, perspective and pixel scale across layers.
- Keep a clean ground band where units stand and keep the center
  free for readability. No characters, text or UI baked in.

## Audio (SUNO output)

- Place tracks under `audio/music/`, `audio/sfx/`, `audio/ambient/`
  using the names from the prompt pack (menu, preparation,
  battle_normal, battle_boss, victory, defeat).
- Loops must be trimmed in an audio editor first. No runtime
  dependency on SUNO. Missing files fall back to silence with
  a console warning, never a crash.

## Missing asset policy

Code must use `load()` results defensively and show a colored
placeholder rect plus label when art is absent. The M7 asset
checker will list missing files and unexpected dimensions.
