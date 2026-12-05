extends Node

## Global cross-scene signals for the run flow.
## UI and screens emit intents through RunManager or directly here.
## Combat rules never live here. Battle-local events stay on BattleController.

signal run_started(run_id: String)
signal preparation_done
signal battle_requested(encounter_id: String)
signal battle_finished(victory: bool)
signal reward_claimed(reward_uid: String)
signal shop_closed
signal inventory_closed
signal run_failed
signal run_completed
signal screen_requested(screen_id: String)
