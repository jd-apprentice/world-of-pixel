class_name Inventory
extends RefCounted

## Run inventory. Equipment pieces are unique instances with uids.
## Stackables aggregate by item id. Locks block sell and discard.

const EQUIP_CAP := 20
const STACK_CAP := 99

var equipment: Array = []
var stacks: Dictionary = {}
var next_uid: int = 1

static func load_definition(item_id: String) -> ItemDefinition:
	var path := "res://data/items/%s.tres" % item_id
	if not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path) as ItemDefinition

func add_item(item_id: String) -> Dictionary:
	var definition := load_definition(item_id)
	if definition == null:
		return {"ok": false, "reason": "unknown item"}
	if definition.stackable:
		var qty: int = int(stacks.get(item_id, 0))
		if qty >= STACK_CAP:
			return {"ok": false, "reason": "stack full"}
		stacks[item_id] = qty + 1
		return {"ok": true, "uid": ""}
	if equipment.size() >= EQUIP_CAP:
		return {"ok": false, "reason": "inventory full"}
	var uid := "item_%d" % next_uid
	next_uid += 1
	equipment.append({"uid": uid, "item_id": item_id, "locked": false})
	return {"ok": true, "uid": uid}

func find(uid: String) -> Dictionary:
	for entry in equipment:
		if str(entry["uid"]) == uid:
			return entry
	return {}

func take(uid: String) -> String:
	for index in equipment.size():
		if str(equipment[index]["uid"]) == uid:
			var item_id := str(equipment[index]["item_id"])
			equipment.remove_at(index)
			return item_id
	return ""

func stack_qty(item_id: String) -> int:
	return int(stacks.get(item_id, 0))

func take_stack(item_id: String, qty: int = 1) -> bool:
	if stack_qty(item_id) < qty:
		return false
	stacks[item_id] = stack_qty(item_id) - qty
	if int(stacks[item_id]) <= 0:
		stacks.erase(item_id)
	return true

func sell_price(item_id: String) -> int:
	var definition := load_definition(item_id)
	if definition == null:
		return 0
	return maxi(1, int(round(definition.price * 0.4)))

func snapshot() -> Dictionary:
	return {"equipment": equipment.duplicate(true), "stacks": stacks.duplicate(), "next_uid": next_uid}

func load_data(data: Dictionary) -> void:
	equipment = (data.get("equipment", []) as Array).duplicate(true)
	stacks = (data.get("stacks", {}) as Dictionary).duplicate()
	next_uid = maxi(1, int(data.get("next_uid", 1)))
