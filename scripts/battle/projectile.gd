class_name BattleProjectile
extends Node2D

## Dumb homing shot. Snapshot damage at spawn, revalidates target each tick.
## Target gone or dead before impact means a logged fizzle, never a crash.

var target: BattleUnit = null
var target_pos: Vector2 = Vector2.ZERO
var speed: float = 220.0
var damage: float = 5.0
var damage_type: String = "physical"
var is_crit: bool = false
var source: BattleUnit = null
var controller: Node = null
var life: float = 5.0
var _gone: bool = false

func setup(p_from: Vector2, p_target: BattleUnit, p_speed: float, p_damage: float, p_crit: bool, p_source: BattleUnit, p_controller: Node, p_damage_type: String = "physical") -> void:
	global_position = p_from
	target = p_target
	target_pos = p_target.global_position
	speed = p_speed
	damage = p_damage
	is_crit = p_crit
	source = p_source
	controller = p_controller
	damage_type = p_damage_type

func _physics_process(delta: float) -> void:
	if _gone or controller == null:
		return
	var step: float = controller.clock_scale(delta)
	if step <= 0.0:
		return
	life -= step
	if life <= 0.0:
		_despawn("expired")
		return
	if target == null or not is_instance_valid(target) or not target.is_alive_unit():
		_despawn("target gone")
		return
	target_pos = target.global_position
	var to: Vector2 = target_pos - global_position
	if to.length() <= 8.0:
		var final: float = DamageResolver.apply_resistance(damage, damage_type, target.resistances)
		target.take_damage(final, is_crit, source)
		if controller != null and controller.has_method("spawn_vfx"):
			controller.spawn_vfx("impact", target.global_position + Vector2(0, -20))
		_despawn("hit")
		return
	global_position += to.normalized() * speed * step
	queue_redraw()

func _despawn(reason: String) -> void:
	_gone = true
	if controller != null and controller.has_method("log_debug") and reason != "hit":
		controller.log_debug("projectile fizzle (%s)" % reason)
	queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 4.0, Color("#ffd94d"))
	draw_circle(Vector2.ZERO, 2.0, Color.WHITE)
