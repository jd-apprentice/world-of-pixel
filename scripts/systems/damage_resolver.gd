class_name DamageResolver
extends RefCounted

## Pure damage math. Operates on numbers only, never on nodes.
## Units call compute() then apply the result with take_damage().

static func compute(attack: float, defense: float, crit_chance: float, crit_mult: float) -> Dictionary:
	var amount: float = maxf(1.0, attack - defense)
	var is_crit: bool = randf() < crit_chance
	if is_crit:
		amount *= crit_mult
	return {"amount": amount, "is_crit": is_crit}

## Applies a damage type resistance fraction (0.25 means 25 percent less).
## Unknown types or missing entries leave the amount unchanged.
static func apply_resistance(amount: float, damage_type: String, resistances: Dictionary) -> float:
	if resistances.has(damage_type):
		return amount * (1.0 - clampf(float(resistances[damage_type]), 0.0, 0.9))
	return amount
