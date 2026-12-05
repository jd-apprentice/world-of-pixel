class_name BattleUnit
extends Node2D

## Self-driven combatant. Owns its state machine and HP only.
## Target search and projectile spawning go through the controller.
## Never calls methods on other units except take_damage()/heal()/is_alive_unit().
## Unit contract for projectiles: take_damage(), is_alive_unit(), global_position.
## Roles: tank taunts (see TargetingService), ranged_dps kites,
## healer restores the most injured ally in range, others fight normally.

signal health_changed(hp: float, max_hp: float)
signal damage_received(amount: float, is_crit: bool)
signal died(unit: BattleUnit)
signal status_applied(status_id: String)

enum State { IDLE, MOVING, ATTACKING, CASTING, HIT, STUNNED, DEAD }

const MELEE_RANGE := 56.0
const KITE_FRACTION := 0.5
const MIN_POS := Vector2(40, 60)
const MAX_POS := Vector2(600, 300)

var display_name: String = "unit"
var team: String = "heroes"
var role: String = "melee_dps"
var damage_type: String = "physical"
var resistances: Dictionary = {}
var taunting: bool = false
var sprite_sheet: Texture2D = null
var is_elite: bool = false
var is_boss: bool = false
var reduced_flashes: bool = false
var phase: int = 1
var splash_radius: float = 0.0
var stats: UnitStats
var is_heavy: bool = false
var telegraph_time: float = 0.0
var hero_ref: HeroInstance = null

var hp: float = 1.0
var state: int = State.IDLE
var target: BattleUnit = null
var controller: Node = null

var _cooldown: float = 0.0
var _anim_t: float = 0.0
var _anim: AnimatedSprite2D = null
var _anim_name: String = ""
var _telegraph_left: float = 0.0
var _hit_flash: float = 0.0
var _stun_left: float = 0.0
var _recover_left: float = 0.0
var _phase_thresholds: Array = []
var _phase_mods: Array = []
var _summon_id: String = ""
var _summon_cooldown: float = 8.0
var _summon_cap: int = 0
var _summon_timer: float = 0.0
var _summons: Array[BattleUnit] = []
var _statuses: Array[StatusEffect] = []

## Boss setup. phases is an Array of Dictionaries with threshold and mods.
## threshold is the HP fraction that triggers the next phase.
func configure_boss(phases: Array, splash: float) -> void:
	is_boss = true
	splash_radius = splash
	for entry in phases:
		_phase_thresholds.append(float(entry.get("threshold", 0.5)))
		_phase_mods.append(entry)

## Elite setup. Supported keys: max_hp_pct, attack_pct, defense_flat.
func apply_elite(mods: Dictionary) -> void:
	is_elite = true
	stats.max_hp *= 1.0 + float(mods.get("max_hp_pct", 0.0))
	stats.attack *= 1.0 + float(mods.get("attack_pct", 0.0))
	stats.defense += float(mods.get("defense_flat", 0.0))
	hp = stats.max_hp
	scale = Vector2(1.3, 1.3)

func configure_summoner(summon_id: String, cooldown: float, cap: int) -> void:
	_summon_id = summon_id
	_summon_cooldown = cooldown
	_summon_cap = cap
	_summon_timer = cooldown

func setup(p_name: String, p_team: String, p_stats: UnitStats, p_controller: Node, p_heavy: bool = false, p_telegraph: float = 0.0, p_role: String = "melee_dps", p_damage_type: String = "physical", p_resistances: Dictionary = {}) -> void:
	display_name = p_name
	team = p_team
	stats = p_stats
	controller = p_controller
	is_heavy = p_heavy
	telegraph_time = p_telegraph
	role = p_role
	damage_type = p_damage_type
	resistances = p_resistances
	taunting = (role == "tank")
	hp = stats.max_hp * (hero_ref.hp_pct if hero_ref != null else 1.0)
	_ensure_anim()

func _ensure_anim() -> void:
	if _anim == null:
		_anim = AnimatedSprite2D.new()
		_anim.offset = Vector2(0, -28)
		add_child(_anim)
	_refresh_anim()

func set_sprite_sheet(tex: Texture2D) -> void:
	sprite_sheet = tex
	_refresh_anim()

func _refresh_anim() -> void:
	_anim.visible = false
	_anim_name = ""
	if sprite_sheet == null:
		push_error("BattleUnit %s has no sprite sheet" % display_name)
		return
	var frames := AssetRegistry.load_sheet_from(sprite_sheet)
	if frames == null:
		push_error("BattleUnit %s sheet failed to build" % display_name)
		return
	_anim.frames = frames
	_anim.visible = true
	_play_state_anim(true)

## SpriteFrames from an already loaded strip. Registry caches nothing;
## strips are small and shared by reference through ResourceLoader.
func _play_state_anim(force: bool = false) -> void:
	if _anim == null or not _anim.visible:
		return
	var want := "idle"
	match state:
		State.MOVING:
			want = "move"
		State.ATTACKING, State.CASTING:
			want = "attack"
		State.HIT, State.STUNNED:
			want = "hit"
		State.DEAD:
			want = "death"
	if force or want != _anim_name:
		_anim_name = want
		_anim.play(want)

