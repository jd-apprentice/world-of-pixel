extends SceneTree

## Prompt 06 drills: shop, reroll, equip rules, sell, consumables,
## relics, caps, locks, persistence. Run:
## godot --headless --path . --script res://tests/test_shop.gd

var _failures := 0

func _initialize() -> void:
	_run_all()
	quit(_failures)

func _check(label: String, condition: bool) -> void:
	print("SHOP %s: %s" % [label, "PASS" if condition else "FAIL"])
	if not condition:
		_failures += 1

func _flow() -> RunFlow:
	var flow := RunFlow.new()
	if not flow.start_new("zone_glacier", 11):
		_failures += 1
		print("SHOP start_new failed")
	flow.state.gold = 500
	return flow

func _run_all() -> void:
	_pool()
	_buy()
	_poor()
	_double_buy()
	_reroll()
	_equip_stats()
	_swap()
	_mismatch()
	_unequip()
	_full()
	_sell()
	_locked()
	_discard()
	_consumable()
	_relic()
	_snapshot()
	_rarity()
	_starter_kit()

func _knight(flow: RunFlow) -> HeroInstance:
	return flow.party.members[0]

func _pool() -> void:
	var missing := 0
	for item_id in RunFlow.SHOP_POOL:
		if Inventory.load_definition(item_id) == null:
			missing += 1
	_check("11 item pool loads", missing == 0 and RunFlow.SHOP_POOL.size() == 11)

func _buy() -> void:
	var flow := _flow()
	flow.open_shop()
	var offer: Dictionary = flow.stock.offers[0]
	var definition := Inventory.load_definition(str(offer["item_id"]))
	var before: int = flow.state.gold
	var result: Dictionary = flow.buy_offer(str(offer["uid"]))
	_check("buy ok", bool(result.get("ok", false)))
	_check("gold decreases by price", flow.state.gold == before - definition.price)
	_check("item lands in inventory", not flow.inventory.find(str(result.get("uid", "x"))).is_empty())
	var again: Dictionary = flow.buy_offer(str(offer["uid"]))
	_check("sold offer rejected", not bool(again.get("ok", true)))

func _poor() -> void:
	var flow := _flow()
	flow.state.gold = 0
	flow.open_shop()
	var result: Dictionary = flow.buy_offer(str(flow.stock.offers[0]["uid"]))
	_check("poor buy rejected", not bool(result.get("ok", true)) and str(result.get("reason", "")) == "not enough gold")

func _double_buy() -> void:
	var flow := _flow()
	flow.open_shop()
	var uid := str(flow.stock.offers[0]["uid"])
	flow.buy_offer(uid)
	_check("double buy blocked", not bool(flow.buy_offer(uid).get("ok", true)))

func _reroll() -> void:
	var flow := _flow()
	flow.open_shop()
	var before: Array = []
	for offer in flow.stock.offers:
		before.append(str(offer["uid"]))
	var gold_before: int = flow.state.gold
	var result: Dictionary = flow.reroll_shop()
	var after: Array = []
	for offer in flow.stock.offers:
		after.append(str(offer["uid"]))
	_check("reroll ok costs 5", bool(result.get("ok", false)) and flow.state.gold == gold_before - 5)
	_check("reroll refreshes uids", before != after)
	flow.state.gold = 0
	_check("poor reroll rejected", not bool(flow.reroll_shop().get("ok", true)))

func _equip_stats() -> void:
	var flow := _flow()
	var knight := _knight(flow)
	var before: float = flow.party.battle_stats_for(knight).attack
	var added := flow.inventory.add_item("iron_sword")
	var result: Dictionary = flow.party.equip(knight, "weapon", str(added["uid"]))
	_check("sword equips", bool(result.get("ok", false)))
	_check("sword adds 4 atk", is_equal_approx(flow.party.battle_stats_for(knight).attack, before + 4.0))

func _swap() -> void:
	var flow := _flow()
	var knight := _knight(flow)
	var first := str(flow.inventory.add_item("iron_sword")["uid"])
	flow.party.equip(knight, "weapon", first)
	var second := str(flow.inventory.add_item("ranger_bow")["uid"])
	var result: Dictionary = flow.party.equip(knight, "weapon", second)
	_check("swap ok", bool(result.get("ok", false)))
	_check("old returns to inventory", not flow.inventory.find(first).is_empty())
	_check("new equipped", str(knight.equipment["weapon"]) == second)

