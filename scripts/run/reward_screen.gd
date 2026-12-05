class_name RewardScreen
extends Control

## Placeholder reward choice. Idempotent grant logic arrives in M4.

func _ready() -> void:
	var label := Label.new()
	label.text = "REWARD (placeholder)\nPick a stub reward, then continue."
	label.add_theme_font_size_override("font_size", 16)
	label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	label.offset_top = 48.0
	add_child(label)

	var claim := Button.new()
	claim.text = "Claim Stub Reward"
	claim.custom_minimum_size = Vector2(220, 40)
	claim.position = Vector2(210, 180)
	claim.pressed.connect(_on_claim)
	add_child(claim)

func _on_claim() -> void:
	EventBus.reward_claimed.emit("stub_reward_uid")
	RunManager.show_screen(RunManager.SCREEN_PREPARATION)
