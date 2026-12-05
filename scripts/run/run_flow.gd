class_name RunFlow
extends RefCounted

## Expedition rules. Owns the RunState, rolls rewards, applies events,
## rest and boons, advances nodes. Battle outcomes enter through
## report_battle(). Reward uids make every grant exactly-once.

signal node_changed(kind: String)
signal reward_ready(info: Dictionary)
signal run_ended(victory: bool)

var state := RunState.new()
var party: Party = null
var pending: Dictionary = {}
var inventory := Inventory.new()
var stock := ShopStock.new()
var _rng := RandomNumberGenerator.new()

func start_new(zone_id: String, seed_value: int) -> bool:
	var zone := _load_zone(zone_id)
	if zone == null or zone.nodes.is_empty():
		return false
	state = RunState.new()
	state.seed_value = seed_value
	state.zone_id = zone_id
	state.nodes = zone.nodes.duplicate(true)
	_rng.seed = seed_value
	party = Party.default_party()
	inventory = Inventory.new()
	inventory.add_item("healing_potion")
	inventory.add_item("healing_potion")
	party.inventory = inventory
	sync_party()
	return true

func current_node() -> Dictionary:
	if state.node_index >= state.nodes.size():
		return {}
	return state.nodes[state.node_index]

func current_kind() -> String:
	return str(current_node().get("kind", ""))

func current_ref() -> String:
	return str(current_node().get("ref", ""))

func report_battle(victory: bool) -> void:
	if not state.is_ongoing() or not pending.is_empty():
		return
	sync_party()
	if not victory:
		state.status = "defeat"
		run_ended.emit(false)
		return
	state.fights_won += 1
	pending = _make_reward()
	reward_ready.emit(pending)

func claim_reward(boon_id: String) -> Dictionary:
	if pending.is_empty() or state.claimed.has(str(pending["uid"])):
		return {"ok": false}
	var info := pending
	pending = {}
	state.claimed.append(str(info["uid"]))
	var grant := _load_boon(boon_id)
	var gold: int = int(info["gold"])
	if grant != null:
		gold += grant.gold_flat
		if grant.heal_pct > 0.0:
			_heal_party(grant.heal_pct)
		if grant.xp > 0:
			party.award_xp(grant.xp)
	state.gold += gold
	state.gold_earned += gold
	sync_party()
	advance()
	return {"ok": true, "gold": gold, "boon": boon_id}

func event_options() -> Array:
	var event := _load_event(current_ref())
	if event == null:
		return []
	return event.options

func choose_event_option(index: int) -> Dictionary:
	var options := event_options()
	if index < 0 or index >= options.size():
		return {"ok": false}
	var option: Dictionary = options[index]
	state.gold += int(option.get("gold", 0))
	state.gold_earned += maxi(0, int(option.get("gold", 0)))
	if float(option.get("heal_pct", 0.0)) > 0.0:
		_heal_party(float(option.get("heal_pct", 0.0)))
	if int(option.get("xp", 0)) > 0:
		party.award_xp(int(option.get("xp", 0)))
	sync_party()
	var result := str(option.get("result", ""))
	return {"ok": true, "result": result}

func finish_event() -> void:
	advance()

func apply_rest(index: int) -> Dictionary:
	if index == 0:
		_heal_party(0.5)
		sync_party()
		return {"ok": true, "result": "The party rests and recovers half HP."}
	party.award_xp(100)
	sync_party()
	return {"ok": true, "result": "Cold drills in the snow. The party gains 100 xp."}

func finish_rest() -> void:
	advance()

func leave_shop() -> void:
	advance()

const SHOP_POOL: Array[String] = ["iron_sword", "ranger_bow", "ritual_staff", "iron_plate", "leather_garb", "wolf_fang", "oath_ring", "healing_potion", "frost_salve", "frostbell", "ember_charm"]

func open_shop(count: int = 4) -> void:
	stock.generate(SHOP_POOL, count, _rng)

func buy_offer(uid: String) -> Dictionary:
	var offer := stock.find(uid)
	if offer.is_empty():
		return {"ok": false, "reason": "no offer"}
	if bool(offer.get("sold", false)):
		return {"ok": false, "reason": "already sold"}
	var definition := Inventory.load_definition(str(offer["item_id"]))
	if definition == null:
		return {"ok": false, "reason": "unknown item"}
	if state.gold < definition.price:
		return {"ok": false, "reason": "not enough gold"}
	var added := inventory.add_item(definition.id)
	if not bool(added.get("ok", false)):
		return {"ok": false, "reason": str(added.get("reason", "full"))}
	state.gold -= definition.price
	stock.mark_sold(uid)
	return {"ok": true, "uid": str(added.get("uid", ""))}

func reroll_shop() -> Dictionary:
	var cost := stock.reroll_cost()
	if state.gold < cost:
		return {"ok": false, "reason": "not enough gold"}
	state.gold -= cost
	stock.reroll(SHOP_POOL, _rng)
	return {"ok": true, "cost": cost}

func sell_equipment(uid: String) -> Dictionary:
	var entry := inventory.find(uid)
	if entry.is_empty():
		return {"ok": false, "reason": "not in inventory"}
	if bool(entry.get("locked", false)):
		return {"ok": false, "reason": "locked"}
	if party != null and uid in party.equipped_uids():
		return {"ok": false, "reason": "equipped"}
	var item_id := inventory.take(uid)
	var gold: int = inventory.sell_price(item_id)
	state.gold += gold
	state.gold_earned += gold
	return {"ok": true, "gold": gold}

func discard_equipment(uid: String) -> Dictionary:
	var entry := inventory.find(uid)
	if entry.is_empty():
		return {"ok": false, "reason": "not in inventory"}
	if bool(entry.get("locked", false)):
		return {"ok": false, "reason": "locked"}
	if party != null and uid in party.equipped_uids():
		return {"ok": false, "reason": "equipped"}
	inventory.take(uid)
	return {"ok": true}

