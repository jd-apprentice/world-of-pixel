extends Node

## Global cross-scene signals for the run flow.
## UI and screens emit intents through RunManager or directly here.
## Combat rules never live here. Battle-local events stay on BattleController.

@warning_ignore("unused_signal")
signal run_started(run_id: String)
@warning_ignore("unused_signal")
signal preparation_done
@warning_ignore("unused_signal")
signal battle_requested(encounter_id: String)
@warning_ignore("unused_signal")
signal battle_finished(victory: bool)
@warning_ignore("unused_signal")
signal reward_claimed(reward_uid: String)
@warning_ignore("unused_signal")
signal shop_closed
@warning_ignore("unused_signal")
signal inventory_closed
@warning_ignore("unused_signal")
signal run_failed
@warning_ignore("unused_signal")
signal run_completed
@warning_ignore("unused_signal")
signal screen_requested(screen_id: String)
