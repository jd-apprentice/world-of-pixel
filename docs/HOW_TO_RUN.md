# How to run

Base project, Milestone 0. Navigation shell only, no combat yet.

## Requirements

- Godot 4.7 (tested with 4.7.2 stable).
- No export templates needed for editor runs.

## Run from the editor

1. Open the project in Godot.
2. Press F5 (runs `res://scenes/opening/opening.tscn`), or F6 on
   `res://scenes/run/run_root.tscn` to open the run shell directly.
3. Use the top nav bar to switch: Preparation, Battle, Reward, Shop, Inventory.
4. Preparation has Start Battle (stub), Battle has Simulate Win and Simulate Lose.

## Run headless (validation)

```sh
godot --headless --path . --import
godot --headless --path . res://tests/smoke_run.tscn
```

Expected: `SMOKE` PASS lines, no script errors.

## Scene map

- MainMenu: `res://scenes/menus/main_menu/main_menu.tscn` (template, reused).
- Settings: `res://scenes/menus/options_menu/` (template, reused).
- Run/Expedition host: `res://scenes/run/run_root.tscn` (new).
- Preparation: `res://scenes/run/preparation_screen.tscn` (new stub).
- Battle: `res://scenes/run/battle_screen.tscn` (new stub, real sim in M1).
- Reward: `res://scenes/run/reward_screen.tscn` (new stub).
- Shop: `res://scenes/run/shop_screen.tscn` (new stub).
- Inventory/Character: `res://scenes/run/inventory_screen.tscn` (new stub).

## Input

- Confirm: `ui_accept` (Enter, Space, joypad A).
- Cancel: `ui_cancel` (Escape, joypad Start).
- `battle_pause` (P), `battle_speed_up` (E), `battle_speed_down` (Q),
  `battle_speed_1/2/3` (keys 1, 2, 3).
- Mouse: standard Control buttons, no action needed.

## Prompt 03 checks

- Roster: F6 on `res://scenes/run/run_root.tscn`, open Roster.
- Headless role drills:
  `godot --headless --path . --script res://tests/test_party.gd`
  (17 checks: synergies, xp, healer, taunt, kite, carryover, resists).

## Prompt 04 checks

- Boss fight: F6 on `res://tests/test_encounter.tscn` (BossBar,
  phase warnings, F forces phase, K kills adds).
- Headless enemy drills:
  `godot --headless --path . --script res://tests/test_enemies.gd`
  (20 checks: roles, support, summons, elite, phases, splash, waves).

## Prompt 05 checks

- Full loop: F6 on `res://scenes/run/run_root.tscn`, New Run, play
  fight, event, rest, elite, boss through reward claims.
- Headless run drills:
  `godot --headless --path . --script res://tests/test_run.gd`
  (path, determinism, idempotent claims, events, rest, defeat,
  victory, snapshot roundtrip).

## Prompt 06 checks

- Shop and inventory: F6 on run root, grant gold via a fight, open
  Shop and Inventory (equip, sell, lock, use potion).
- Headless economy drills:
  `godot --headless --path . --script res://tests/test_shop.gd`
  (pool, buy, reroll, equip rules, caps, locks, consumables,
  relics, persistence).

## Prompt 07 checks

- Battle HUD: F6 on `res://tests/test_encounter.tscn` (unit cards,
  cooldown slots, boss bar, pause and speed).
- Headless UI drills:
  `godot --headless --path . --script res://tests/test_ui.gd`
  (components, contrast, HUD bounds, modal, tooltip).

## Prompt 09 checks

- Checker: `godot --headless --path . --script res://tools/check_assets.gd`
  (exit 0, 23 files OK).
- Headless asset drills:
  `godot --headless --path . --script res://tests/test_assets.gd`
  (registry, SpriteFrames, backgrounds, audit, anim names).
- Visual: F6 on `res://tests/test_encounter.tscn`, real knight and
  brawler fight over the glacier layers with impact and heal VFX.

## Prompt 08 checks

- Hub: F6 on run root, toggle flashes, wipe with confirm.
- Headless save drills:
  `godot --headless --path . --script res://tests/test_save.gd`
  (settings, defaults, migration, corrupt files, versions, wipe,
  snapshot compatibility).
- Save locations and formats: `docs/SAVE_FORMAT.md`.
