class_name RunState
extends Resource

## Serializable expedition snapshot. Plain data only, no node refs.
## Party members travel as plain Dictionaries, synced with Party.

@export var seed_value: int = 0
@export var zone_id: String = ""
@export var nodes: Array = []
@export var node_index: int = 0
@export var gold: int = 0
@export var gold_earned: int = 0
@export var fights_won: int = 0
@export var claimed: Array[String] = []
@export var status: String = "ongoing"
@export var party_snapshot: Array = []

func is_ongoing() -> bool:
	return status == "ongoing"
