class_name ItemDefinition
extends Resource

## Data for weapons, armor, consumables and relics.
## effect_type uses the same closed set as AbilityDefinition.

@export var id: String = ""
@export var display_name: String = ""
@export var slot: String = "weapon"
@export var rarity: String = "common"
@export var price: int = 10
@export var stackable: bool = false
@export var icon: Texture2D
@export var stat_flat: Dictionary = {}
@export var stat_pct: Dictionary = {}
@export var effect_type: String = ""
@export var effect_value: float = 0.0
