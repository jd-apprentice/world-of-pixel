class_name RewardScreen
extends Control

## Claims the pending reward exactly once, then continues the run.
## Claim buttons rebuild on every entry from the pending reward.

var _info: Label
var _buttons: VBoxContainer

func _ready() -> void:
	var title := Label.new()
	title.text = "REWARD"
	title.add_theme_font_size_override("font_size", 16)
	title.position = Vector2(8, 44)
	add_child(title)
	_info = Label.new()
	_info.add_theme_font_size_override("font_size", 14)
	_info.position = Vector2(8, 80)
	add_child(_info)
	_buttons = VBoxContainer.new()
	_buttons.position = Vector2(8, 140)
	add_child(_buttons)
	visibility_changed.connect(_on_visibility)

func _on_visibility() -> void:
	if visible:
		_build()

func _build() -> void:
	for child in _buttons.get_children():
		child.queue_free()
	var pending: Dictionary = RunManager.flow.pending
	if pending.is_empty():
		_info.text = "No reward pending."
		return
	_info.text = "Spoils: %d gold. Pick one boon." % int(pending["gold"])
	for boon_id in pending.get("boons", []):
		var boon := _load_boon(str(boon_id))
		if boon == null:
			continue
		var button := Button.new()
		button.text = "%s: %s" % [boon.display_name, boon.description]
		button.pressed.connect(_on_claim.bind(str(boon_id)))
		_buttons.add_child(button)

func _on_claim(boon_id: String) -> void:
	var result: Dictionary = RunManager.claim_reward(boon_id)
	if bool(result.get("ok", false)):
		_info.text = "Claimed %d gold with %s." % [int(result["gold"]), boon_id]
	else:
		_info.text = "Already claimed."

func _load_boon(boon_id: String) -> BoonDefinition:
	var path := "res://data/boons/%s.tres" % boon_id
	if not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path) as BoonDefinition
