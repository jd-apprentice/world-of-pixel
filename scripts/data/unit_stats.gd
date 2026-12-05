class_name UnitStats
extends Resource

## Shared stat block used by heroes and enemies.
## Plain data only. Damage math lives in DamageResolver (M1).

@export var max_hp: float = 100.0
@export var attack: float = 10.0
@export var defense: float = 0.0
@export var attack_speed: float = 1.0
@export var attack_range: float = 48.0
@export var move_speed: float = 40.0
@export var crit_chance: float = 0.05
@export var crit_damage: float = 1.5
