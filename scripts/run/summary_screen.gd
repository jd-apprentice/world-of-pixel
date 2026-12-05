class_name SummaryScreen
extends Control

## Run summary. Shows victory or defeat with run statistics.

var _title: Label
var _stats: Label

func _ready() -> void:
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 20)
	_title.position = Vector2(8, 44)
	add_child(_title)
	_stats = Label.new()
	_stats.add_theme_font_size_override("font_size", 14)
	_stats.position = Vector2(8, 90)
	add_child(_stats)
	var again := Button.new()
	again.text = "New Run"
	again.custom_minimum_size = Vector2(220, 40)
	again.position = Vector2(8, 260)
	again.pressed.connect(func() -> void: RunManager.start_run())
	add_child(again)
	var hub := Button.new()
	hub.text = "Run Hub"
	hub.custom_minimum_size = Vector2(220, 40)
	hub.position = Vector2(248, 260)
	hub.pressed.connect(func() -> void: RunManager.show_screen(RunManager.SCREEN_PREPARATION))
	add_child(hub)
	visibility_changed.connect(_on_visibility)

func _on_visibility() -> void:
	if visible:
		_build()

func _build() -> void:
	var state: RunState = RunManager.flow.state
	var victory := state.status == "victory"
	_title.text = "RUN COMPLETE: VICTORY" if victory else "RUN FAILED"
	_stats.text = "Zone: %s\nNodes cleared: %d\nBattles won: %d\nGold earned: %d" % [state.zone_id, state.node_index, state.fights_won, state.gold_earned]
