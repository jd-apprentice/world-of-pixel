class_name EncounterDefinition
extends Resource

## Data for one fight. composition maps enemy ids to counts.
## Spawning logic arrives with EncounterSpawner (M3).

@export var id: String = ""
@export var display_name: String = ""
@export var zone_id: String = ""
@export var composition: Dictionary = {}
@export var waves: int = 1
@export var difficulty_scalar: float = 1.0
@export var reward_table_id: String = ""
@export var arena_background: String = ""
