class_name TraitDefinition
extends Resource

## Data for one synergy trait. thresholds maps holder count to mod dicts.
## Example: {2: {"attack_pct": 0.05}, 4: {"attack_pct": 0.12}}.
## Supported mod keys: max_hp_pct, attack_pct, attack_speed_pct, defense_flat.

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var thresholds: Dictionary = {}
