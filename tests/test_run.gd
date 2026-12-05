extends SceneTree

## Prompt 05 drills: fixed path, idempotent rewards, events, rest,
## defeat and victory, snapshot roundtrip. No autoloads needed.
## Run: godot --headless --path . --script res://tests/test_run.gd

var _failures := 0

func _initialize() -> void:
	_run_all()
	quit(_failures)

func _check(label: String, condition: bool) -> void:
	print("RUN %s: %s" % [label, "PASS" if condition else "FAIL"])
	if not condition:
		_failures += 1

func _flow(seed_value: int = 42) -> RunFlow:
	var flow := RunFlow.new()
	if not flow.start_new("zone_glacier", seed_value):
		_failures += 1
		print("RUN start_new failed")
	return flow

func _run_all() -> void:
	_path()
	_determinism()
	_claim_flow()
	_idempotency()
	_event()
	_rest()
	_defeat()
	_victory()
	_snapshot()
	_reject_finished()
	_shop()

func _path() -> void:
	var flow := _flow()
	var kinds: Array = []
	for node in flow.state.nodes:
		kinds.append(str(node["kind"]))
	_check("5 node fixed path", kinds == ["fight", "event", "rest", "elite", "boss"])

func _determinism() -> void:
	var a := _flow(42)
	var b := _flow(42)
	a.report_battle(true)
	b.report_battle(true)
	_check("same seed same gold", int(a.pending["gold"]) == int(b.pending["gold"]))

func _claim_flow() -> void:
	var flow := _flow()
	flow.report_battle(true)
	_check("pending reward set", not flow.pending.is_empty())
	var gold: int = int(flow.pending["gold"])
	var result: Dictionary = flow.claim_reward("war_chest")
	_check("claim ok with boon gold", bool(result.get("ok", false)) and int(result.get("gold", 0)) == gold + 15)
	_check("gold lands in run", flow.state.gold == gold + 15)
	_check("claim advances", flow.current_kind() == "event")

func _idempotency() -> void:
	var flow := _flow()
	flow.report_battle(true)
	var pending_copy: Dictionary = flow.pending.duplicate()
	var uid := str(flow.pending["uid"])
	var first: Dictionary = flow.claim_reward("war_chest")
	_check("first claim ok", bool(first.get("ok", false)))
	var after_first: int = flow.state.gold
	flow.pending = pending_copy
	var replay: Dictionary = flow.claim_reward("war_chest")
	_check("double claim rejected", not bool(replay.get("ok", true)))
	_check("no double gold", flow.state.gold == after_first)
	_check("uid recorded", flow.state.claimed.has(uid))

func _event() -> void:
	var flow := _flow()
	flow.state.node_index = 1
	var options: Array = flow.event_options()
	_check("event has options", options.size() == 3)
	var before: int = flow.state.gold
	var result: Dictionary = flow.choose_event_option(0)
	_check("option pays gold", flow.state.gold == before + 12)
	_check("result text shown", str(result.get("result", "")).length() > 0)
	_check("event waits confirm", flow.current_kind() == "event")
	flow.finish_event()
	_check("confirm advances", flow.current_kind() == "rest")

func _rest() -> void:
	var flow := _flow()
	flow.state.node_index = 2
	flow.party.members[0].hp_pct = 0.2
	var result: Dictionary = flow.apply_rest(0)
	_check("rest heals", flow.party.members[0].hp_pct > 0.2)
	_check("rest waits confirm", flow.current_kind() == "rest")
	flow.finish_rest()
	_check("rest advances", flow.current_kind() == "elite")

func _defeat() -> void:
	var ended: Array = []
	var flow := _flow()
	flow.run_ended.connect(func(victory: bool) -> void: ended.append(victory))
	flow.report_battle(false)
	_check("defeat ends run", flow.state.status == "defeat" and ended == [false])
	flow.report_battle(true)
	_check("dead run ignores battles", flow.state.fights_won == 0)

func _victory() -> void:
	var ended: Array = []
	var flow := _flow()
	flow.run_ended.connect(func(victory: bool) -> void: ended.append(victory))
	flow.state.node_index = 4
	flow.report_battle(true)
	_check("boss drops boss table", str(flow.pending["uid"]).begins_with("zone1_boss"))
	flow.claim_reward("patch_up")
	_check("clearing boss wins run", flow.state.status == "victory" and ended == [true])

func _snapshot() -> void:
	var flow := _flow()
	flow.report_battle(true)
	flow.claim_reward("training")
	flow.party.members[1].hp_pct = 0.5
	var snap := flow.snapshot()
	var loaded := RunFlow.new()
	_check("snapshot loads", loaded.load_snapshot(snap))
	_check("node restored", loaded.current_kind() == "event")
	_check("gold restored", loaded.state.gold == flow.state.gold)
	_check("claimed restored", loaded.state.claimed == flow.state.claimed)
	_check("hp restored", is_equal_approx(loaded.party.members[1].hp_pct, 0.5))

func _reject_finished() -> void:
	var loaded := RunFlow.new()
	var snap := {"status": "victory"}
	_check("finished snapshot rejected", not loaded.load_snapshot(snap))

func _shop() -> void:
	var flow := _flow()
	flow.leave_shop()
	_check("shop leave advances", flow.state.node_index == 1)
