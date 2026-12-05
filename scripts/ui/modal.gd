class_name Modal
extends Control

## Blocking confirm dialog. Dim background, centered panel.

var _callback: Callable
var _cancelled := false

static func ask(parent: Node, title: String, body: String, on_confirm: Callable) -> Modal:
	var modal := Modal.new()
	modal._callback = on_confirm
	parent.add_child(modal)
	modal._build(title, body)
	return modal

func _build(title: String, body: String) -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiStyle.panel())
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(320, 140)
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var title_label := Label.new()
	title_label.text = title
	title_label.add_theme_font_size_override("font_size", UiStyle.FONT_M)
	title_label.add_theme_color_override("font_color", UiStyle.GOLD)
	box.add_child(title_label)
	var body_label := Label.new()
	body_label.text = body
	body_label.add_theme_font_size_override("font_size", UiStyle.FONT_S)
	body_label.add_theme_color_override("font_color", UiStyle.TEXT)
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(body_label)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	box.add_child(row)
	var cancel := Button.new()
	cancel.text = "Cancel"
	UiStyle.apply_button(cancel)
	cancel.pressed.connect(_on_cancel)
	row.add_child(cancel)
	var confirm := Button.new()
	confirm.text = "Confirm"
	UiStyle.apply_button(confirm, UiStyle.GOLD)
	confirm.pressed.connect(_on_confirm)
	row.add_child(confirm)
	if is_inside_tree():
		confirm.grab_focus()

func _on_confirm() -> void:
	_callback.call()
	queue_free()

func _on_cancel() -> void:
	_cancelled = true
	queue_free()

func was_cancelled() -> bool:
	return _cancelled
