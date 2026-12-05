class_name ShopStock
extends RefCounted

## One shop visit. Offers are generated once, rerolls replace unsold
## offers at a rising cost. Sold offers stay marked, never resold.

var offers: Array = []
var rerolls: int = 0
var _next_offer: int = 1

func generate(pool: Array, count: int, rng: RandomNumberGenerator) -> void:
	offers.clear()
	rerolls = 0
	var available := pool.duplicate()
	for i in range(available.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Variant = available[i]
		available[i] = available[j]
		available[j] = tmp
	for item_id in available.slice(0, count):
		_add_offer(str(item_id))

func reroll(pool: Array, rng: RandomNumberGenerator) -> void:
	for offer in offers:
		if not bool(offer.get("sold", false)):
			var pick := str(pool[rng.randi_range(0, pool.size() - 1)])
			offer["item_id"] = pick
			offer["uid"] = _new_uid()
	rerolls += 1

func reroll_cost() -> int:
	return 5 * (rerolls + 1)

func find(uid: String) -> Dictionary:
	for offer in offers:
		if str(offer.get("uid", "")) == uid:
			return offer
	return {}

func mark_sold(uid: String) -> void:
	var offer := find(uid)
	if not offer.is_empty():
		offer["sold"] = true

func _add_offer(item_id: String) -> void:
	offers.append({"uid": _new_uid(), "item_id": item_id, "sold": false})

func _new_uid() -> String:
	_next_offer += 1
	return "offer_%d" % _next_offer
