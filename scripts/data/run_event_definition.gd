class_name RunEventDefinition
extends Resource

## Data for one map event. options is an Array of Dictionaries:
## {label, gold, heal_pct, xp, result}. heal_pct restores that fraction
## of missing... no: of max HP to every living hero. xp is split evenly.

@export var id: String = ""
@export var title: String = ""
@export var text: String = ""
@export var options: Array = []
