# Data formats (M1)

Resource classes in `scripts/data/`, content in `data/`.

- `HeroDefinition` (`data/heroes/<id>.tres`): id, display_name,
  lore_short, class_id, role, rarity, portrait, sprite_frames,
  base_stats, damage_type, resistances, growth_per_level,
  ability_ids, trait_ids, equipment_slots.
- `EnemyDefinition` (`data/enemies/<id>.tres`): same shape plus
  ai_profile, loot_table_id, is_elite, is_boss, elite_mods, phases,
  splash_radius, summon_id, summon_cooldown, summon_cap.
- `EncounterDefinition` (`data/encounters/<id>.tres`): id,
  display_name, zone_id, composition (`{enemy_id: count}`), waves,
  difficulty_scalar, reward_table_id, arena_background.
- `RewardTable` (`data/rewards/<id>.tres`): id, gold_min, gold_max,
  item_ids, hero_ids, boon_ids. Elites and bosses point at richer tables.
- `ZoneDefinition` (`data/zones/<id>.tres`): id, display_name,
  background, encounter_ids, boss_encounter_id, music_track, nodes
  (`[{kind, ref}]`, kinds fight|elite|event|shop|rest|boss).
- `RunEventDefinition` (`data/events/<id>.tres`): title, text,
  options (`[{label, gold, heal_pct, xp, result}]`).
- `ItemDefinition` (`data/items/<id>.tres`): id, display_name,
  description, slot (weapon|armor|accessory|consumable|material|
  relic), rarity, price, stackable, stat_flat, stat_pct,
  effect_type, effect_value, party_wide.
- `BoonDefinition` (`data/boons/<id>.tres`): display_name,
  description, heal_pct, xp, gold_flat.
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
- Enemies: goblin, slinger, brute, acolyte, broodmother,
  brute_elite, frost_guardian. Encounters: zone1_node1,
  zone1_waves, zone1_boss. Rewards: zone1_normal, zone1_elite,
  zone1_boss.
