extends Node

## Headless smoke check for the M0 base. Run:
##   godot --headless --path . res://tests/smoke_run.tscn
## Prints PASS lines or errors. No gameplay asserted yet.

func _ready() -> void:
	var checks := 0
	checks += _check("EventBus", get_node_or_null("/root/EventBus"))
	checks += _check("RunManager", get_node_or_null("/root/RunManager"))
	checks += _check("SaveManager", get_node_or_null("/root/SaveManager"))
	var saver: Node = get_node("/root/SaveManager")
	var ok: bool = saver.call("save_meta", {"smoke": true})
	print("SMOKE save_meta atomic write: %s" % ("PASS" if ok else "FAIL"))
	if ok:
		checks += 1
	var loaded: Dictionary = saver.call("load_meta")
	print("SMOKE load_meta roundtrip: %s" % ("PASS" if loaded.get("smoke", false) else "FAIL"))
	if loaded.get("smoke", false):
		checks += 1
	print("SMOKE total passed: %d" % checks)

func _check(label: String, node: Node) -> int:
	if node == null:
		print("SMOKE autoload %s: FAIL" % label)
		return 0
	print("SMOKE autoload %s: PASS" % label)
	return 1
