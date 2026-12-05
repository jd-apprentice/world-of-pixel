class_name BattleController
extends Node2D

## Owns one encounter simulation. Spawns units, runs the end check,
## relays unit signals as battle-level signals. Holds no UI and no balance.
## End rule: heroes dead (even with mutual wipe) means defeat.
## Timeout compares total HP fractions. Both rules are M1 stubs.

signal unit_spawned(unit: BattleUnit)
signal health_changed(unit: BattleUnit, hp: float, max_hp: float)
signal damage_received(unit: BattleUnit, amount: float, is_crit: bool)
signal unit_died(unit: BattleUnit)
signal status_applied(unit: BattleUnit, status_id: String)
signal battle_started
signal battle_finished(victory: bool)
signal wave_started(wave: int, total: int)
signal boss_phase_changed(unit: BattleUnit, phase: int)

const UnitScene: PackedScene = preload("res://scenes/battle/unit.tscn")
const ProjectileScene: PackedScene = preload("res://scenes/battle/projectile.tscn")

var clock := BattleClock.new()
var debug_log_enabled: bool = false
var max_battle_time: float = 180.0

var units: Array[BattleUnit] = []
var running: bool = false
var finished: bool = false
var result_victory: bool = false
var director: EncounterDirector = null
var reduced_flashes: bool = false

var _elapsed: float = 0.0

func clock_scale(delta: float) -> float:
	return clock.scale(delta)

func log_debug(message: String) -> void:
	if debug_log_enabled:
		print("[BATTLE] %s" % message)

func add_unit(p_name: String, p_team: String, p_stats: UnitStats, p_position: Vector2, p_heavy: bool = false, p_telegraph: float = 0.0, p_role: String = "melee_dps", p_damage_type: String = "physical", p_resistances: Dictionary = {}, p_hero: HeroInstance = null) -> BattleUnit:
	var unit: BattleUnit = UnitScene.instantiate()
	var stats_copy: UnitStats = p_stats.duplicate()
	add_child(unit)
	unit.hero_ref = p_hero
	unit.reduced_flashes = reduced_flashes
	unit.setup(p_name, p_team, stats_copy, self, p_heavy, p_telegraph, p_role, p_damage_type, p_resistances)
	unit.position = p_position
	unit.health_changed.connect(_on_unit_health.bind(unit))
	unit.damage_received.connect(_on_unit_damaged.bind(unit))
	unit.died.connect(_on_unit_died)
	unit.status_applied.connect(_on_unit_status.bind(unit))
	units.append(unit)
	unit_spawned.emit(unit)
	log_debug("spawned %s (%s) hp=%.0f" % [p_name, p_team, stats_copy.max_hp])
	return unit

func remove_unit(unit: BattleUnit) -> void:
	units.erase(unit)
	if is_instance_valid(unit):
		unit.queue_free()

func acquire_target(unit: BattleUnit) -> BattleUnit:
	return TargetingService.acquire(unit, units)

func spawn_projectile(source: BattleUnit, target: BattleUnit) -> void:
	var roll: Dictionary = DamageResolver.compute(source.stats.attack, target.stats.defense, source.stats.crit_chance, source.stats.crit_damage)
	var shot: BattleProjectile = ProjectileScene.instantiate()
	add_child(shot)
	shot.setup(source.global_position, target, 240.0, float(roll["amount"]), bool(roll["is_crit"]), source, self, source.damage_type)
	log_debug("%s fires at %s (%.1f)" % [source.display_name, target.display_name, float(roll["amount"])])

## Most injured ally below full HP inside the seeker's range. Used by healers.
func find_heal_target(seeker: BattleUnit) -> BattleUnit:
	var best: BattleUnit = null
	var best_fraction := 1.0
	for unit in units:
		if unit == seeker or not is_instance_valid(unit):
			continue
		if not unit.is_alive_unit() or unit.team != seeker.team:
			continue
		var fraction: float = unit.hp / unit.stats.max_hp
		if fraction >= best_fraction:
			continue
		if seeker.global_position.distance_to(unit.global_position) > seeker.stats.attack_range:
			continue
		best_fraction = fraction
		best = unit
	return best

