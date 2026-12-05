class_name Party
extends RefCounted

## Runtime party. Owns members, synergy math and battle stat assembly.
## Equipment bonuses plug into battle_stats_for() in M6.

var members: Array[HeroInstance] = []
var max_size: int = 4
var inventory: Inventory = null

static func default_party() -> Party:
	var party := Party.new()
	for hero_id in ["knight", "brawler", "archer", "priest"]:
		var hero := HeroInstance.new()
		hero.hero_id = hero_id
		party.members.append(hero)
	return party

func add_member(hero: HeroInstance) -> bool:
	if members.size() >= max_size:
		return false
	members.append(hero)
	return true

func trait_counts() -> Dictionary:
	var counts := {}
	for hero in members:
		var definition: HeroDefinition = hero.load_definition()
		if definition == null:
			continue
		for trait_id in definition.trait_ids:
			counts[trait_id] = int(counts.get(trait_id, 0)) + 1
	return counts

## Returns {trait_id: {"count": n, "tier": threshold, "mods": {...}}}.
## tier 0 means present but inactive.
func compute_synergies() -> Dictionary:
	var out := {}
	for trait_id in trait_counts().keys():
		var definition: TraitDefinition = _load_trait(str(trait_id))
		if definition == null:
			continue
		var count: int = trait_counts()[trait_id]
		var best_tier := 0
		var best_mods := {}
		for key in definition.thresholds.keys():
			var tier := int(key)
			if tier <= count and tier > best_tier:
				best_tier = tier
				best_mods = definition.thresholds[key]
		out[trait_id] = {"count": count, "tier": best_tier, "mods": best_mods}
	return out

func active_mods_for(definition: HeroDefinition) -> Dictionary:
	var total := {"max_hp_pct": 0.0, "attack_pct": 0.0, "attack_speed_pct": 0.0, "defense_flat": 0.0}
	var synergies := compute_synergies()
	for trait_id in definition.trait_ids:
		if not synergies.has(trait_id):
			continue
		var entry: Dictionary = synergies[trait_id]
		if int(entry["tier"]) <= 0:
			continue
		for key in (entry["mods"] as Dictionary).keys():
			if total.has(key):
				total[key] = float(total[key]) + float((entry["mods"] as Dictionary)[key])
	return total

func battle_stats_for(hero: HeroInstance) -> UnitStats:
	var definition: HeroDefinition = hero.load_definition()
	var stats := UnitStats.new()
	if definition == null or definition.base_stats == null:
		return stats
	var base: UnitStats = definition.base_stats
	var growth: Dictionary = definition.growth_per_level
	var steps := float(hero.level - 1)
	stats.max_hp = base.max_hp * (1.0 + float(growth.get("max_hp", 0.0)) * steps)
	stats.attack = base.attack * (1.0 + float(growth.get("attack", 0.0)) * steps)
	stats.defense = base.defense * (1.0 + float(growth.get("defense", 0.0)) * steps)
	stats.attack_speed = base.attack_speed
	stats.attack_range = base.attack_range
	stats.move_speed = base.move_speed
	stats.crit_chance = base.crit_chance
	stats.crit_damage = base.crit_damage
	var mods := active_mods_for(definition)
	stats.max_hp *= 1.0 + float(mods["max_hp_pct"])
	stats.attack *= 1.0 + float(mods["attack_pct"])
	stats.attack_speed *= 1.0 + float(mods["attack_speed_pct"])
	stats.defense += float(mods["defense_flat"])
	_apply_equipment(hero, stats)
	_apply_relics(stats)
	return stats

## Equipped flat stats add first, then equipped pct multiplies.
## Relics apply their pct party-wide while owned.
func _apply_equipment(hero: HeroInstance, stats: UnitStats) -> void:
	if inventory == null:
		return
	for slot in hero.equipment.keys():
		var definition := _equipped_definition(str(hero.equipment[slot]))
		if definition == null:
			continue
		for key in (definition.stat_flat as Dictionary).keys():
			_add_flat(stats, str(key), float(definition.stat_flat[key]))
		for key in (definition.stat_pct as Dictionary).keys():
			_add_pct(stats, str(key), float(definition.stat_pct[key]))

func _apply_relics(stats: UnitStats) -> void:
	if inventory == null:
		return
	for entry in inventory.equipment:
		var definition := Inventory.load_definition(str(entry["item_id"]))
		if definition == null or not definition.party_wide:
			continue
		for key in (definition.stat_pct as Dictionary).keys():
			_add_pct(stats, str(key), float(definition.stat_pct[key]))

func _add_flat(stats: UnitStats, key: String, value: float) -> void:
	match key:
		"max_hp":
			stats.max_hp += value
		"attack":
			stats.attack += value
		"defense":
			stats.defense += value
		"attack_speed":
			stats.attack_speed += value

func _add_pct(stats: UnitStats, key: String, value: float) -> void:
	match key:
		"max_hp":
			stats.max_hp *= 1.0 + value
		"attack":
			stats.attack *= 1.0 + value
		"defense":
			stats.defense *= 1.0 + value
		"attack_speed":
			stats.attack_speed *= 1.0 + value

func _equipped_definition(uid: String) -> ItemDefinition:
	if inventory == null:
		return null
	var entry := inventory.find(uid)
	if entry.is_empty():
		return null
	return Inventory.load_definition(str(entry["item_id"]))

func equipped_uids() -> Array:
	var out: Array = []
	for hero in members:
		for uid in hero.equipment.values():
			out.append(str(uid))
	return out

## Equip with validation. Swaps the old occupant back to inventory.
func equip(hero: HeroInstance, slot: String, uid: String) -> Dictionary:
	if inventory == null:
		return {"ok": false, "reason": "no inventory"}
	var hero_definition := hero.load_definition()
	if hero_definition == null:
		return {"ok": false, "reason": "unknown hero"}
	if not hero_definition.equipment_slots.has(slot):
		return {"ok": false, "reason": "slot not on hero"}
	var entry := inventory.find(uid)
	if entry.is_empty():
		return {"ok": false, "reason": "item not in inventory"}
	var definition := Inventory.load_definition(str(entry["item_id"]))
	if definition == null:
		return {"ok": false, "reason": "unknown item"}
	if definition.slot != slot:
		return {"ok": false, "reason": "slot mismatch"}
	if uid in equipped_uids():
		return {"ok": false, "reason": "already equipped"}
	var swapped := ""
	if hero.equipment.has(slot):
		swapped = str(hero.equipment[slot])
	hero.equipment[slot] = uid
	return {"ok": true, "swapped": swapped}

func unequip(hero: HeroInstance, slot: String) -> Dictionary:
	if not hero.equipment.has(slot):
		return {"ok": false, "reason": "slot empty"}
	hero.equipment.erase(slot)
	return {"ok": true}

func award_xp(amount: int) -> void:
	for hero in members:
		hero.gain_xp(amount)

func _load_trait(trait_id: String) -> TraitDefinition:
	var path := "res://data/traits/%s.tres" % trait_id
	if not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path) as TraitDefinition
