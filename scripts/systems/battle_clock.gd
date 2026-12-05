class_name BattleClock
extends RefCounted

## Single sim clock for a battle. Every timer, cooldown, projectile and
## status must advance with scale(), never with raw delta.
## Pause freezes the sim. Speed scales sim time, not animation players.

var time_scale: float = 1.0
var paused: bool = false

func scale(delta: float) -> float:
	if paused:
		return 0.0
	return delta * time_scale

func set_speed(value: float) -> void:
	time_scale = clampf(value, 1.0, 3.0)

func set_paused(value: bool) -> void:
	paused = value
