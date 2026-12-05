class_name RunRoot
extends Control

## Run host for Milestone 0. Navigation shell only, no gameplay.
## Embeds the five placeholder screens and switches on screen_requested.
## Reuses template MainMenu and Settings. RunRoot is started from the menu.

const SCREENS := {
	"preparation": "res://scenes/run/preparation_screen.tscn",
	"roster": "res://scenes/run/roster_screen.tscn",
	"battle": "res://scenes/run/battle_screen.tscn",
	"reward": "res://scenes/run/reward_screen.tscn",
	"event": "res://scenes/run/event_screen.tscn",
	"rest": "res://scenes/run/rest_screen.tscn",
	"shop": "res://scenes/run/shop_screen.tscn",
	"inventory": "res://scenes/run/inventory_screen.tscn",
	"summary": "res://scenes/run/summary_screen.tscn",
}

var _instances: Dictionary = {}
var _content: Control

func _ready() -> void:
	_build_nav()
	_build_content()
	EventBus.screen_requested.connect(_show)
	_show(RunManager.current_screen)

func _build_nav() -> void:
	var bar := HBoxContainer.new()
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_bottom = 40.0
	add_child(bar)
	for id in SCREENS.keys():
		var b := Button.new()
		b.text = str(id).capitalize()
		b.pressed.connect(func() -> void: RunManager.show_screen(str(id)))
		bar.add_child(b)

func _build_content() -> void:
	_content = Control.new()
	_content.set_anchors_preset(Control.PRESET_FULL_RECT)
	_content.offset_top = 44.0
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_content)
	for id in SCREENS.keys():
		var packed: PackedScene = load(SCREENS[id])
		var inst: Control = packed.instantiate()
		inst.set_anchors_preset(Control.PRESET_FULL_RECT)
		inst.visible = false
		_content.add_child(inst)
		_instances[id] = inst

func _show(screen_id: String) -> void:
	if not _instances.has(screen_id):
		return
	for key in _instances.keys():
		_instances[key].visible = (key == screen_id)
