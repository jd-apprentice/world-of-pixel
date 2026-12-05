# Data formats (M1)

Resource classes in `scripts/data/`, content in `data/`.

- `HeroDefinition` (`data/heroes/<id>.tres`): id, display_name,
  lore_short, class_id, role, rarity, portrait, sprite_frames,
  base_stats, damage_type, resistances, growth_per_level,
  ability_ids, trait_ids, equipment_slots.
- `EnemyDefinition` (`data/enemies/<id>.tres`): same shape plus
  ai_profile, loot_table_id, is_elite, is_boss.
- `TraitDefinition` (`data/traits/<id>.tres`): display_name,
  description, thresholds (`{count: mods}`).
- `AbilityDefinition` (`data/abilities/<id>.tres`): target_kind, range,
  cooldown, cost, effect_type, effect_value, duration, telegraph_time.
- `StatusDefinition`, `ItemDefinition`, `EncounterDefinition`,
  `ZoneDefinition`, `RewardTable`: see class files for fields.
- Runtime only (never `.tres`): `HeroInstance` (level, xp, hp_pct),
  `Party` (members, synergy math, battle stats).

Rules:

- Filename equals `id`. Example: `data/heroes/knight.tres` has `id="knight"`.
- `effect_type` is closed: damage, heal, shield, apply_status,
  summon, modify_stat. No script strings.
- Trait mod keys are closed: max_hp_pct, attack_pct,
  attack_speed_pct, defense_flat.
- Balance lives in `.tres` files. Systems in `scripts/systems/` read
  them but never hardcode per-id values.
- Heroes: knight, brawler, archer, priest. Traits: vanguard,
  oathbound, deadeye, faith.