func toggle_lock(uid: String) -> Dictionary:
	var entry := inventory.find(uid)
	if entry.is_empty():
		return {"ok": false, "reason": "not in inventory"}
	entry["locked"] = not bool(entry.get("locked", false))
	return {"ok": true, "locked": bool(entry["locked"])}

func use_consumable(item_id: String) -> Dictionary:
	var definition := Inventory.load_definition(item_id)
	if definition == null or definition.slot != "consumable":
		return {"ok": false, "reason": "not usable"}
	if not inventory.take_stack(item_id):
		return {"ok": false, "reason": "none left"}
	if definition.effect_type == "heal":
		_heal_party(float(definition.effect_value))
	elif definition.effect_type == "xp":
		party.award_xp(int(definition.effect_value))
	sync_party()
	return {"ok": true}

func sell_stack(item_id: String) -> Dictionary:
	var definition := Inventory.load_definition(item_id)
	if definition == null or not definition.stackable:
		return {"ok": false, "reason": "not sellable stack"}
	if not inventory.take_stack(item_id):
		return {"ok": false, "reason": "none left"}
	var gold: int = inventory.sell_price(item_id)
	state.gold += gold
	state.gold_earned += gold
	return {"ok": true, "gold": gold}

func advance() -> void:
	if not state.is_ongoing():
		return
	pending = {}
	state.node_index += 1
	sync_party()
	if state.node_index >= state.nodes.size():
		state.status = "victory"
		run_ended.emit(true)
	else:
		node_changed.emit(current_kind())

func snapshot() -> Dictionary:
	sync_party()
	return {
		"seed_value": state.seed_value,
		"zone_id": state.zone_id,
		"nodes": state.nodes.duplicate(true),
		"node_index": state.node_index,
		"gold": state.gold,
		"gold_earned": state.gold_earned,
		"fights_won": state.fights_won,
		"claimed": state.claimed.duplicate(),
		"status": state.status,
		"party": state.party_snapshot.duplicate(true),
		"inventory": inventory.snapshot(),
	}

func load_snapshot(data: Dictionary) -> bool:
	if data.is_empty() or str(data.get("status", "")) != "ongoing":
		return false
	state = RunState.new()
	state.seed_value = int(data.get("seed_value", 0))
	state.zone_id = str(data.get("zone_id", ""))
	state.nodes = (data.get("nodes", []) as Array).duplicate(true)
	state.node_index = int(data.get("node_index", 0))
	state.gold = int(data.get("gold", 0))
	state.gold_earned = int(data.get("gold_earned", 0))
	state.fights_won = int(data.get("fights_won", 0))
	var claimed_list: Array[String] = []
	for uid in data.get("claimed", []):
		claimed_list.append(str(uid))
	state.claimed = claimed_list
	state.party_snapshot = (data.get("party", []) as Array).duplicate(true)
	_rng.seed = state.seed_value + state.node_index
	inventory = Inventory.new()
	inventory.load_data(data.get("inventory", {}) as Dictionary)
	restore_party()
	return true

func sync_party() -> void:
	if party == null:
		return
	party.inventory = inventory
	var list: Array = []
	for hero in party.members:
		list.append({"id": hero.hero_id, "level": hero.level, "xp": hero.xp, "hp_pct": hero.hp_pct, "equipment": hero.equipment.duplicate()})
	state.party_snapshot = list

func restore_party() -> void:
	party = Party.new()
	party.inventory = inventory
	party.members.clear()
	for entry in state.party_snapshot:
		var hero := HeroInstance.new()
		hero.hero_id = str(entry.get("id", "knight"))
		hero.level = maxi(1, int(entry.get("level", 1)))
		hero.xp = int(entry.get("xp", 0))
		hero.hp_pct = clampf(float(entry.get("hp_pct", 1.0)), 0.0, 1.0)
		hero.equipment = (entry.get("equipment", {}) as Dictionary).duplicate()
		party.members.append(hero)

func pending_boons() -> Array:
	var table := _reward_table_for_current()
	if table == null:
		return []
	var out: Array = []
	for boon_id in table.boon_ids:
		var boon := _load_boon(str(boon_id))
		if boon != null:
			out.append(boon)
	return out

func _make_reward() -> Dictionary:
	var table := _reward_table_for_current()
	var gold := 0
	var boons: Array[String] = []
	var table_id := ""
	if table != null:
		table_id = table.id
		gold = _rng.randi_range(table.gold_min, table.gold_max)
		boons = table.boon_ids.duplicate()
	return {"uid": "%s:%d" % [table_id, state.node_index], "gold": gold, "boons": boons, "node": state.node_index}

func _reward_table_for_current() -> RewardTable:
	var encounter := EncounterDirector.load_definition(current_ref())
	if encounter == null:
		return null
	var path := "res://data/rewards/%s.tres" % encounter.reward_table_id
	if not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path) as RewardTable

func _heal_party(fraction: float) -> void:
	if party == null:
		return
	for hero in party.members:
		if hero.hp_pct > 0.0:
			hero.hp_pct = minf(1.0, hero.hp_pct + fraction)

func _load_zone(zone_id: String) -> ZoneDefinition:
	var path := "res://data/zones/%s.tres" % zone_id
	if not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path) as ZoneDefinition

func _load_event(event_id: String) -> RunEventDefinition:
	var path := "res://data/events/%s.tres" % event_id
	if not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path) as RunEventDefinition

func _load_boon(boon_id: String) -> BoonDefinition:
	var path := "res://data/boons/%s.tres" % boon_id
	if not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path) as BoonDefinition
