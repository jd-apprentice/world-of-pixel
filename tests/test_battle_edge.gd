extends SceneTree

## Headless edge case drills for the M1 battle core. No frames needed,
## sim methods are driven directly with fixed steps.
## Run: godot --headless --path . --script res://tests/test_battle_edge.gd

var _failures := 0

func _initialize() -> void:
	_run_all()
	quit(_failures)

func _check(label: String, condition: bool) -> void:
	print("EDGE %s: %s" % [label, "PASS" if condition else "FAIL"])
	if not condition:
		_failures += 1

func _make_stats(hp: float, atk: float, rng: float) -> UnitStats:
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
	_no_targets()
	_mutual_wipe()
	_fizzle()
	_pause_freezes()
	_speed_scales()
	_stun_and_dot()

func _no_targets() -> void:
	var arena := BattleController.new()
	root.add_child(arena)
	arena.add_unit("Solo", "heroes", _make_stats(100.0, 10.0, 40.0), Vector2(100, 150))
	arena.start_battle()
	_check("no-enemies instant victory", arena.finished and arena.result_victory)
	arena.queue_free()

func _mutual_wipe() -> void:
	var arena := BattleController.new()
	root.add_child(arena)
	var hero: BattleUnit = arena.add_unit("H", "heroes", _make_stats(10.0, 10.0, 40.0), Vector2(100, 150))
	var foe: BattleUnit = arena.add_unit("E", "enemies", _make_stats(10.0, 10.0, 40.0), Vector2(140, 150))
	arena.start_battle()
	hero.take_damage(9999.0)
	foe.take_damage(9999.0)
	arena._check_end()
	_check("mutual wipe is defeat", arena.finished and not arena.result_victory)
	arena.queue_free()

func _fizzle() -> void:
	var arena := BattleController.new()
	root.add_child(arena)
	var hero: BattleUnit = arena.add_unit("Archer", "heroes", _make_stats(70.0, 9.0, 200.0), Vector2(100, 150))
	var foe: BattleUnit = arena.add_unit("Skeleton", "enemies", _make_stats(60.0, 8.0, 40.0), Vector2(300, 150))
	var shot := BattleProjectile.new()
	root.add_child(shot)
	shot.setup(hero.global_position, foe, 240.0, 10.0, false, hero, arena)
	foe.take_damage(9999.0)
	shot._physics_process(1.0 / 60.0)
	_check("dead target fizzles", shot.is_queued_for_deletion())
	arena.queue_free()

func _pause_freezes() -> void:
	var arena := BattleController.new()
	root.add_child(arena)
	var hero: BattleUnit = arena.add_unit("H", "heroes", _make_stats(100.0, 10.0, 200.0), Vector2(100, 150))
	arena.add_unit("E", "enemies", _make_stats(100.0, 5.0, 40.0), Vector2(120, 150))
	hero._cooldown = 5.0
	arena.set_paused(true)
	hero._physics_process(1.0)
	_check("pause freezes cooldown", is_equal_approx(hero._cooldown, 5.0))
	arena.queue_free()

func _speed_scales() -> void:
	var arena := BattleController.new()
	root.add_child(arena)
	var hero: BattleUnit = arena.add_unit("H", "heroes", _make_stats(100.0, 10.0, 200.0), Vector2(100, 150))
	arena.add_unit("E", "enemies", _make_stats(100.0, 5.0, 40.0), Vector2(120, 150))
	hero._cooldown = 5.0
	arena.set_speed(3.0)
	hero._physics_process(1.0)
	_check("3x scales cooldown", is_equal_approx(hero._cooldown, 2.0))
	arena.queue_free()

func _stun_and_dot() -> void:
	var arena := BattleController.new()
	root.add_child(arena)
	var hero: BattleUnit = arena.add_unit("H", "heroes", _make_stats(100.0, 10.0, 40.0), Vector2(100, 150))
	hero.apply_status("stun_test", "stun", 0.0, 2.0)
	hero._physics_process(1.0)
	_check("stun holds unit", hero.state == BattleUnit.State.STUNNED and hero.global_position == Vector2(100, 150))
	hero._stun_left = 0.0
	hero.apply_status("burn_test", "damage", 5.0, 3.0, 1.0)
	var hp_before: float = hero.hp
	hero._physics_process(1.0)
	_check("dot ticks once per second", is_equal_approx(hero.hp, hp_before - 5.0))
	arena.queue_free()