func start_battle() -> void:
	if running:
		return
	running = true
	_elapsed = 0.0
	battle_started.emit()
	log_debug("battle started (%d units)" % units.size())
	_check_end()

func set_paused(value: bool) -> void:
	clock.set_paused(value)
	log_debug("paused=%s" % str(value))

func toggle_pause() -> void:
	set_paused(not clock.paused)

func set_speed(value: float) -> void:
	clock.set_speed(value)
	log_debug("speed=%.0fx" % clock.time_scale)

func alive_count(team: String) -> int:
	return TargetingService.count_alive(units, team)

func all_units() -> Array[BattleUnit]:
	return units

func hp_fraction(team: String) -> float:
	var total := 0.0
	var current := 0.0
	for unit in units:
		if is_instance_valid(unit) and unit.team == team:
			total += unit.stats.max_hp
			current += maxf(0.0, unit.hp)
	if total <= 0.0:
		return 0.0
	return current / total

func _physics_process(delta: float) -> void:
	if not running or finished:
		return
	var step: float = clock.scale(delta)
	if step <= 0.0:
		return
	_elapsed += step
	if _elapsed >= max_battle_time:
		var heroes_frac: float = hp_fraction("heroes")
		var enemies_frac: float = hp_fraction("enemies")
		log_debug("timeout heroes=%.2f enemies=%.2f" % [heroes_frac, enemies_frac])
		_finish(heroes_frac >= enemies_frac)
		return
	_tick_vfx()
	_check_end()

func _tick_vfx() -> void:
	if _bg_layers.is_empty() and _vfx.is_empty():
		return
	if _bg_layers.size() >= 2:
		_bg_layers[1].position.x = 320.0 + sin(_elapsed * 0.3) * 4.0
	if _bg_layers.size() >= 3:
		_bg_layers[2].position.x = 320.0 + sin(_elapsed * 0.5) * 2.0
	var alive: Array[AnimatedSprite2D] = []
	for shot in _vfx:
		if is_instance_valid(shot):
			alive.append(shot)
	_vfx = alive
	for shot in _vfx:
		shot.speed_scale = 0.0 if clock.paused else clock.time_scale

func _check_end() -> void:
	if finished:
		return
	var heroes := alive_count("heroes")
	var enemies := alive_count("enemies")
	if heroes == 0:
		_finish(false)
	elif enemies == 0:
		if director != null and director.has_next():
			_spawn_wave()
		else:
			_finish(true)

func start_encounter(encounter_id: String) -> bool:
	var definition := EncounterDirector.load_definition(encounter_id)
	if definition == null:
		push_warning("BattleController: missing encounter %s" % encounter_id)
		return false
	director = EncounterDirector.new()
	director.setup(definition)
	_setup_background(definition.zone_id)
	_spawn_wave()
	return true

var _bg_layers: Array[Sprite2D] = []
var _vfx: Array[AnimatedSprite2D] = []

## Zone backgrounds. Missing layers fall back to nothing, never crash.
func _setup_background(zone_id: String) -> void:
	for layer in _bg_layers:
		if is_instance_valid(layer):
			layer.queue_free()
	_bg_layers.clear()
	var depth := 0
	for layer_name in ["back", "mid", "front"]:
		var path := AssetRegistry.background(zone_id, layer_name)
		if path.is_empty():
			continue
		var sprite := Sprite2D.new()
		sprite.texture = ResourceLoader.load(path) as Texture2D
		sprite.position = Vector2(320, 180)
		sprite.z_index = -30 + depth * 10
		add_child(sprite)
		move_child(sprite, depth)
		_bg_layers.append(sprite)
		depth += 1

