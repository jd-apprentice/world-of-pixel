class_name RestScreen
extends Control

## Camp rest. Heal half HP or drill for xp, then continue the run.

var _result: Label
var _buttons: VBoxContainer
var _picked: bool = false

func _ready() -> void:
	var title := Label.new()
	title.text = "REST: Cold Camp"
	title.add_theme_font_size_override("font_size", 16)
	title.position = Vector2(8, 44)
	add_child(title)
	_buttons = VBoxContainer.new()
	_buttons.position = Vector2(8, 100)
	add_child(_buttons)
	_result = Label.new()
	_result.add_theme_font_size_override("font_size", 13)
	_result.position = Vector2(8, 300)
	add_child(_result)
	visibility_changed.connect(_on_visibility)

func _on_visibility() -> void:
	if visible:
		_picked = false
		_result.text = ""
		for child in _buttons.get_children():
			child.queue_free()
		_add_option("Sleep by the fire (heal 50%)", 0)
		_add_option("Cold drills (+100 xp)", 1)

func _add_option(text: String, index: int) -> void:
	var button := Button.new()
	button.text = text
	button.pressed.connect(_on_pick.bind(index))
	_buttons.add_child(button)

func _on_pick(index: int) -> void:
	if _picked:
		return
	_picked = true
	var result: Dictionary = RunManager.apply_rest(index)
	_result.text = str(result.get("result", ""))
	for child in _buttons.get_children():
		child.queue_free()
	var go := Button.new()
	go.text = "Continue"
	go.pressed.connect(func() -> void: RunManager.finish_rest())
	_buttons.add_child(go)
