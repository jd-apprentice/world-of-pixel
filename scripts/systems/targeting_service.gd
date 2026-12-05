class_name TargetingService
extends RefCounted

## Pure target selection. No node ownership, no state.
## Units never pick targets themselves. The controller calls this.

static func acquire(seeker: BattleUnit, units: Array[BattleUnit]) -> BattleUnit:
	var taunter := _nearest_taunter(seeker, units)
	if taunter != null:
		return taunter
	var best: BattleUnit = null
	var best_distance: float = INF
	for candidate in units:
		if candidate == seeker:
			continue
		if not is_instance_valid(candidate):
			continue
		if not candidate.is_alive_unit():
			continue
		if candidate.team == seeker.team:
			continue
		var distance: float = seeker.global_position.distance_to(candidate.global_position)
		if distance < best_distance:
			best_distance = distance
			best = candidate
	return best

## Tanks pull aggro: a live taunting enemy within radius wins over nearest.
static func _nearest_taunter(seeker: BattleUnit, units: Array[BattleUnit]) -> BattleUnit:
	var best: BattleUnit = null
	var best_distance: float = 160.0
	for candidate in units:
		if candidate == seeker:
			continue
		if not is_instance_valid(candidate):
			continue
		if not candidate.is_alive_unit():
			continue
		if candidate.team == seeker.team:
			continue
		if not candidate.taunting:
			continue
		var distance: float = seeker.global_position.distance_to(candidate.global_position)
		if distance < best_distance:
			best_distance = distance
			best = candidate
	return best

static func count_alive(units: Array[BattleUnit], team: String) -> int:
	var total := 0
	for candidate in units:
		if is_instance_valid(candidate) and candidate.is_alive_unit() and candidate.team == team:
			total += 1
	return total
