class_name ZoneDefinition
extends Resource

## Data for one zone. nodes is the fixed path for the slice, an Array of
## Dictionaries: {kind: fight|elite|event|shop|rest|boss, ref: encounter,
## event or shop id}. Procedural generation builds the same shape later.

@export var id: String = ""
@export var display_name: String = ""
@export var background: String = ""
@export var encounter_ids: Array[String] = []
@export var boss_encounter_id: String = ""
@export var music_track: String = ""
@export var nodes: Array = []
