class_name RewardTable
extends Resource

## Data for post battle rewards. Grant logic arrives in M4.
## Every granted reward instance gets a uid to prevent double claims.

@export var id: String = ""
@export var gold_min: int = 5
@export var gold_max: int = 15
@export var item_ids: Array[String] = []
@export var hero_ids: Array[String] = []
