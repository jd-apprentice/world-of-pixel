extends Node

## Placeholder run state for Milestone 0. No combat rules here.
## Holds navigation state and stub party data so screens can be tested.
## Real party, gold, inventory and seed logic arrives in M2/M4.

const SCREEN_PREPARATION := "preparation"
const SCREEN_BATTLE := "battle"
const SCREEN_REWARD := "reward"
const SCREEN_SHOP := "shop"
const SCREEN_INVENTORY := "inventory"
const SCREEN_ROSTER := "roster"

var current_screen: String = SCREEN_PREPARATION
var current_encounter_id: String = ""
var party: Party
var gold: int = 0
var node_index: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	party = Party.default_party()

func start_run() -> void:
	node_index = 0
	gold = 0
	current_encounter_id = ""
	show_screen(SCREEN_PREPARATION)
	EventBus.run_started.emit("stub_run")

func show_screen(screen_id: String) -> void:
	current_screen = screen_id
	EventBus.screen_requested.emit(screen_id)

func request_battle(encounter_id: String) -> void:
	current_encounter_id = encounter_id
	EventBus.battle_requested.emit(encounter_id)
	show_screen(SCREEN_BATTLE)

func report_battle_result(victory: bool) -> void:
	EventBus.battle_finished.emit(victory)
	if victory:
		node_index += 1
		show_screen(SCREEN_REWARD)
	else:
		EventBus.run_failed.emit()
