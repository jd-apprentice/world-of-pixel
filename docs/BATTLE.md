# Battle core (M1)

## Run it

Editor: open `tests/test_battle.tscn`, press F6. 2 heroes vs 2 enemies.
Headless: `godot --headless --path . res://tests/test_battle.tscn`
(runs at 3x with seed 1234, prints TEST_BATTLE result, quits).

Keys: P pause, 1/2/3 speed, K kill first enemy, C clear enemies, R reset.
Buttons mirror the same drills.

## Architecture

- `BattleController` (`scripts/battle/battle_controller.gd`): owns the
  encounter, spawns units and projectiles, runs win/lose check, relays
  signals. No UI, no balance numbers.
- `BattleUnit` (`scripts/battle/unit.gd`): state machine
  (idle, moving, attacking, casting, hit, stunned, dead), HP, cooldowns,
  telegraph. Asks the controller for targets and shots. Calls
  `take_damage()` on targets only, holds no unit references past one tick
  (revalidated every tick).
- `TargetingService`: nearest alive enemy. Pure static, no state.
- `DamageResolver`: `max(1, attack - defense)`, crit roll. Numbers only.
- `BattleProjectile`: snapshot damage at spawn, target revalidated per
  tick, fizzle with log if the target is gone or dead.
- `StatusEffect`: runtime stun, dot, hot instances ticked by the unit.
- `BattleClock`: single sim time source. Pause returns 0, speed scales.
  All sim code uses `clock_scale()`, never raw delta.

Signals (on BattleController): `unit_spawned`, `health_changed`,
`damage_received`, `unit_died`, `status_applied`, `battle_started`,
`battle_finished`.

## Rules and edge cases

- Melee if `attack_range <= 56`, else projectile (speed 240).
- Heavy units telegraph (`CASTING` + yellow frame) before striking.
- Simultaneous death: damage applies instantly, the end check runs on the
  next controller tick. Heroes at zero means defeat, even on mutual wipe.
- Dead target before impact: projectile fizzles with a debug log.
- No targets: unit idles. Empty enemy side at start finishes instantly.
- Timeout (180 sim seconds): higher total HP fraction wins, tie goes to
  heroes. Stub rule, replaced by real encounter rules later.
- Placeholder art: team color rects, HP bar, state letter, telegraph
  frame. SpriteFrames integrate in the art pass without logic changes.

## Out of scope

Full AbilitySystem, AI profiles, boss phases, formation, balance.
Healer targeting and taunt arrive with roles (M2).
