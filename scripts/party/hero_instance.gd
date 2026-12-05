class_name HeroInstance
extends Resource

## Runtime hero: level, xp and carried-over HP fraction.
## Stats stay in HeroDefinition. Battle numbers come from Party.

@export var hero_id: String = ""
@export var level: int = 1
@export var xp: int = 0
@export var hp_pct: float = 1.0
@export var equipment: Dictionary = {}

static func xp_for_next(current_level: int) -> int:
	return 100 * current_level

## Adds xp, returns levels gained.
func gain_xp(amount: int) -> int:
	xp += amount
	var gained := 0
	while xp >= xp_for_next(level):
		xp -= xp_for_next(level)
		level += 1
		gained += 1
	return gained

func load_definition() -> HeroDefinition:
	var path := "res://data/heroes/%s.tres" % hero_id
	if not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path) as HeroDefinition
