class_name InventoryScreen
extends Control

## Click-driven inventory. Select a hero and a slot, pick an item to
## equip, or pick a stack to use or sell. Detail panel is the tooltip.

var _hero_index: int = 0
var _selected_uid: String = ""
var _selected_stack: String = ""
var _heroes_row: HBoxContainer
var _slots_row: HBoxContainer
var _items: VBoxContainer
var _detail: Label
var _status: Label

func _ready() -> void:
	var title := Label.new()
	title.text = "INVENTORY"
	title.add_theme_font_size_override("font_size", 16)
	title.position = Vector2(8, 44)
	add_child(title)
	_heroes_row = HBoxContainer.new()
	_heroes_row.position = Vector2(8, 72)
	add_child(_heroes_row)
	_slots_row = HBoxContainer.new()
	_slots_row.position = Vector2(8, 104)
	add_child(_slots_row)
	_items = VBoxContainer.new()
	_items.position = Vector2(8, 136)
	add_child(_items)
	_detail = Label.new()
	_detail.add_theme_font_size_override("font_size", 12)
	_detail.position = Vector2(330, 72)
	_detail.custom_minimum_size = Vector2(290, 180)
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_detail)
	_status = Label.new()
	_status.add_theme_font_size_override("font_size", 12)
	_status.position = Vector2(330, 260)
	add_child(_status)
	_action_button("Equip / Use", Vector2(330, 290), _on_primary)
	_action_button("Sell", Vector2(440, 290), _on_sell)
	_action_button("Discard", Vector2(330, 324), _on_discard)
	_action_button("Lock", Vector2(440, 324), _on_lock)
	var back := Button.new()
	back.text = "Back"
	back.custom_minimum_size = Vector2(100, 32)
	back.position = Vector2(532, 324)
	back.pressed.connect(func() -> void: RunManager.show_screen(RunManager.SCREEN_PREPARATION))
	add_child(back)
	visibility_changed.connect(_on_visibility)

