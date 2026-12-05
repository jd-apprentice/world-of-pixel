extends SceneTree

## Prompt 04 drills: roles, elite, boss phases, splash, waves, summons.
## Run: godot --headless --path . --script res://tests/test_enemies.gd

var _failures := 0
var _phase_events: Array = []

func _initialize() -> void:
	_run_all()
	quit(_failures)

func _check(label: String, condition: bool) -> void:
	print("ENEMY %s: %s" % [label, "PASS" if condition else "FAIL"])
	if not condition:
		_failures += 1

func _arena() -> BattleController:
	var arena := BattleController.new()
	root.add_child(arena)
	return arena

func _step(arena: BattleController, n: int, dt: float = 1.0 / 60.0) -> void:
	for i in n:
		for unit in arena.units.duplicate():
			if is_instance_valid(unit):
				unit._physics_process(dt)
		arena._physics_process(dt)
		if arena.finished:
			break

func _stats(hp: float, atk: float, rng: float) -> UnitStats:
	var stats := UnitStats.new()
	stats.max_hp = hp
	stats.attack = atk
	stats.defense = 0.0
	stats.attack_speed = 1.0
	stats.attack_range = rng
	stats.move_speed = 50.0
	stats.crit_chance = 0.0
	return stats

func _run_all() -> void:
	_roles_load()
	_support_heals()
	_summoner_spawns()
	_elite_mods()
	_boss_phases()
	_splash()
	_waves()
	_death_signal()

func _roles_load() -> void:
	var roles := {}
	for enemy_id in ["skeleton", "elf_hunter", "slime", "brute", "acolyte", "broodmother", "brute_elite", "frost_guardian"]:
		var definition := EncounterDirector.load_enemy(enemy_id)
		roles[enemy_id] = definition.role if definition != null else "missing"
	_check("all 7 enemies load", not roles.values().has("missing"))
	_check("brute is tank", roles["brute"] == "tank")
	_check("acolyte is support", roles["acolyte"] == "healer")
	_check("broodmother summons", roles["broodmother"] == "summoner")
	_check("elite flagged", EncounterDirector.load_enemy("brute_elite").is_elite)
	_check("boss flagged", EncounterDirector.load_enemy("frost_guardian").is_boss)

func _support_heals() -> void:
	var arena := _arena()
	var medic: BattleUnit = arena.add_unit("Acolyte", "enemies", _stats(55.0, 6.0, 170.0), Vector2(520, 250), false, 0.0, "healer")
	var brute: BattleUnit = arena.add_unit("Brute", "enemies", _stats(150.0, 10.0, 44.0), Vector2(480, 250))
	brute.take_damage(60.0)
	var before: float = brute.hp
	_step(arena, 150)
	_check("support heals ally", brute.hp > before)
	arena.queue_free()

func _summoner_spawns() -> void:
	var arena := _arena()
	arena.add_unit("Knight", "heroes", _stats(500.0, 5.0, 40.0), Vector2(100, 250))
	var mother: BattleUnit = arena.add_unit("Broodmother", "enemies", _stats(200.0, 1.0, 160.0), Vector2(480, 250), false, 0.0, "summoner")
	mother.configure_summoner("skeleton", 2.0, 2)
	var before: int = arena.units.size()
	_step(arena, 300)
	var summons := 0
	for unit in arena.units:
		if is_instance_valid(unit) and unit.display_name == "Skeleton":
			summons += 1
	_check("summoner spawns skeleton", arena.units.size() > before and summons > 0)
	_check("summon cap holds", summons <= 2)
	arena.queue_free()

func _elite_mods() -> void:
	var arena := _arena()
	var definition := EncounterDirector.load_enemy("brute_elite")
	var elite: BattleUnit = arena.spawn_enemy(definition, Vector2(480, 250))
	_check("elite double hp", is_equal_approx(elite.stats.max_hp, 300.0))
	_check("elite +50pct atk", is_equal_approx(elite.stats.attack, 15.0))
	_check("elite flagged visual", elite.is_elite)
	arena.queue_free()

func _boss_phases() -> void:
	var arena := _arena()
	_phase_events.clear()
	arena.boss_phase_changed.connect(func(_u: BattleUnit, phase: int) -> void: _phase_events.append(phase))
	var definition := EncounterDirector.load_enemy("frost_guardian")
	var boss: BattleUnit = arena.spawn_enemy(definition, Vector2(480, 250))
	arena.start_battle()
	boss.apply_status("burn_test", "damage", 1.0, 30.0, 1.0)
	boss.take_damage(210.0)
	_check("phase 2 triggers", boss.phase == 2)
	_check("phase boosts attack", boss.stats.attack > 18.0)
	_check("phase signal fired", _phase_events == [2])
	_check("phase cleanses statuses", boss._statuses.is_empty())
	arena.queue_free()

func _splash() -> void:
	var arena := _arena()
	var definition := EncounterDirector.load_enemy("frost_guardian")
	var boss: BattleUnit = arena.spawn_enemy(definition, Vector2(400, 250))
	var first: BattleUnit = arena.add_unit("Knight", "heroes", _stats(300.0, 5.0, 40.0), Vector2(450, 240))
	var second: BattleUnit = arena.add_unit("Brawler", "heroes", _stats(300.0, 5.0, 40.0), Vector2(450, 270))
	arena.start_battle()
	_step(arena, 400)
	_check("splash hits both heroes", first.hp < 300.0 and second.hp < 300.0)
	arena.queue_free()

func _waves() -> void:
	var arena := _arena()
	var wave_log: Array = []
	arena.wave_started.connect(func(wave: int, _t: int) -> void: wave_log.append(wave))
	arena.add_unit("Knight", "heroes", _stats(2000.0, 60.0, 44.0), Vector2(110, 250))
	arena.add_unit("Brawler", "heroes", _stats(2000.0, 60.0, 40.0), Vector2(110, 210))
	arena.start_encounter("zone1_waves")
	arena.start_battle()
	_step(arena, 60 * 120)
	_check("two waves spawn", wave_log == [1, 2])
	_check("waves end in victory", arena.finished and arena.result_victory)
	arena.queue_free()

func _death_signal() -> void:
	var arena := _arena()
	var deaths: Array = []
	arena.unit_died.connect(func(unit: BattleUnit) -> void: deaths.append(unit.display_name))
	var goblin: BattleUnit = arena.add_unit("Skeleton", "enemies", _stats(10.0, 1.0, 40.0), Vector2(480, 250))
	arena.start_battle()
	goblin.take_damage(99.0)
	_check("unit_died relays", deaths == ["Skeleton"])
	arena.queue_free()
