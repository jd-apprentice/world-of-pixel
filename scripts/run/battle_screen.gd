class_name BattleScreen
extends Control

## Real battle host. Builds an arena from the run party and the current
## encounter, reports the result to RunManager. Rebuilt on every entry.

const ArenaScene: PackedScene = preload("res://scenes/battle/battle_arena.tscn")

var _arena: BattleController = null
var _status: Label

func _ready() -> void:
	var title := Label.new()
	title.text = "BATTLE"
	title.add_theme_font_size_override("font_size", 16)
	title.position = Vector2(8, 44)
	add_child(title)
	_status = Label.new()
	_status.add_theme_font_size_override("font_size", 13)
	_status.position = Vector2(8, 300)
	add_child(_status)
	visibility_changed.connect(_on_visibility)

func _on_visibility() -> void:
	if visible:
		_begin()

func _begin() -> void:
	_clear()
	if RunManager.flow == null or not RunManager.flow.state.is_ongoing():
		return
	var kind := RunManager.flow.current_kind()
	if kind != "fight" and kind != "elite" and kind != "boss":
		return
	_arena = ArenaScene.instantiate()
	add_child(_arena)
	_spawn_party()
	_arena.battle_finished.connect(_on_finished, CONNECT_ONE_SHOT)
	_arena.start_encounter(RunManager.flow.current_ref())
	_status.text = "Wave battle: %s" % RunManager.flow.current_ref()
	_arena.start_battle()

func _spawn_party() -> void:
	var slots := [Vector2(110, 120), Vector2(90, 175), Vector2(110, 230), Vector2(90, 285)]
	var index := 0
	for hero in RunManager.party.members:
		var definition: HeroDefinition = hero.load_definition()
		if definition == null or hero.hp_pct <= 0.0:
			continue
		var lane: Vector2 = slots[index % slots.size()]
		_arena.add_unit(definition.display_name, "heroes", RunManager.party.battle_stats_for(hero), lane, false, 0.0, definition.role, definition.damage_type, definition.resistances, hero)
		index += 1

func _clear() -> void:
	if is_instance_valid(_arena):
		_arena.queue_free()
	_arena = null

func _on_finished(victory: bool) -> void:
	_status.text = "RESULT: %s" % ("VICTORY" if victory else "DEFEAT")
	RunManager.report_battle_result(victory)
