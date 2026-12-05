class_name HeroDefinition
extends Resource

## Data for one hero. Filename must equal id (example: knight.tres).
## Behavior (roles, traits, growth) is implemented in M2. This is storage only.

@export var id: String = ""
@export var display_name: String = ""
@export var role: String = "melee_dps"
@export var rarity: String = "common"
@export var portrait: Texture2D
@export var sprite_frames: SpriteFrames
@export var base_stats: UnitStats
@export var damage_type: String = "physical"
@export var ability_ids: Array[String] = []
@export var trait_ids: Array[String] = []
@export var equipment_slots: Array[String] = ["weapon", "armor", "accessory"]