func _sync_anim_clock() -> void:
	if _anim == null or controller == null:
		return
	if controller.clock.paused:
		_anim.speed_scale = 0.0
	else:
		_anim.speed_scale = controller.clock.time_scale
	_anim.flip_h = (team == "enemies")

func is_alive_unit() -> bool:
	return state != State.DEAD

## Visual sync runs on render frames so pause freezes animation too.
func _process(_delta: float) -> void:
	_play_state_anim()
	_sync_anim_clock()
	if _anim != null and _anim.visible:
		if state == State.DEAD:
			_anim.self_modulate = Color(0.35, 0.35, 0.35, 1.0)
		elif _hit_flash > 0.0 and not reduced_flashes:
			_anim.self_modulate = Color(2.5, 2.5, 2.5, 1.0)
		else:
			_anim.self_modulate = Color.WHITE

func _physics_process(delta: float) -> void:
	if state == State.DEAD or controller == null:
		return
	var step: float = controller.clock_scale(delta)
	if step <= 0.0:
		return
	_anim_t += step
	_tick_statuses(step)
	if state == State.DEAD:
		return
	if _stun_left > 0.0:
		_stun_left -= step
		state = State.STUNNED
		queue_redraw()
		return
	if _recover_left > 0.0:
		_recover_left -= step
		state = State.CASTING
		queue_redraw()
		return
	_tick_summon(step)
	if _hit_flash > 0.0:
		_hit_flash -= step
	if _cooldown > 0.0:
		_cooldown -= step
	if role == "healer" and controller != null and controller.has_method("find_heal_target"):
		if controller.find_heal_target(self) != null:
			if _cooldown <= 0.0:
				_try_heal()
			else:
				state = State.IDLE
			queue_redraw()
			return
	_validate_target()
	if target == null:
		state = State.IDLE
		queue_redraw()
		return
	var distance: float = global_position.distance_to(target.global_position)
	if distance > stats.attack_range:
		state = State.MOVING
		var direction: Vector2 = (target.global_position - global_position).normalized()
		global_position += direction * stats.move_speed * step
	elif role == "ranged_dps" and distance < stats.attack_range * KITE_FRACTION:
		state = State.MOVING
		var away: Vector2 = (global_position - target.global_position).normalized()
		global_position += away * stats.move_speed * step
	else:
		_attack_cycle(step)
		queue_redraw()
		return
	global_position = global_position.clamp(MIN_POS, MAX_POS)
	queue_redraw()

func _attack_cycle(step: float) -> void:
	if _cooldown > 0.0:
		state = State.HIT if _hit_flash > 0.0 else State.IDLE
		return
	if is_heavy and telegraph_time > 0.0:
		if _telegraph_left <= 0.0:
			_telegraph_left = telegraph_time
		_telegraph_left -= step
		state = State.CASTING
		if _telegraph_left > 0.0:
			return
		_telegraph_left = 0.0
	_strike()

## Healer priority: most injured ally below full HP, in range. Falls back
## to a normal attack when nobody needs healing.
func _try_heal() -> bool:
	if controller == null or not controller.has_method("find_heal_target"):
		return false
	var ally: BattleUnit = controller.find_heal_target(self)
	if ally == null:
		return false
	state = State.CASTING
	_cooldown = 1.0 / maxf(0.1, stats.attack_speed)
	ally.heal(stats.attack)
	if controller != null and controller.has_method("spawn_vfx"):
		controller.spawn_vfx("heal", ally.global_position + Vector2(0, -20))
	if controller.has_method("log_debug"):
		controller.log_debug("%s heals %s (+%.1f)" % [display_name, ally.display_name, stats.attack])
	return true

func _strike() -> void:
	if target == null or not is_instance_valid(target) or not target.is_alive_unit():
		state = State.IDLE
		target = null
		return
	state = State.ATTACKING
	_cooldown = 1.0 / maxf(0.1, stats.attack_speed)
	if splash_radius > 0.0:
		_splash_strike()
	elif stats.attack_range > MELEE_RANGE:
		controller.spawn_projectile(self, target)
	else:
		_hit_target(target)

func _hit_target(victim: BattleUnit) -> void:
	var roll: Dictionary = DamageResolver.compute(stats.attack, victim.stats.defense, stats.crit_chance, stats.crit_damage)
	var final: float = DamageResolver.apply_resistance(float(roll["amount"]), damage_type, victim.resistances)
	victim.take_damage(final, bool(roll["is_crit"]), self)
	if controller != null and controller.has_method("spawn_vfx"):
		controller.spawn_vfx("impact", victim.global_position + Vector2(0, -20))

func _splash_strike() -> void:
	if controller == null or not controller.has_method("all_units"):
		return
	for victim in controller.all_units():
		if not is_instance_valid(victim) or not victim.is_alive_unit():
			continue
		if victim.team == team:
			continue
		if global_position.distance_to(victim.global_position) > splash_radius:
			continue
		_hit_target(victim)

