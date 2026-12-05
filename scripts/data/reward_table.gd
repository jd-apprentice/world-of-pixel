class_name RewardTable
extends Resource

## Data for post battle rewards. boon_ids offers one pick from the list.
## Grant logic lives in RunFlow. uid = table_id:node_index, one claim each.

@export var id: String = ""
@export var gold_min: int = 5
@export var gold_max: int = 15
@export var item_ids: Array[String] = []
@export var hero_ids: Array[String] = []
@export var boon_ids: Array[String] = []
