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
var stats: UnitStats
var is_heavy: bool = false
var telegraph_time: float = 0.0
var hero_ref: HeroInstance = null

var hp: float = 1.0
var state: int = State.IDLE
var target: BattleUnit = null
var controller: Node = null

var _cooldown: float = 0.0
var _telegraph_left: float = 0.0
var _hit_flash: float = 0.0
var _stun_left: float = 0.0
var _statuses: Array[StatusEffect] = []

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

func is_alive_unit() -> bool:
	return state != State.DEAD

func _physics_process(delta: float) -> void:
	if state == State.DEAD or controller == null:
		return
	var step: float = controller.clock_scale(delta)
	if step <= 0.0:
		return
	_tick_statuses(step)
	if state == State.DEAD:
		return
	if _stun_left > 0.0:
		_stun_left -= step
		state = State.STUNNED
		queue_redraw()
		return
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
	if stats.attack_range > MELEE_RANGE:
		controller.spawn_projectile(self, target)
	else:
		var roll: Dictionary = DamageResolver.compute(stats.attack, target.stats.defense, stats.crit_chance, stats.crit_damage)
		var final: float = DamageResolver.apply_resistance(float(roll["amount"]), damage_type, target.resistances)
		target.take_damage(final, bool(roll["is_crit"]), self)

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

func _draw() -> void:
	if state == State.DEAD:
		draw_rect(Rect2(-10, -14, 20, 28), Color(0.25, 0.25, 0.25, 0.8))
		draw_line(Vector2(-8, -12), Vector2(8, 12), Color.WHITE, 2.0)
		draw_line(Vector2(-8, 12), Vector2(8, -12), Color.WHITE, 2.0)
		return
	var body := Color("#3b6fe0") if team == "heroes" else Color("#d64545")
	if role == "healer":
		body = Color("#3fd08c") if team == "heroes" else Color("#c05ad0")
	if _hit_flash > 0.0:
		body = Color.WHITE
	draw_rect(Rect2(-10, -14, 20, 28), body)
	draw_rect(Rect2(-10, -14, 20, 28), Color.BLACK, false, 1.0)
	if state == State.CASTING:
		var pulse: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() / 80.0)
		draw_rect(Rect2(-13, -17, 26, 34), Color(1, 0.85, 0.2, 0.4 + 0.5 * pulse), false, 2.0)
	var facing: float = 10.0 if team == "heroes" else -10.0
	draw_line(Vector2.ZERO, Vector2(facing, 0), Color.WHITE, 2.0)
	var fraction: float = clampf(hp / stats.max_hp, 0.0, 1.0)
	draw_rect(Rect2(-12, -22, 24, 4), Color(0.1, 0.1, 0.1))
	draw_rect(Rect2(-12, -22, 24.0 * fraction, 4), Color("#58d658"))
	draw_string(ThemeDB.fallback_font, Vector2(-4, -26), _state_letter(), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
