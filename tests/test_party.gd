extends SceneTree

## Prompt 03 drills: synergies, xp, healer, taunt, kiting, wounded carryover.
## Run: godot --headless --path . --script res://tests/test_party.gd

var _failures := 0

func _initialize() -> void:
	_run_all()
	quit(_failures)

func _check(label: String, condition: bool) -> void:
	print("PARTY %s: %s" % [label, "PASS" if condition else "FAIL"])
	if not condition:
		_failures += 1

func _arena() -> BattleController:
	var arena := BattleController.new()
	root.add_child(arena)
	return arena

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
	_synergies()
	_xp_curve()
	_healer()
	_taunt()
	_kite()
	_wounded_carryover()
	_resistances()

func _synergies() -> void:
	var party := Party.default_party()
	var active := party.compute_synergies()
	_check("vanguard active at 2", int(active["vanguard"]["tier"]) == 2)
	_check("oathbound tier 4", int(active["oathbound"]["tier"]) == 4)
	_check("deadeye inactive at 1", int(active["deadeye"]["tier"]) == 0)
	_check("faith inactive at 1", int(active["faith"]["tier"]) == 0)
	var knight_stats: UnitStats = party.battle_stats_for(party.members[0])
	_check("knight hp 130*1.25", is_equal_approx(knight_stats.max_hp, 162.5))
	_check("knight atk 11*1.12", is_equal_approx(knight_stats.attack, 12.32))
	_check("knight def 5+2", is_equal_approx(knight_stats.defense, 7.0))

func _xp_curve() -> void:
	var hero := HeroInstance.new()
	hero.hero_id = "knight"
	var gained: int = hero.gain_xp(250)
	_check("250xp gains 1 level", gained == 1 and hero.level == 2 and hero.xp == 150)
	var party := Party.new()
	party.members.append(hero)
	var grown: UnitStats = party.battle_stats_for(hero)
	_check("level 2 grows attack", grown.attack > 11.0)

func _healer() -> void:
	var arena := _arena()
	var healer: BattleUnit = arena.add_unit("Priest", "heroes", _stats(65.0, 7.0, 170.0), Vector2(100, 250), false, 0.0, "healer")
	var ally: BattleUnit = arena.add_unit("Knight", "heroes", _stats(100.0, 10.0, 40.0), Vector2(140, 250))
	arena.add_unit("Goblin", "enemies", _stats(60.0, 8.0, 40.0), Vector2(500, 250))
	ally.take_damage(50.0)
	var before: float = ally.hp
	for i in 200:
		healer._physics_process(1.0 / 60.0)
	_check("healer restores ally", ally.hp > before)
	_check("healer holds position", healer.global_position == Vector2(100, 250))
	arena.queue_free()

func _taunt() -> void:
	var arena := _arena()
	var tank: BattleUnit = arena.add_unit("Tank", "heroes", _stats(130.0, 11.0, 44.0), Vector2(200, 250), false, 0.0, "tank")
	arena.add_unit("Dps", "heroes", _stats(90.0, 14.0, 40.0), Vector2(250, 250))
	var seeker: BattleUnit = arena.add_unit("Orc", "enemies", _stats(80.0, 10.0, 40.0), Vector2(320, 250))
	_check("taunt pulls aggro", arena.acquire_target(seeker) == tank)
	tank.position = Vector2(100, 250)
	_check("taunt out of radius ignored", arena.acquire_target(seeker) != tank)
	arena.queue_free()

func _kite() -> void:
	var arena := _arena()
	var archer: BattleUnit = arena.add_unit("Archer", "heroes", _stats(70.0, 9.0, 200.0), Vector2(100, 250), false, 0.0, "ranged_dps")
	arena.add_unit("Wolf", "enemies", _stats(50.0, 8.0, 40.0), Vector2(160, 250))
	archer._physics_process(1.0)
	_check("ranged kites away", archer.global_position.x < 100.0)
	arena.queue_free()

func _wounded_carryover() -> void:
	var arena := _arena()
	var hero := HeroInstance.new()
	hero.hero_id = "knight"
	arena.add_unit("Knight", "heroes", _stats(100.0, 10.0, 40.0), Vector2(100, 250), false, 0.0, "tank", "physical", {}, hero)
	var unit: BattleUnit = arena.units[0]
	unit.take_damage(30.0)
	arena._finish(true)
	_check("hp fraction written back", is_equal_approx(hero.hp_pct, 0.7))
	arena.queue_free()

func _resistances() -> void:
	_check("fire resist 25pct", is_equal_approx(DamageResolver.apply_resistance(100.0, "fire", {"fire": 0.25}), 75.0))
	_check("unknown type unchanged", is_equal_approx(DamageResolver.apply_resistance(100.0, "ice", {"fire": 0.25}), 100.0))
