extends Node

## Run host. Owns the Party and a RunFlow, maps flow events to screens,
## autosaves snapshots, records meta on run end. No combat rules here.

const SCREEN_PREPARATION := "preparation"
const SCREEN_ROSTER := "roster"
const SCREEN_BATTLE := "battle"
const SCREEN_REWARD := "reward"
const SCREEN_EVENT := "event"
const SCREEN_REST := "rest"
const SCREEN_SHOP := "shop"
const SCREEN_INVENTORY := "inventory"
const SCREEN_SUMMARY := "summary"

const KIND_SCREENS := {
	"fight": SCREEN_BATTLE,
	"elite": SCREEN_BATTLE,
	"boss": SCREEN_BATTLE,
	"event": SCREEN_EVENT,
	"shop": SCREEN_SHOP,
	"rest": SCREEN_REST,
}

var party: Party
var flow := RunFlow.new()
var current_encounter_id: String = ""
var current_screen: String = SCREEN_PREPARATION
var last_victory: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	party = Party.default_party()
	_bind_flow()

func _bind_flow() -> void:
	flow.node_changed.connect(_on_node_changed)
	flow.reward_ready.connect(_on_reward_ready)
	flow.run_ended.connect(_on_run_ended)
	flow.party = party
	party.inventory = flow.inventory

func has_save() -> bool:
	return not SaveManager.load_run_snapshot().is_empty()

func start_run(seed_value: int = 0) -> bool:
	if seed_value == 0:
		seed_value = randi()
	if not flow.start_new("zone_glacier", seed_value):
		return false
	party = flow.party
	_autosave()
	show_screen(SCREEN_PREPARATION)
	EventBus.run_started.emit("run_%d" % seed_value)
	return true

func continue_run() -> bool:
	var data := SaveManager.load_run_snapshot()
	if not flow.load_snapshot(data):
		return false
	party = flow.party
	_autosave()
	_show_current_node()
	EventBus.run_started.emit("run_continued")
	return true

func begin_current_battle() -> void:
	current_encounter_id = flow.current_ref()
	EventBus.battle_requested.emit(current_encounter_id)
	show_screen(SCREEN_BATTLE)

func report_battle_result(victory: bool) -> void:
	last_victory = victory
	party = flow.party
	flow.report_battle(victory)
	if victory:
		_autosave()

func claim_reward(boon_id: String) -> Dictionary:
	var result: Dictionary = flow.claim_reward(boon_id)
	party = flow.party
	if bool(result.get("ok", false)):
		_autosave()
		EventBus.reward_claimed.emit("reward_taken")
	return result

func choose_event_option(index: int) -> Dictionary:
	var result: Dictionary = flow.choose_event_option(index)
	party = flow.party
	_autosave()
	return result

func finish_event() -> void:
	flow.finish_event()
	party = flow.party
	_autosave()

func apply_rest(index: int) -> Dictionary:
	var result: Dictionary = flow.apply_rest(index)
	party = flow.party
	_autosave()
	return result

func finish_rest() -> void:
	flow.finish_rest()
	party = flow.party
	_autosave()

func leave_shop() -> void:
	flow.leave_shop()
	_autosave()
	_show_current_node()

func party_battle_stats(hero: HeroInstance) -> UnitStats:
	return party.battle_stats_for(hero)

func shop_open() -> void:
	flow.open_shop()

func shop_buy(uid: String) -> Dictionary:
	var result: Dictionary = flow.buy_offer(uid)
	party = flow.party
	_autosave()
	return result

func shop_reroll() -> Dictionary:
	var result: Dictionary = flow.reroll_shop()
	_autosave()
	return result

func inv_equip(hero_index: int, slot: String, uid: String) -> Dictionary:
	if hero_index < 0 or hero_index >= party.members.size():
		return {"ok": false, "reason": "no hero"}
	var result: Dictionary = party.equip(party.members[hero_index], slot, uid)
	_autosave()
	return result

func inv_unequip(hero_index: int, slot: String) -> Dictionary:
	if hero_index < 0 or hero_index >= party.members.size():
		return {"ok": false, "reason": "no hero"}
	var result: Dictionary = party.unequip(party.members[hero_index], slot)
	_autosave()
	return result

func inv_sell(uid: String) -> Dictionary:
	var result: Dictionary = flow.sell_equipment(uid)
	_autosave()
	return result

func inv_discard(uid: String) -> Dictionary:
	var result: Dictionary = flow.discard_equipment(uid)
	_autosave()
	return result

func inv_lock(uid: String) -> Dictionary:
	var result: Dictionary = flow.toggle_lock(uid)
	_autosave()
	return result

func inv_use(item_id: String) -> Dictionary:
	var result: Dictionary = flow.use_consumable(item_id)
	party = flow.party
	_autosave()
	return result

func inv_sell_stack(item_id: String) -> Dictionary:
	var result: Dictionary = flow.sell_stack(item_id)
	_autosave()
	return result

func show_screen(screen_id: String) -> void:
	current_screen = screen_id
	EventBus.screen_requested.emit(screen_id)

func _on_node_changed(_kind: String) -> void:
	_autosave()
	_show_current_node()

func _on_reward_ready(_info: Dictionary) -> void:
	_autosave()
	show_screen(SCREEN_REWARD)

func _on_run_ended(victory: bool) -> void:
	_record_meta(victory)
	show_screen(SCREEN_SUMMARY)

func _show_current_node() -> void:
	var kind := flow.current_kind()
	if KIND_SCREENS.has(kind):
		if str(KIND_SCREENS[kind]) == SCREEN_BATTLE:
			begin_current_battle()
		else:
			show_screen(str(KIND_SCREENS[kind]))
	else:
		show_screen(SCREEN_PREPARATION)

func _autosave() -> void:
	SaveManager.save_run_snapshot(flow.snapshot())

func _record_meta(victory: bool) -> void:
	var meta := SaveManager.load_meta()
	meta["runs_completed"] = int(meta.get("runs_completed", 0)) + 1
	meta["total_gold"] = int(meta.get("total_gold", 0)) + flow.state.gold_earned
	meta["best_node"] = maxi(int(meta.get("best_node", 0)), flow.state.node_index)
	if victory:
		meta["runs_won"] = int(meta.get("runs_won", 0)) + 1
	SaveManager.save_meta(meta)

func wipe_progress() -> bool:
	var ok := SaveManager.wipe_progress()
	party = Party.default_party()
	flow = RunFlow.new()
	_bind_flow()
	show_screen(SCREEN_PREPARATION)
	return ok
