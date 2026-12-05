class_name ItemSlot
extends Button

## Inventory slot with rarity border and tooltip. Emits picked(uid).

signal picked(uid: String)

var uid: String = ""

func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	custom_minimum_size = Vector2(120, 28)
	pressed.connect(func() -> void: picked.emit(uid))

func setup(p_uid: String, definition: ItemDefinition, qty: int = 0, sold: bool = false) -> ItemSlot:
	uid = p_uid
	var label_text := definition.display_name
	if qty > 1:
		label_text += " x%d" % qty
	if sold:
		label_text += " (SOLD)"
	text = label_text
	tooltip_text = definition.description
	modulate = Rarity.color_for(definition.rarity)
	disabled = sold
	add_theme_font_size_override("font_size", UiStyle.FONT_S)
	if definition.icon != null:
		icon = definition.icon
		expand_icon = false
	return self
