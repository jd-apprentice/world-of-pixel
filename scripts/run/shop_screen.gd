class_name ShopScreen
extends Control

## Placeholder shop. Real offers and reroll arrive in M6.
## Continue leaves the node so the run flow never stalls here.

func _ready() -> void:
	var label := Label.new()
	label.text = "SHOP (placeholder)\nOffers and reroll arrive in M6."
	label.add_theme_font_size_override("font_size", 16)
	label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	label.offset_top = 48.0
	add_child(label)

	var go := Button.new()
	go.text = "Continue Expedition"
	go.custom_minimum_size = Vector2(240, 40)
	go.position = Vector2(210, 180)
	go.pressed.connect(func() -> void: RunManager.leave_shop())
	add_child(go)
