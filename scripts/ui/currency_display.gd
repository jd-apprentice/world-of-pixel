class_name CurrencyDisplay
extends HBoxContainer

## Gold readout. Refresh from the run state, never cached.

var _label: Label

func _ready() -> void:
	add_theme_constant_override("separation", 4)
	var coin := Label.new()
	coin.text = "G"
	coin.add_theme_font_size_override("font_size", UiStyle.FONT_M)
	coin.add_theme_color_override("font_color", UiStyle.GOLD)
	add_child(coin)
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", UiStyle.FONT_M)
	_label.add_theme_color_override("font_color", UiStyle.TEXT)
	add_child(_label)
	refresh(0)

func refresh(gold: int) -> void:
	if is_instance_valid(_label):
		_label.text = str(gold)
