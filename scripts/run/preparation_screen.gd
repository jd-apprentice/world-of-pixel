class_name PreparationScreen
extends Control

## Placeholder for party, formation, shop preview and start button.
## Real roster and equipment UI arrives in M2/M5.

func _ready() -> void:
	_build()

func _build() -> void:
	var label := Label.new()
	label.text = "PREPARATION (placeholder)\nParty: knight, archer, priest, brawler\nNo gameplay systems yet."
	label.add_theme_font_size_override("font_size", 16)
	label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	label.offset_top = 48.0
	add_child(label)

	var start := Button.new()
	start.text = "Start Battle (stub)"
	start.set_anchors_preset(Control.PRESET_CENTER)
	start.custom_minimum_size = Vector2(220, 40)
	start.pressed.connect(_on_start_pressed)
	add_child(start)

	var inv := Button.new()
	inv.text = "Open Inventory"
	inv.set_anchors_preset(Control.PRESET_CENTER)
	inv.position += Vector2(-260, 0)
	inv.custom_minimum_size = Vector2(220, 40)
	inv.pressed.connect(func() -> void: RunManager.show_screen(RunManager.SCREEN_INVENTORY))
	add_child(inv)

	var shop := Button.new()
	shop.text = "Open Shop"
	shop.set_anchors_preset(Control.PRESET_CENTER)
	shop.position += Vector2(260, 0)
	shop.custom_minimum_size = Vector2(220, 40)
	shop.pressed.connect(func() -> void: RunManager.show_screen(RunManager.SCREEN_SHOP))
	add_child(shop)

	var roster := Button.new()
	roster.text = "Open Roster"
	roster.set_anchors_preset(Control.PRESET_CENTER)
	roster.position += Vector2(0, 60)
	roster.custom_minimum_size = Vector2(220, 40)
	roster.pressed.connect(func() -> void: RunManager.show_screen(RunManager.SCREEN_ROSTER))
	add_child(roster)

func _on_start_pressed() -> void:
	EventBus.preparation_done.emit()
	RunManager.request_battle("zone1_node1")