func _mismatch() -> void:
	var flow := _flow()
	var knight := _knight(flow)
	var armor := str(flow.inventory.add_item("iron_plate")["uid"])
	_check("armor in weapon rejected", not bool(flow.party.equip(knight, "weapon", armor).get("ok", true)))
	flow.inventory.add_item("healing_potion")
	_check("consumable equip rejected", not bool(flow.party.equip(knight, "weapon", "nope").get("ok", true)))

func _unequip() -> void:
	var flow := _flow()
	var knight := _knight(flow)
	var uid := str(flow.inventory.add_item("iron_sword")["uid"])
	flow.party.equip(knight, "weapon", uid)
	var result: Dictionary = flow.party.unequip(knight, "weapon")
	_check("unequip ok", bool(result.get("ok", false)))
	_check("slot empty item kept", not knight.equipment.has("weapon") and not flow.inventory.find(uid).is_empty())

func _full() -> void:
	var flow := _flow()
	for i in Inventory.EQUIP_CAP:
		flow.inventory.add_item("iron_sword")
	var result: Dictionary = flow.inventory.add_item("iron_plate")
	_check("full inventory rejects", not bool(result.get("ok", true)))

func _sell() -> void:
	var flow := _flow()
	var uid := str(flow.inventory.add_item("iron_sword")["uid"])
	var before: int = flow.state.gold
	var result: Dictionary = flow.sell_equipment(uid)
	_check("sell pays 40pct", bool(result.get("ok", false)) and int(result.get("gold", 0)) == 12 and flow.state.gold == before + 12)
	_check("sold item gone", flow.inventory.find(uid).is_empty())

func _locked() -> void:
	var flow := _flow()
	var uid := str(flow.inventory.add_item("iron_sword")["uid"])
	flow.toggle_lock(uid)
	_check("locked sell blocked", not bool(flow.sell_equipment(uid).get("ok", true)))
	_check("locked discard blocked", not bool(flow.discard_equipment(uid).get("ok", true)))
	flow.toggle_lock(uid)
	_check("unlock sells", bool(flow.sell_equipment(uid).get("ok", false)))

func _discard() -> void:
	var flow := _flow()
	var uid := str(flow.inventory.add_item("iron_sword")["uid"])
	_check("discard removes", bool(flow.discard_equipment(uid).get("ok", false)) and flow.inventory.find(uid).is_empty())

func _consumable() -> void:
	var flow := _flow()
	var knight := _knight(flow)
	knight.hp_pct = 0.4
	_check("starter potions x2", flow.inventory.stack_qty("healing_potion") == 2)
	flow.use_consumable("healing_potion")
	_check("potion heals", knight.hp_pct > 0.4)
	_check("potion decrements", flow.inventory.stack_qty("healing_potion") == 1)
	flow.use_consumable("healing_potion")
	_check("empty potion rejected", not bool(flow.use_consumable("healing_potion").get("ok", true)))

func _relic() -> void:
	var flow := _flow()
	var knight := _knight(flow)
	var before: float = flow.party.battle_stats_for(knight).attack
	flow.inventory.add_item("frostbell")
	_check("relic buffs party atk", is_equal_approx(flow.party.battle_stats_for(knight).attack, before * 1.05))

func _snapshot() -> void:
	var flow := _flow()
	flow.state.gold = 77
	var uid := str(flow.inventory.add_item("iron_sword")["uid"])
	flow.party.equip(flow.party.members[0], "weapon", uid)
	flow.inventory.add_item("frost_shard")
	var loaded := RunFlow.new()
	_check("shop snapshot loads", loaded.load_snapshot(flow.snapshot()))
	_check("gold persists", loaded.state.gold == 77)
	_check("equipment persists", str(loaded.party.members[0].equipment.get("weapon", "")) == uid)
	_check("stacks persist", loaded.inventory.stack_qty("frost_shard") == 1)
	_check("equip survives reload", is_equal_approx(loaded.party.battle_stats_for(loaded.party.members[0]).attack, flow.party.battle_stats_for(flow.party.members[0]).attack))

func _rarity() -> void:
	_check("rarity order", Rarity.rank_of("common") < Rarity.rank_of("uncommon") and Rarity.rank_of("rare") < Rarity.rank_of("epic"))
	_check("epic color set", Rarity.color_for("epic") != Color.WHITE)

func _starter_kit() -> void:
	var flow := _flow()
	_check("new run potions", flow.inventory.stack_qty("healing_potion") == 2)
