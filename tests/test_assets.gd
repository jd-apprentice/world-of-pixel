extends SceneTree

## Prompt 09 drills: registry paths, SpriteFrames assembly, backgrounds,
## audit state, animation mapping through the new player.
## Run: godot --headless --path . --script res://tests/test_assets.gd

var _failures := 0

func _initialize() -> void:
	_run_all()
	quit(_failures)

func _check(label: String, condition: bool) -> void:
	print("ASSET %s: %s" % [label, "PASS" if condition else "FAIL"])
	if not condition:
		_failures += 1

func _run_all() -> void:
	_paths()
	_frames()
	_backgrounds()
	_audit()
	_anim_names()

func _paths() -> void:
	_check("knight resolves", AssetRegistry.unit_sheet("heroes", "knight").ends_with("knight.png"))
	_check("missing returns empty", AssetRegistry.unit_sheet("heroes", "nope") == "")
	_check("missing portrait empty", AssetRegistry.portrait("heroes", "nope") == "")
	_check("icon resolves", AssetRegistry.item_icon("iron_sword").ends_with("iron_sword.png"))
	_check("unknown icon empty", AssetRegistry.item_icon("nope") == "")
	_check("vfx resolves", AssetRegistry.vfx("impact").ends_with("impact.png"))
	_check("bg resolves", AssetRegistry.background("zone_glacier", "back").ends_with("zone_glacier_back.png"))
	_check("missing bg empty", AssetRegistry.background("zone_nope", "back") == "")

func _frames() -> void:
	var frames := AssetRegistry.load_sheet(AssetRegistry.unit_sheet("heroes", "knight"))
	_check("sheet builds", frames != null)
	if frames == null:
		return
	_check("six named anims", frames.has_animation("idle") and frames.has_animation("move") and frames.has_animation("attack") and frames.has_animation("hit") and frames.has_animation("cast") and frames.has_animation("death"))
	_check("idle loops 2f", frames.get_frame_count("idle") == 2)
	_check("attack once", not frames.get_animation_loop("attack"))
	_check("missing sheet null", AssetRegistry.load_sheet("res://nope.png") == null)

func _backgrounds() -> void:
	var arena := BattleController.new()
	root.add_child(arena)
	arena.start_encounter("zone1_node1")
	var layers := 0
	for child in arena.get_children():
		if child is Sprite2D:
			layers += 1
	_check("bg layers spawn", layers == 3)
	arena.queue_free()

func _audit() -> void:
	var missing := AssetRegistry.audit()
	_check("no missing required art", missing.is_empty())

func _anim_names() -> void:
	var unit := BattleUnit.new()
	root.add_child(unit)
	var stats := UnitStats.new()
	unit.setup("T", "heroes", stats, null)
	unit.set_sprite_sheet(load(AssetRegistry.unit_sheet("heroes", "knight")))
	_check("anim player built", unit._anim != null and unit._anim.visible)
	unit.state = BattleUnit.State.MOVING
	unit._play_state_anim()
	_check("move anim plays", unit._anim.animation == "move")
	unit.queue_free()
