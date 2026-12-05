class_name RewardCard
extends PanelContainer

## One reward option. Select button carries the boon id.

signal chosen(boon_id: String)

var _boon_id: String = ""

func _ready() -> void:
	custom_minimum_size = Vector2(280, 64)
	add_theme_stylebox_override("panel", UiStyle.panel(UiStyle.GOLD))

func setup(gold: int, boon: BoonDefinition) -> RewardCard:
	_boon_id = boon.id
	var box := VBoxContainer.new()
	add_child(box)
	var gold_label := Label.new()
	gold_label.text = "+%d gold" % gold
	gold_label.add_theme_font_size_override("font_size", UiStyle.FONT_M)
	gold_label.add_theme_color_override("font_color", UiStyle.GOLD)
	box.add_child(gold_label)
	var boon_label := Label.new()
	boon_label.text = boon.display_name
	boon_label.add_theme_font_size_override("font_size", UiStyle.FONT_S)
	boon_label.add_theme_color_override("font_color", UiStyle.TEXT)
	box.add_child(boon_label)
	var pick := Button.new()
	pick.text = "Take: %s" % boon.display_name
	UiStyle.apply_button(pick, UiStyle.GOLD)
	pick.tooltip_text = boon.description
	pick.pressed.connect(func() -> void: chosen.emit(_boon_id))
	box.add_child(pick)
	return self
