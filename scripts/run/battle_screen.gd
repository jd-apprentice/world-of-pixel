class_name BattleScreen
extends Control

## Real battle host. Builds an arena from the run party and the current
## encounter, reports the result to RunManager. Rebuilt on every entry.

const ArenaScene: PackedScene = preload("res://scenes/battle/battle_arena.tscn")

var _arena: BattleController = null
var _hud: BattleHud = null

func _ready() -> void:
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
	_arena.reduced_flashes = bool(SaveManager.get_setting("reduced_flashes"))
	add_child(_arena)
	_spawn_party()
	_arena.battle_finished.connect(_on_finished, CONNECT_ONE_SHOT)
	_arena.start_encounter(RunManager.flow.current_ref())
	_hud = BattleHud.new()
	add_child(_hud)
	_hud.setup(_arena, RunManager.flow.current_ref())
	_arena.start_battle()

func _spawn_party() -> void:
	var slots := [Vector2(110, 232), Vector2(90, 254), Vector2(110, 276), Vector2(90, 296)]
	var index := 0
	for hero in RunManager.party.members:
		var definition: HeroDefinition = hero.load_definition()
		if definition == null or hero.hp_pct <= 0.0:
			continue
		var lane: Vector2 = slots[index % slots.size()]
		var spawned := _arena.add_unit(definition.display_name, "heroes", RunManager.party_battle_stats(hero), lane, false, 0.0, definition.role, definition.damage_type, definition.resistances, hero)
		spawned.set_sprite_sheet(definition.sprite_sheet)
		index += 1
func _clear() -> void:
	if is_instance_valid(_hud):
		_hud.queue_free()
	_hud = null
	if is_instance_valid(_arena):
		_arena.queue_free()
	_arena = null

func _on_finished(victory: bool) -> void:
	RunManager.report_battle_result(victory)
