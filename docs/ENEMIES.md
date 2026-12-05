# Enemies, elites and bosses (Prompt 04)

## Content set

Commons: goblin (melee), slinger (ranged), brute (tank), acolyte
(support healer), broodmother (summoner). Elite: brute_elite (double
HP, +50 percent attack, better reward table). Boss: frost_guardian,
two phases, ice splash slam, ice resistant.

## Roles

- support uses the healer branch: restores the most injured ally,
  works for either team.
- summoner spawns `summon_id` every `summon_cooldown` sim seconds up
  to `summon_cap` live children. Dead children free their slot.
- tank taunts through the shared targeting rule (see `docs/PARTY.md`).

## Elites

`apply_elite(mods)`: scales max HP and attack, adds flat defense,
marks `is_elite` (gold frame), scales the placeholder 1.3x. Reward
difference is data: elite encounters point at richer `RewardTable`
entries (see `data/rewards/zone1_elite.tres`).

## Bosses

- `configure_boss(phases, splash)`: `is_boss`, heavy telegraph 1.0s.
- Each phase entry: `threshold` HP fraction plus `attack_pct`,
  `attack_speed_pct`, `defense_flat` mods.
- Crossing a threshold: phase + 1, mods applied, statuses cleansed,
  1.0s recover pause (CASTING frame), `boss_phase_changed` emitted.
- Splash slam: melee strike damages every enemy unit inside
  `splash_radius`. Takes precedence over the projectile path.
- `BossBar` (`scripts/ui/boss_bar.gd`): name, HP fraction, phase,
  warning line. Feed it with `bind_boss()` plus `boss_phase_changed`.

## Encounters and waves

`EncounterDirector` turns an `EncounterDefinition` into waves.
Wave multiplier is public: `difficulty_scalar * (1 + 0.15 * (wave-1))`.
Slots are deterministic: x 500 + column, y lanes 110 to 275.
Waves spawn when the previous wave is fully cleared. Heroes persist
across waves, so wounded carryover matters.

## Difficulty without hidden values

Every scaling number lives in `.tres` files or in the logged
`wave_mult`. No per-id branches in systems code.
