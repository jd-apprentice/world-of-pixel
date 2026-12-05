class_name EventScreen
extends Control

## Shows the current event with its options. One choice advances the run.

var _title: Label
var _text: Label
var _result: Label
var _buttons: VBoxContainer

func _ready() -> void:
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 16)
	_title.position = Vector2(8, 44)
	add_child(_title)
	_text = Label.new()
	_text.add_theme_font_size_override("font_size", 13)
	_text.position = Vector2(8, 72)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(600, 60)
	add_child(_text)
	_buttons = VBoxContainer.new()
	_buttons.position = Vector2(8, 150)
	add_child(_buttons)
	_result = Label.new()
	_result.add_theme_font_size_override("font_size", 13)
	_result.position = Vector2(8, 300)
	add_child(_result)
	visibility_changed.connect(_on_visibility)

func _on_visibility() -> void:
	if visible:
		_build()

func _build() -> void:
	for child in _buttons.get_children():
		child.queue_free()
	_result.text = ""
	var options: Array = RunManager.flow.event_options()
	if options.is_empty():
		_title.text = "EVENT"
		_text.text = "The trail is quiet."
		return
	_title.text = "EVENT: %s" % RunManager.flow.current_ref()
	_text.text = "Choose."
	for index in options.size():
		var option: Dictionary = options[index]
		var button := Button.new()
		button.text = str(option.get("label", "Continue"))
		button.pressed.connect(_on_pick.bind(index))
		_buttons.add_child(button)

func _on_pick(index: int) -> void:
	var result: Dictionary = RunManager.choose_event_option(index)
	if not bool(result.get("ok", false)):
		return
	_result.text = str(result.get("result", ""))
	_title.text = "EVENT RESOLVED"
	for child in _buttons.get_children():
		child.queue_free()
	var go := Button.new()
	go.text = "Continue"
	go.pressed.connect(_on_continue)
	_buttons.add_child(go)

func _on_continue() -> void:
	RunManager.finish_event()
