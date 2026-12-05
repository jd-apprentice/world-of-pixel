class_name EnemyDefinition
extends Resource

## Data for one enemy or elite. Bosses reuse this with phases in M3.

@export var id: String = ""
@export var display_name: String = ""
@export var role: String = "melee"
@export var is_elite: bool = false
@export var is_boss: bool = false
@export var sprite_frames: SpriteFrames
@export var base_stats: UnitStats
@export var damage_type: String = "physical"
@export var resistances: Dictionary = {}
@export var ai_profile: String = "chase_nearest"
@export var ability_ids: Array[String] = []
@export var loot_table_id: String = ""
