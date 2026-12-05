extends Node2D

## M1 battle test: 2 heroes vs 2 enemies, placeholder art.
## Run in editor (F6) or headless:
##   godot --headless --path . res://tests/test_battle.tscn
## Headless runs at 3x with a fixed seed and quits after the result.
## Keys: P pause, 1/2/3 speed, K kill first enemy, C clear enemies, R reset.

const ArenaScene: PackedScene = preload("res://scenes/battle/battle_arena.tscn")

var arena: BattleController
var _result_label: Label
var _log_label: Label
var _log_lines: Array[String] = []

func _ready() -> void:
	seed(1234)
	_build_arena()
	_build_hud()
	if DisplayServer.get_name() == "headless":
		arena.debug_log_enabled = true
		arena.set_speed(3.0)
	arena.start_battle()

func _build_arena() -> void:
	arena = ArenaScene.instantiate()
	add_child(arena)
	arena.battle_finished.connect(_on_finished)
	arena.unit_died.connect(func(_u: BattleUnit) -> void: _log("died: %s" % _u.display_name))
	arena.damage_received.connect(func(u: BattleUnit, amount: float, crit: bool) -> void: _log("%s -%.0f%s" % [u.display_name, amount, "!" if crit else ""]))
	_spawn_teams()

func _knight_stats() -> UnitStats:
	var s := UnitStats.new()
	s.max_hp = 120.0
	s.attack = 12.0
	s.defense = 4.0
	s.attack_speed = 1.0
	s.attack_range = 44.0
	s.move_speed = 55.0
	s.crit_chance = 0.0
	return s

func _archer_stats() -> UnitStats:
	var s := UnitStats.new()
	s.max_hp = 70.0
	s.attack = 9.0
	s.defense = 1.0
	s.attack_speed = 1.2
	s.attack_range = 200.0
	s.move_speed = 50.0
	s.crit_chance = 0.0
	return s

func _skeleton_stats() -> UnitStats:
	var s := UnitStats.new()
	s.max_hp = 60.0
	s.attack = 8.0
	s.defense = 1.0
	s.attack_speed = 1.0
	s.attack_range = 40.0
	s.move_speed = 58.0
	s.crit_chance = 0.0
	return s

func _cultist_stats() -> UnitStats:
	var s := UnitStats.new()
	s.max_hp = 55.0
	s.attack = 10.0
	s.defense = 0.0
	s.attack_speed = 0.8
	s.attack_range = 190.0
	s.move_speed = 45.0
	s.crit_chance = 0.0
	return s

func _spawn_teams() -> void:
	arena.add_unit("Knight", "heroes", _knight_stats(), Vector2(110, 240))
	arena.add_unit("Archer", "heroes", _archer_stats(), Vector2(90, 254))
	arena.add_unit("Skeleton", "enemies", _skeleton_stats(), Vector2(520, 240))
	arena.add_unit("Cultist", "enemies", _cultist_stats(), Vector2(530, 254), true, 0.8)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_result_label = Label.new()
	_result_label.text = "2v2 test - P pause, 1/2/3 speed, K kill, C clear, R reset"
	_result_label.add_theme_font_size_override("font_size", 14)
	_result_label.position = Vector2(8, 8)
	layer.add_child(_result_label)
	_log_label = Label.new()
	_log_label.add_theme_font_size_override("font_size", 12)
	_log_label.position = Vector2(8, 300)
	layer.add_child(_log_label)
	var buttons := HBoxContainer.new()
	buttons.position = Vector2(8, 32)
	layer.add_child(buttons)
	_add_button(buttons, "Pause", arena.toggle_pause)
	_add_button(buttons, "1x", func() -> void: arena.set_speed(1.0))
	_add_button(buttons, "2x", func() -> void: arena.set_speed(2.0))
	_add_button(buttons, "3x", func() -> void: arena.set_speed(3.0))
	_add_button(buttons, "Kill enemy", _kill_first_enemy)
	_add_button(buttons, "Clear enemies", _clear_enemies)
	_add_button(buttons, "Mutual wipe", _mutual_wipe)
	_add_button(buttons, "Reset", _reset)

func _add_button(parent: Container, text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.pressed.connect(action)
	parent.add_child(button)

func _log(message: String) -> void:
	_log_lines.append(message)
	while _log_lines.size() > 4:
		_log_lines.pop_front()
	_log_label.text = "\n".join(_log_lines)

func _first_alive(team: String) -> BattleUnit:
	for unit in arena.units:
		if is_instance_valid(unit) and unit.is_alive_unit() and unit.team == team:
			return unit
	return null

func _kill_first_enemy() -> void:
	var enemy := _first_alive("enemies")
	if enemy != null:
		enemy.take_damage(9999.0)

func _clear_enemies() -> void:
	for unit in arena.units.duplicate():
		if is_instance_valid(unit) and unit.team == "enemies":
			arena.remove_unit(unit)
	_log("enemies cleared (no-target drill)")

func _mutual_wipe() -> void:
	for unit in arena.units:
		if is_instance_valid(unit) and unit.is_alive_unit():
			unit.take_damage(9999.0)
	_log("mutual wipe drill (expect defeat)")

func _reset() -> void:
	for unit in arena.units.duplicate():
		arena.remove_unit(unit)
	arena.finished = false
	arena.running = false
	_spawn_teams()
	_result_label.text = "reset - battle running"
	arena.start_battle()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("battle_pause"):
		arena.toggle_pause()
	elif event.is_action_pressed("battle_speed_1"):
		arena.set_speed(1.0)
	elif event.is_action_pressed("battle_speed_2"):
		arena.set_speed(2.0)
	elif event.is_action_pressed("battle_speed_3"):
		arena.set_speed(3.0)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_K:
				_kill_first_enemy()
			KEY_C:
				_clear_enemies()
			KEY_R:
				_reset()

func _on_finished(victory: bool) -> void:
	_result_label.text = "RESULT: %s (heroes=%d enemies=%d)" % ["VICTORY" if victory else "DEFEAT", arena.alive_count("heroes"), arena.alive_count("enemies")]
	print("TEST_BATTLE result=%s heroes=%d enemies=%d" % ["victory" if victory else "defeat", arena.alive_count("heroes"), arena.alive_count("enemies")])
	if DisplayServer.get_name() == "headless":
		await get_tree().create_timer(0.5).timeout
		get_tree().quit()
