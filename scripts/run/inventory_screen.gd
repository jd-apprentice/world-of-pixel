class_name InventoryScreen
extends Control

## Placeholder roster and equipment. Real inventory arrives in M5.

func _ready() -> void:
	var label := Label.new()
	label.text = "INVENTORY / CHARACTER (placeholder)\nSlots and tooltips arrive in M5."
	label.add_theme_font_size_override("font_size", 16)
	label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	label.offset_top = 48.0
	add_child(label)

	var back := Button.new()
	back.text = "Back to Preparation"
	back.custom_minimum_size = Vector2(220, 40)
	back.position = Vector2(210, 180)
	back.pressed.connect(func() -> void: RunManager.show_screen(RunManager.SCREEN_PREPARATION))
	add_child(back)
