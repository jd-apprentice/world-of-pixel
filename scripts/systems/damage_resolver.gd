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
