class_name PreparationScreen
extends Control

## Run hub. Shows seed, node, gold and party health. New Run or Continue.

var _info: Label

func _ready() -> void:
	_build()
	visibility_changed.connect(_on_visibility)

func _on_visibility() -> void:
	if visible:
		_refresh()

func _build() -> void:
	var title := Label.new()
	title.text = "EXPEDITION (run hub)"
	title.add_theme_font_size_override("font_size", 16)
	title.set_anchors_preset(Control.PRESET_TOP_WIDE)
	title.offset_top = 48.0
	add_child(title)
	_info = Label.new()
	_info.add_theme_font_size_override("font_size", 14)
	_info.position = Vector2(8, 90)
	add_child(_info)
	_add_button("New Run", Vector2(8, 200), _on_new_run)
	_add_button("Continue", Vector2(248, 200), func() -> void: RunManager.continue_run())
	_add_button("To Battle Node", Vector2(8, 250), func() -> void: RunManager.show_screen(RunManager.SCREEN_BATTLE))
	_add_button("Roster", Vector2(248, 250), func() -> void: RunManager.show_screen(RunManager.SCREEN_ROSTER))
	_add_button("Shop", Vector2(8, 300), func() -> void: RunManager.show_screen(RunManager.SCREEN_SHOP))
	_add_button("Inventory", Vector2(248, 300), func() -> void: RunManager.show_screen(RunManager.SCREEN_INVENTORY))

func _add_button(text: String, pos: Vector2, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(220, 40)
	button.position = pos
	button.pressed.connect(action)
	UiStyle.apply_button(button)
	add_child(button)

func _on_new_run() -> void:
	Modal.ask(self, "Start new run?", "Current expedition progress is replaced.", func() -> void: RunManager.start_run())

func _refresh() -> void:
	var state: RunState = RunManager.flow.state
	var alive := 0
	for hero in RunManager.party.members:
		if hero.hp_pct > 0.0:
			alive += 1
	_info.text = "Seed %d | zone %s | node %d/%d (%s)\nGold %d | party %d/4 alive" % [state.seed_value, state.zone_id, state.node_index + 1, state.nodes.size(), RunManager.flow.current_kind(), state.gold, alive]
