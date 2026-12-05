class_name StatusDefinition
extends Resource

## Data for one buff or debuff. Ticking logic arrives with StatusSystem (M1).

@export var id: String = ""
@export var display_name: String = ""
@export var is_debuff: bool = true
@export var duration: float = 3.0
@export var tick_interval: float = 1.0
@export var effect_type: String = "damage"
@export var effect_value: float = 2.0
@export var icon: Texture2D
