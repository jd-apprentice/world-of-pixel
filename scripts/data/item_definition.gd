class_name ItemDefinition
extends Resource

## Data for weapons, armor, accessories, consumables, materials and relics.
## effect_type uses the same closed set as AbilityDefinition (heal, xp).
## Slots: weapon, armor, accessory, consumable, material, relic.
## Relics with party_wide apply their stat_pct to the whole party while owned.

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var slot: String = "weapon"
@export var rarity: String = "common"
@export var price: int = 10
@export var stackable: bool = false
@export var icon: Texture2D
@export var stat_flat: Dictionary = {}
@export var stat_pct: Dictionary = {}
@export var effect_type: String = ""
@export var effect_value: float = 0.0
@export var party_wide: bool = false
