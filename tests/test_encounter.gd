extends Node2D

## Prompt 04 visual test: party vs Frost Guardian + Acolyte, with BossBar.
## Run in editor (F6) or headless:
##   godot --headless --path . res://tests/test_encounter.tscn
## Headless runs at 3x with a fixed seed and quits after the result.
## Keys: P pause, 1/2/3 speed, F force phase, K kill adds.

const ArenaScene: PackedScene = preload("res://scenes/battle/battle_arena.tscn")

var arena: BattleController
var _result: Label
var _log: Label
var _lines: Array[String] = []
var _bar: BossBar

func _ready() -> void:
	seed(7)
	arena = ArenaScene.instantiate()
	add_child(arena)
	_spawn_party()
	arena.battle_finished.connect(_on_finished)
	arena.boss_phase_changed.connect(_on_phase)
	arena.unit_died.connect(func(u: BattleUnit) -> void: _print("died: %s" % u.display_name))
	arena.start_encounter("zone1_boss")
	_build_hud()
	_bind_boss()
	arena.start_battle()
	if DisplayServer.get_name() == "headless":
		arena.debug_log_enabled = true
		arena.set_speed(3.0)

func _spawn_party() -> void:
	var party := Party.default_party()
	var slots := [Vector2(110, 232), Vector2(90, 254), Vector2(110, 276), Vector2(90, 296)]
	var index := 0
	for hero in party.members:
		var definition: HeroDefinition = hero.load_definition()
		arena.add_unit(definition.display_name, "heroes", party.battle_stats_for(hero), slots[index], false, 0.0, definition.role, definition.damage_type, definition.resistances, hero)
		index += 1

func _bind_boss() -> void:
	for unit in arena.units:
		if is_instance_valid(unit) and unit.is_boss:
			_bar.bind_boss(unit)
			unit.health_changed.connect(func(_hp: float, _m: float) -> void: _bar.set_phase(unit.phase))

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_bar = BossBar.new()
	_bar.position = Vector2(120, 6)
	layer.add_child(_bar)
	_result = Label.new()
	_result.add_theme_font_size_override("font_size", 14)
	_result.position = Vector2(8, 62)
	layer.add_child(_result)
	_log = Label.new()
	_log.add_theme_font_size_override("font_size", 12)
	_log.position = Vector2(8, 296)
	layer.add_child(_log)
	var buttons := HBoxContainer.new()
	buttons.position = Vector2(8, 84)
	layer.add_child(buttons)
	_add_button(buttons, "Pause", arena.toggle_pause)
	_add_button(buttons, "1x", func() -> void: arena.set_speed(1.0))
	_add_button(buttons, "3x", func() -> void: arena.set_speed(3.0))
	_add_button(buttons, "Force Phase", _force_phase)
	_add_button(buttons, "Kill Adds", _kill_adds)

func _add_button(parent: Container, text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.pressed.connect(action)
	parent.add_child(button)

func _print(message: String) -> void:
	_lines.append(message)
	while _lines.size() > 3:
		_lines.pop_front()
	_log.text = "\n".join(_lines)

func _boss() -> BattleUnit:
	for unit in arena.units:
		if is_instance_valid(unit) and unit.is_boss and unit.is_alive_unit():
			return unit
	return null

func _force_phase() -> void:
	var boss := _boss()
	if boss != null:
		boss.take_damage(boss.stats.max_hp * 0.45)

func _kill_adds() -> void:
	for unit in arena.units.duplicate():
		if is_instance_valid(unit) and not unit.is_boss and unit.team == "enemies":
			unit.take_damage(9999.0)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("battle_pause"):
		arena.toggle_pause()
	elif event.is_action_pressed("battle_speed_1"):
		arena.set_speed(1.0)
	elif event.is_action_pressed("battle_speed_3"):
		arena.set_speed(3.0)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_F:
				_force_phase()
			KEY_K:
				_kill_adds()

func _on_phase(unit: BattleUnit, phase: int) -> void:
	_print("WARNING: %s phase %d" % [unit.display_name, phase])
	_bar.set_phase(phase)
	_bar.warn("phase %d" % phase)

func _on_finished(victory: bool) -> void:
	_result.text = "RESULT: %s" % ("VICTORY" if victory else "DEFEAT")
	print("TEST_ENCOUNTER result=%s" % ("victory" if victory else "defeat"))
	if DisplayServer.get_name() == "headless":
		await get_tree().create_timer(0.5).timeout
		get_tree().quit()
