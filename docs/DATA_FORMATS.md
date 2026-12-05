# Data formats (M0)

Resource classes in `scripts/data/`, content in `data/`.

- `HeroDefinition` (`data/heroes/<id>.tres`): id, display_name, role,
  rarity, portrait, sprite_frames, base_stats, damage_type,
  ability_ids, trait_ids, equipment_slots.
- `EnemyDefinition` (`data/enemies/<id>.tres`): same shape plus
  ai_profile, loot_table_id, is_elite, is_boss.
- `AbilityDefinition` (`data/abilities/<id>.tres`): target_kind, range,
  cooldown, cost, effect_type, effect_value, duration, telegraph_time.
- `StatusDefinition`, `ItemDefinition`, `EncounterDefinition`,
  `ZoneDefinition`, `RewardTable`: see class files for fields.

Rules:

- Filename equals `id`. Example: `data/heroes/knight.tres` has `id="knight"`.
- `effect_type` is closed: damage, heal, shield, apply_status,
  summon, modify_stat. No script strings.
- Balance lives in `.tres` files. Systems in `scripts/systems/` read
  them but never hardcode per-id values.
- Example stubs: `data/heroes/knight.tres`, `data/encounters/zone1_node1.tres`.
