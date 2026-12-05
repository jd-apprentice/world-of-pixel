# Party, roles and synergies (Prompt 03)

## Roster

`RunManager.party` owns 4 `HeroInstance` records (knight, brawler,
archer, priest). Roster screen: `scenes/run/roster_screen.tscn`.
Pick one hero for stats, pick two for comparison.

## Roles in battle

- tank: `taunting = true`. Enemies within 160 px prefer the tank over
  their nearest target (see `TargetingService`).
- melee_dps: closes to `attack_range`, strikes.
- ranged_dps: attacks at range, kites away when the target closes
  below half range.
- healer: holds position while any ally in range is below full HP and
  restores `attack` HP per `attack_speed` tick. Falls back to a normal
  attack when nobody needs healing.

These are the only role behaviors. Full classes, skills and AI
profiles arrive with Prompts 03 (extensions) and 04.

## Synergies

`Party.compute_synergies()` counts `trait_ids` across members and picks
the highest unlocked threshold per trait. Mods apply to holders only.

Active in the default party:

- vanguard x2 (knight, brawler): max HP +15 percent, defense +2 flat.
- oathbound x4 (all): attack +12 percent, max HP +10 percent.
- deadeye x1, faith x1: present but inactive (need 2).

Mod keys: `max_hp_pct`, `attack_pct`, `attack_speed_pct`,
`defense_flat`. Equipment bonuses plug into `battle_stats_for()` in M6.

## XP and growth

`gain_xp`: next level costs `100 * level`. Level 1 to 2 costs 100.
Growth per level (defaults in `HeroDefinition`): max HP +10 percent,
attack +8 percent, defense +5 percent, multiplicative on base.

## Wounded carryover

`BattleController` writes surviving HP fractions back to
`HeroInstance.hp_pct` on finish. New units spawn at
`max_hp * hp_pct`. Death means `hp_pct = 0` until revived by a
future system (Prompt 05 decides the rule).

## Resistances

`DamageResolver.apply_resistance()` cuts typed damage by the target
fraction (capped at 90 percent). Unknown types pass through.
Snapshot rule: melee applies at strike, projectiles at impact.
