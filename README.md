# World of Pixel

2D party auto battler roguelite in pixel art. Godot 4.x, GDScript,
640x360 pixel-perfect. Party left, enemies right, fully automatic
battles; strategy lives in preparation and between encounters.

Built on Maaack's Game Template (menus, options, loading, music).
See [Attribution](/addons/maaacks_game_template/ATTRIBUTION.md).

## Structure

```text
scenes/   run screens, battle arena, menus, windows
scripts/  battle/, data/, economy/, party/, run/, services/,
          systems/, ui/
data/     content (.tres): heroes, enemies, bosses, encounters,
          zones, traits, items, boons, rewards, events
assets/   final art: characters, items, vfx, backgrounds, ui
audio/    music, sfx, ambient (SUNO + generated placeholders)
shaders/  combat effects
tests/    headless suites (run F6 in editor or godot --headless)
tools/    asset generators (placeholders, strip assembly)
prompts/  versioned prompt library (code, art briefs, audio, meta)
docs/     run loop, formats, balance, UI, saves, asset import
```

## Run

Editor: F5 (menu) or F6 on `scenes/run/run_root.tscn`.
Headless: `godot --headless --path . res://tests/test_battle.tscn`.
Details: `docs/HOW_TO_RUN.md`.
