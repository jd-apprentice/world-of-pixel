class_name EncounterDirector
extends RefCounted

## Turns an EncounterDefinition into spawned waves.
## Owns wave index and difficulty math. Spawning goes through the controller.
## Heroes are placed by the caller. Enemies take the right-side slots.

var definition: EncounterDefinition
var current_wave: int = 0

static func load_definition(encounter_id: String) -> EncounterDefinition:
	var path := "res://data/encounters/%s.tres" % encounter_id
	if not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path) as EncounterDefinition

static func load_enemy(enemy_id: String) -> EnemyDefinition:
	var path := "res://data/enemies/%s.tres" % enemy_id
	if not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path) as EnemyDefinition

func setup(encounter: EncounterDefinition) -> void:
	definition = encounter
	current_wave = 0

func total_waves() -> int:
	return maxi(1, definition.waves)

func has_next() -> bool:
	return current_wave < total_waves()

## Wave stat multiplier. Visible in logs and UI, never hidden.
func wave_mult(wave: int) -> float:
	return definition.difficulty_scalar * (1.0 + 0.15 * float(wave - 1))

func spawn_next(controller: Node) -> int:
	current_wave += 1
	var mult := wave_mult(current_wave)
	var spawned := 0
	var slot := 0
	for enemy_id in definition.composition.keys():
		var definition_enemy: EnemyDefinition = load_enemy(str(enemy_id))
		if definition_enemy == null:
			push_warning("EncounterDirector: missing enemy %s" % enemy_id)
			continue
		for i in int(definition.composition[enemy_id]):
			controller.spawn_enemy(definition_enemy, _slot_position(slot), mult)
			slot += 1
			spawned += 1
	return spawned

func _slot_position(slot: int) -> Vector2:
	return Vector2(500.0 + float(slot / 4.0) * 36.0, 228.0 + float(slot % 4) * 22.0)
