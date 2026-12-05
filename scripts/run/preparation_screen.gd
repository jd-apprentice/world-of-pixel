class_name PreparationScreen
extends Control

## Run hub. Shows seed, node, gold and party health. New Run or Continue.

var _info: Label
var _flash_button: Button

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
	_add_button("New Run", Vector2(8, 190), _on_new_run)
	_add_button("Continue", Vector2(248, 190), func() -> void: RunManager.continue_run())
	_add_button("To Battle Node", Vector2(8, 226), func() -> void: RunManager.show_screen(RunManager.SCREEN_BATTLE))
	_add_button("Roster", Vector2(248, 226), func() -> void: RunManager.show_screen(RunManager.SCREEN_ROSTER))
	_add_button("Shop", Vector2(8, 262), func() -> void: RunManager.show_screen(RunManager.SCREEN_SHOP))
	_add_button("Inventory", Vector2(248, 262), func() -> void: RunManager.show_screen(RunManager.SCREEN_INVENTORY))
	_flash_button = Button.new()
	_flash_button.custom_minimum_size = Vector2(220, 32)
	_flash_button.position = Vector2(8, 298)
	_flash_button.pressed.connect(_on_flash_toggle)
	add_child(_flash_button)
	UiStyle.apply_button(_flash_button)
	var wipe := Button.new()
	wipe.text = "Wipe Progress"
	wipe.custom_minimum_size = Vector2(220, 32)
	wipe.position = Vector2(248, 298)
	wipe.pressed.connect(_on_wipe)
	add_child(wipe)
	UiStyle.apply_button(wipe)

func _add_button(text: String, pos: Vector2, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(220, 32)
	button.position = pos
	button.pressed.connect(action)
	UiStyle.apply_button(button)
	add_child(button)

func _on_new_run() -> void:
	Modal.ask(self, "Start new run?", "Current expedition progress is replaced.", func() -> void: RunManager.start_run())

func _on_wipe() -> void:
	Modal.ask(self, "Wipe all progress?", "Run, meta and unlocks are deleted. Settings survive.", func() -> void: RunManager.wipe_progress())

func _on_flash_toggle() -> void:
	var current := bool(SaveManager.get_setting("reduced_flashes"))
	SaveManager.set_setting("reduced_flashes", not current)
	_refresh()

func _refresh() -> void:
	var state: RunState = RunManager.flow.state
	var alive := 0
	for hero in RunManager.party.members:
		if hero.hp_pct > 0.0:
			alive += 1
	_info.text = "Seed %d | zone %s | node %d/%d (%s)\nGold %d | party %d/4 alive | flashes %s" % [state.seed_value, state.zone_id, state.node_index + 1, state.nodes.size(), RunManager.flow.current_kind(), state.gold, alive, "reduced" if bool(SaveManager.get_setting("reduced_flashes")) else "full"]
	_flash_button.text = "Flashes: reduced" if bool(SaveManager.get_setting("reduced_flashes")) else "Flashes: full"
