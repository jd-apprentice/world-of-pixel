class_name AbilityDefinition
extends Resource

## Data for one ability. effect_type is a closed set, never a script string.
## Allowed values: damage, heal, shield, apply_status, summon, modify_stat.

@export var id: String = ""
@export var display_name: String = ""
@export var target_kind: String = "enemy"
@export var attack_range: float = 64.0
@export var cooldown: float = 3.0
@export var cost: float = 0.0
@export var effect_type: String = "damage"
@export var effect_value: float = 10.0
@export var duration: float = 0.0
@export var telegraph_time: float = 0.0
