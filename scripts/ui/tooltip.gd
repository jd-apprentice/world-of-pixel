class_name Tooltip
extends PanelContainer

## Floating info box. Popup near the mouse, hides on mouse exit or timer.

var _title: Label
var _body: Label
var _timer: float = 0.0

func _ready() -> void:
	custom_minimum_size = Vector2(200, 40)
	add_theme_stylebox_override("panel", UiStyle.panel(UiStyle.GOLD))
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", UiStyle.FONT_M)
	_title.add_theme_color_override("font_color", UiStyle.GOLD)
	_body = Label.new()
	_body.add_theme_font_size_override("font_size", UiStyle.FONT_S)
	_body.add_theme_color_override("font_color", UiStyle.TEXT)
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var box := VBoxContainer.new()
	box.add_child(_title)
	box.add_child(_body)
	add_child(box)
	visible = false

func popup(title: String, body: String, duration: float = 4.0) -> void:
	_title.text = title
	_body.text = body
	if is_inside_tree() and get_viewport() != null:
		position = get_global_mouse_position() + Vector2(12, 12)
	_timer = duration
	visible = true

func hide_tip() -> void:
	visible = false
	_timer = 0.0

func _process(delta: float) -> void:
	if _timer > 0.0:
		_timer -= delta
		if _timer <= 0.0:
			visible = false