## One-shot effect. Driven by the sim clock so pause freezes it.
func spawn_vfx(effect: String, pos: Vector2) -> void:
	var path := AssetRegistry.vfx(effect)
	if path.is_empty():
		return
	var strip := ResourceLoader.load(path) as Texture2D
	if strip == null:
		return
	var frames := SpriteFrames.new()
	frames.add_animation("play")
	frames.set_animation_loop("play", false)
	frames.set_animation_speed("play", 10.0)
	for i in range(4):
		var region := AtlasTexture.new()
		region.atlas = strip
		region.region = Rect2(i * 24, 0, 24, 24)
		frames.add_frame("play", region)
	var shot := AnimatedSprite2D.new()
	shot.frames = frames
	shot.position = pos
	add_child(shot)
	shot.play("play")
	shot.animation_finished.connect(shot.queue_free)
	_vfx.append(shot)

func _spawn_wave() -> void:
	var spawned: int = director.spawn_next(self)
	var mult: float = director.wave_mult(director.current_wave)
	log_debug("wave %d/%d mult=%.2f spawned=%d" % [director.current_wave, director.total_waves(), mult, spawned])
	wave_started.emit(director.current_wave, director.total_waves())

## Spawns one enemy from a definition with a wave multiplier.
func spawn_enemy(definition: EnemyDefinition, position: Vector2, mult: float = 1.0) -> BattleUnit:
	var stats := UnitStats.new()
	var base: UnitStats = definition.base_stats
	stats.max_hp = base.max_hp * mult
	stats.attack = base.attack * mult
	stats.defense = base.defense
	stats.attack_speed = base.attack_speed
	stats.attack_range = base.attack_range
	stats.move_speed = base.move_speed
	stats.crit_chance = base.crit_chance
	stats.crit_damage = base.crit_damage
	var unit := add_unit(definition.display_name, "enemies", stats, position, false, 0.0, definition.role, definition.damage_type, definition.resistances)
	unit.set_sprite_sheet(definition.sprite_sheet)
	if definition.is_elite:
		unit.apply_elite(definition.elite_mods)
	if definition.is_boss:
		unit.configure_boss(definition.phases, definition.splash_radius)
		unit.is_heavy = true
		unit.telegraph_time = 1.0
	if definition.role == "summoner":
		unit.configure_summoner(definition.summon_id, definition.summon_cooldown, definition.summon_cap)
	return unit

## Summoner spawn. Capped by the caller. Returns null on bad data.
func spawn_summon(owner: BattleUnit, enemy_id: String) -> BattleUnit:
	var definition := EncounterDirector.load_enemy(enemy_id)
	if definition == null:
		return null
	var offset := Vector2(-40.0, 24.0 if owner.position.y < 180.0 else -24.0)
	var child := spawn_enemy(definition, owner.position + offset, 1.0)
	log_debug("%s summons %s" % [owner.display_name, definition.display_name])
	return child

func notify_phase(unit: BattleUnit) -> void:
	boss_phase_changed.emit(unit, unit.phase)
	log_debug("%s enters phase %d" % [unit.display_name, unit.phase])

func _finish(victory: bool) -> void:
	if finished:
		return
	finished = true
	result_victory = victory
	_write_back_hp()
	log_debug("battle finished victory=%s" % str(victory))
	battle_finished.emit(victory)

## Wounded persistence: surviving HP fractions return to the HeroInstance.
func _write_back_hp() -> void:
	for unit in units:
		if is_instance_valid(unit) and unit.hero_ref != null:
			unit.hero_ref.hp_pct = clampf(unit.hp / unit.stats.max_hp, 0.0, 1.0)

func _on_unit_health(hp: float, max_hp: float, unit: BattleUnit) -> void:
	health_changed.emit(unit, hp, max_hp)

func _on_unit_damaged(amount: float, is_crit: bool, unit: BattleUnit) -> void:
	damage_received.emit(unit, amount, is_crit)
	log_debug("%s takes %.1f%s" % [unit.display_name, amount, " CRIT" if is_crit else ""])

func _on_unit_died(unit: BattleUnit) -> void:
	unit_died.emit(unit)
	log_debug("%s died" % unit.display_name)

func _on_unit_status(status_id: String, unit: BattleUnit) -> void:
	status_applied.emit(unit, status_id)
	log_debug("%s gains %s" % [unit.display_name, status_id])