func take_damage(amount: float, is_crit: bool = false, _source: BattleUnit = null) -> void:
	if state == State.DEAD:
		return
	hp = maxf(0.0, hp - amount)
	_hit_flash = 0.18
	state = State.HIT
	health_changed.emit(hp, stats.max_hp)
	damage_received.emit(amount, is_crit)
	if hp <= 0.0:
		_die()
		return
	_check_phase()

func heal(amount: float) -> void:
	if state == State.DEAD:
		return
	hp = minf(stats.max_hp, hp + amount)
	health_changed.emit(hp, stats.max_hp)

func apply_status(status_id: String, effect_type: String, value: float, duration: float, tick_interval: float = 1.0) -> void:
	if state == State.DEAD:
		return
	_statuses.append(StatusEffect.make(status_id, effect_type, value, duration, tick_interval))
	if effect_type == "stun":
		_stun_left = maxf(_stun_left, duration)
	status_applied.emit(status_id)

func _tick_statuses(step: float) -> void:
	if _statuses.is_empty():
		return
	var expired: Array[StatusEffect] = []
	for fx in _statuses.duplicate():
		if state == State.DEAD:
			break
		for event in fx.advance(step):
			if state == State.DEAD:
				break
			if event["type"] == "damage":
				take_damage(float(event["value"]))
			elif event["type"] == "heal":
				heal(float(event["value"]))
		if state != State.DEAD and fx.is_expired():
			expired.append(fx)
	for fx in expired:
		_statuses.erase(fx)

func _validate_target() -> void:
	if target != null and (not is_instance_valid(target) or not target.is_alive_unit()):
		target = null
	if target == null and controller != null and controller.has_method("acquire_target"):
		target = controller.acquire_target(self)

func _die() -> void:
	state = State.DEAD
	target = null
	_statuses.clear()
	_stun_left = 0.0
	died.emit(self)

func _check_phase() -> void:
	if not is_boss or state == State.DEAD:
		return
	if phase - 1 >= _phase_thresholds.size():
		return
	var fraction: float = hp / stats.max_hp
	if fraction > float(_phase_thresholds[phase - 1]):
		return
	phase += 1
	var mods: Dictionary = _phase_mods[phase - 2]
	stats.attack *= 1.0 + float(mods.get("attack_pct", 0.0))
	stats.attack_speed *= 1.0 + float(mods.get("attack_speed_pct", 0.0))
	stats.defense += float(mods.get("defense_flat", 0.0))
	_statuses.clear()
	_stun_left = 0.0
	_recover_left = 1.0
	_cooldown = 0.0
	if controller != null and controller.has_method("notify_phase"):
		controller.notify_phase(self)

func _tick_summon(step: float) -> void:
	if role != "summoner" or _summon_id.is_empty() or state == State.DEAD:
		return
	var alive: Array[BattleUnit] = []
	for u in _summons:
		if is_instance_valid(u) and u.is_alive_unit():
			alive.append(u)
	_summons = alive
	if _summons.size() >= _summon_cap:
		_summon_timer = _summon_cooldown
		return
	_summon_timer -= step
	if _summon_timer > 0.0:
		return
	_summon_timer = _summon_cooldown
	if controller != null and controller.has_method("spawn_summon"):
		var child: BattleUnit = controller.spawn_summon(self, _summon_id)
		if child != null:
			_summons.append(child)

func _state_letter() -> String:
	match state:
		State.MOVING:
			return "M"
		State.ATTACKING:
			return "A"
		State.CASTING:
			return "+" if role == "healer" else "C"
		State.HIT:
			return "H"
		State.STUNNED:
			return "S"
		State.DEAD:
			return "X"
	return "I"

func _sprite_frame() -> int:
	var blink := int(_anim_t * 6.0) % 2
	match state:
		State.MOVING:
			return 2 + blink
		State.ATTACKING, State.CASTING:
			return 4
		State.HIT, State.STUNNED:
			return 5
		_:
			return blink

func _draw() -> void:
	if is_elite:
		draw_rect(Rect2(-34, -62, 68, 66), Color("#ffd94d"), false, 2.0)
	if is_boss and phase > 1:
		draw_rect(Rect2(-34, -62, 68, 66), Color("#ff4d6d"), false, 2.0)
	if state == State.CASTING:
		draw_rect(Rect2(-35, -63, 70, 68), Color(1, 0.85, 0.2, 0.9), false, 2.0)
	_draw_bars(-70, -78)

func _draw_bars(bar_y: float, name_y: float) -> void:
	var fraction: float = clampf(hp / stats.max_hp, 0.0, 1.0)
	draw_rect(Rect2(-14, bar_y, 28, 4), Color(0.1, 0.1, 0.1))
	draw_rect(Rect2(-14, bar_y, 28.0 * fraction, 4), Color("#58d658"))
	var name_w: float = ThemeDB.fallback_font.get_string_size(display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	draw_string(ThemeDB.fallback_font, Vector2(-name_w / 2.0, name_y), display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1, 1, 1, 0.85))
	for i in mini(_statuses.size(), 4):
		draw_rect(Rect2(-8 + i * 6.0, bar_y - 8, 4, 4), Color("#b45cff"))