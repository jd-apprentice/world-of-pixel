class_name StatusEffect
extends RefCounted

## Runtime status instance. Data definitions arrive with StatusDefinition.
## effect_type is closed: "stun", "damage" (dot), "heal" (hot).

var id: String = ""
var effect_type: String = "damage"
var value: float = 0.0
var duration: float = 0.0
var tick_interval: float = 1.0
var time_left: float = 0.0
var _tick_accum: float = 0.0

static func make(p_id: String, p_type: String, p_value: float, p_duration: float, p_tick: float = 1.0) -> StatusEffect:
	var fx := StatusEffect.new()
	fx.id = p_id
	fx.effect_type = p_type
	fx.value = p_value
	fx.duration = p_duration
	fx.tick_interval = p_tick
	fx.time_left = p_duration
	return fx

## Advance with scaled sim time. Returns event dicts for the owner to apply.
func advance(step: float) -> Array:
	var events: Array = []
	time_left -= step
	if effect_type == "damage" or effect_type == "heal":
		_tick_accum += step
		while _tick_accum >= tick_interval:
			_tick_accum -= tick_interval
			events.append({"type": effect_type, "value": value})
	return events

func is_expired() -> bool:
	return time_left <= 0.0
