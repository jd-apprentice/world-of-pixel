class_name EnemyDefinition
extends Resource

## Data for one enemy, elite or boss. Bosses use phases, elites use
## elite_mods, summoners use summon_id. All numbers live here.

@export var id: String = ""
@export var display_name: String = ""
@export var role: String = "melee"
@export var is_elite: bool = false
@export var is_boss: bool = false
@export var sprite_frames: SpriteFrames
@export var sprite_sheet: Texture2D
@export var base_stats: UnitStats
@export var damage_type: String = "physical"
@export var resistances: Dictionary = {}
@export var ai_profile: String = "chase_nearest"
@export var ability_ids: Array[String] = []
@export var loot_table_id: String = ""
@export var elite_mods: Dictionary = {}
@export var phases: Array = []
@export var splash_radius: float = 0.0
@export var summon_id: String = ""
@export var summon_cooldown: float = 8.0
@export var summon_cap: int = 2