func _action_button(text: String, pos: Vector2, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(100, 32)
	button.position = pos
	button.pressed.connect(action)
	add_child(button)

func _on_visibility() -> void:
	if visible:
		_rebuild()

func _party() -> Party:
	return RunManager.party

func _inventory() -> Inventory:
	return RunManager.flow.inventory

func _rebuild() -> void:
	for row in [_heroes_row, _slots_row, _items]:
		for child in row.get_children():
			child.queue_free()
	_status.text = "Gold %d | equip %d/%d" % [RunManager.flow.state.gold, _inventory().equipment.size(), Inventory.EQUIP_CAP]
	for index in _party().members.size():
		var hero := _party().members[index]
		var definition := hero.load_definition()
		var button := Button.new()
		button.text = "%s%s" % [definition.display_name if definition != null else hero.hero_id, " *" if index == _hero_index else ""]
		button.pressed.connect(_on_hero.bind(index))
		_heroes_row.add_child(button)
	var hero := _party().members[_hero_index]
	for slot in ["weapon", "armor", "accessory"]:
		_slots_row.add_child(_slot_button(hero, slot))
	_show_equipment(hero)
	_show_stacks()
	_show_detail()

func _slot_button(hero: HeroInstance, slot: String) -> Button:
	var button := Button.new()
	if hero.equipment.has(slot):
		var entry := _inventory().find(str(hero.equipment[slot]))
		var definition := Inventory.load_definition(str(entry.get("item_id", ""))) if not entry.is_empty() else null
		button.text = "%s: %s" % [slot, definition.display_name if definition != null else "?"]
	else:
		button.text = "%s: [empty]" % slot
	button.pressed.connect(_on_unequip.bind(slot))
	return button

func _show_equipment(hero: HeroInstance) -> void:
	var equipped := _party().equipped_uids()
	for entry in _inventory().equipment:
		var uid := str(entry["uid"])
		if uid in equipped:
			continue
		var definition := Inventory.load_definition(str(entry["item_id"]))
		if definition == null:
			continue
		var button := Button.new()
		button.text = "%s%s [%s]%s" % [definition.display_name, " [L]" if bool(entry.get("locked", false)) else "", definition.slot, " *" if uid == _selected_uid else ""]
		button.modulate = Rarity.color_for(definition.rarity)
		button.tooltip_text = definition.description
		button.pressed.connect(_on_select_item.bind(uid, ""))
		_items.add_child(button)

func _show_stacks() -> void:
	for item_id in _inventory().stacks.keys():
		var definition := Inventory.load_definition(str(item_id))
		if definition == null:
			continue
		var button := Button.new()
		button.text = "%s x%d%s" % [definition.display_name, _inventory().stack_qty(str(item_id)), " *" if str(item_id) == _selected_stack else ""]
		button.modulate = Rarity.color_for(definition.rarity)
		button.tooltip_text = definition.description
		button.pressed.connect(_on_select_item.bind("", str(item_id)))
		_items.add_child(button)

func _show_detail() -> void:
	if not _selected_uid.is_empty():
		_detail.text = _item_text(_selected_uid)
	elif not _selected_stack.is_empty():
		var definition := Inventory.load_definition(_selected_stack)
		_detail.text = "%s\n%s\nStack x%d\n%s" % [definition.display_name, definition.description, _inventory().stack_qty(_selected_stack), _effect_text(definition)] if definition != null else ""
	else:
		_detail.text = "Pick an item."

func _item_text(uid: String) -> String:
	var entry := _inventory().find(uid)
	var definition := Inventory.load_definition(str(entry.get("item_id", "")))
	if definition == null:
		return "?"
	var lines := ["%s [%s]" % [definition.display_name, definition.rarity], definition.description]
	lines.append("Slot %s, price %d%s" % [definition.slot, definition.price, ", LOCKED" if bool(entry.get("locked", false)) else ""])
	for key in definition.stat_flat.keys():
		lines.append("%s +%s flat" % [key, str(definition.stat_flat[key])])
	for key in definition.stat_pct.keys():
		lines.append("%s +%d%%" % [key, int(float(definition.stat_pct[key]) * 100.0)])
	var hero := _party().members[_hero_index]
	if hero.equipment.has(definition.slot):
		var equipped := _inventory().find(str(hero.equipment[definition.slot]))
		var equipped_def := Inventory.load_definition(str(equipped.get("item_id", ""))) if not equipped.is_empty() else null
		if equipped_def != null:
			lines.append("Equipped: %s" % equipped_def.display_name)
	return "\n".join(lines)

func _effect_text(definition: ItemDefinition) -> String:
	if definition.effect_type == "heal":
		return "Heals party %d%%." % int(float(definition.effect_value) * 100.0)
	if definition.effect_type == "xp":
		return "Grants %d xp." % int(definition.effect_value)
	return "No direct use."

func _on_hero(index: int) -> void:
	_hero_index = index
	_selected_uid = ""
	_selected_stack = ""
	_rebuild()

func _on_select_item(uid: String, stack_id: String) -> void:
	_selected_uid = uid
	_selected_stack = stack_id
	_rebuild()

func _on_unequip(slot: String) -> void:
	var result: Dictionary = RunManager.inv_unequip(_hero_index, slot)
	_status.text = "Unequipped." if bool(result.get("ok", false)) else "Empty."
	_rebuild()

func _on_primary() -> void:
	if not _selected_stack.is_empty():
		var used: Dictionary = RunManager.inv_use(_selected_stack)
		_status.text = "Used." if bool(used.get("ok", false)) else "Cannot use: %s." % str(used.get("reason", "?"))
		_rebuild()
		return
	if _selected_uid.is_empty():
		return
	var entry := _inventory().find(_selected_uid)
	var definition := Inventory.load_definition(str(entry.get("item_id", "")))
	if definition == null:
		return
	var result: Dictionary = RunManager.inv_equip(_hero_index, definition.slot, _selected_uid)
	_status.text = "Equipped." if bool(result.get("ok", false)) else "Cannot equip: %s." % str(result.get("reason", "?"))
	_selected_uid = ""
	_rebuild()

func _on_sell() -> void:
	if not _selected_stack.is_empty():
		var sold: Dictionary = RunManager.inv_sell_stack(_selected_stack)
		_status.text = "+%d gold." % int(sold.get("gold", 0)) if bool(sold.get("ok", false)) else "Cannot sell."
		_rebuild()
		return
	if _selected_uid.is_empty():
		return
	var result: Dictionary = RunManager.inv_sell(_selected_uid)
	if bool(result.get("ok", false)):
		_status.text = "+%d gold." % int(result.get("gold", 0))
		_selected_uid = ""
	else:
		_status.text = "Cannot sell: %s." % str(result.get("reason", "?"))
	_rebuild()

func _on_discard() -> void:
	if _selected_uid.is_empty() or not _selected_stack.is_empty():
		return
	var result: Dictionary = RunManager.inv_discard(_selected_uid)
	_status.text = "Discarded." if bool(result.get("ok", false)) else "Cannot discard: %s." % str(result.get("reason", "?"))
	_selected_uid = ""
	_rebuild()

func _on_lock() -> void:
	if _selected_uid.is_empty():
		return
	RunManager.inv_lock(_selected_uid)
	_rebuild()
