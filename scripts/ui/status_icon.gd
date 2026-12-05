class_name StatusIcon
extends PanelContainer

## One status dot with a letter. Tooltip carries the status id.

var _letter: String = "?"
var _label: Label

func _ready() -> void:
	custom_minimum_size = Vector2(14, 14)
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 10)
	_label.add_theme_color_override("font_color", UiStyle.TEXT)
	_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_label)
	add_theme_stylebox_override("panel", UiStyle.panel(Color("#b45cff")))
	refresh()

func setup(letter: String, status_id: String) -> StatusIcon:
	_letter = letter
	tooltip_text = status_id
	return self

func refresh() -> void:
	if is_instance_valid(_label):
		_label.text = _letter
