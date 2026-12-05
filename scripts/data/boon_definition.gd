class_name BoonDefinition
extends Resource

## Data for one post-battle boon choice. heal_pct restores that fraction
## of max HP, xp is split evenly, gold_flat is added to the reward gold.

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var heal_pct: float = 0.0
@export var xp: int = 0
@export var gold_flat: int = 0
