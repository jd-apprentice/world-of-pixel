class_name HeroDefinition
extends Resource

## Data for one hero. Filename must equal id (example: knight.tres).
## Growth, traits and resistances feed Party battle stat computation.

@export var id: String = ""
@export var display_name: String = ""
@export var lore_short: String = ""
@export var class_id: String = ""
@export var role: String = "melee_dps"
@export var rarity: String = "common"
@export var portrait: Texture2D
@export var sprite_frames: SpriteFrames
@export var sprite_sheet: Texture2D
@export var base_stats: UnitStats
@export var damage_type: String = "physical"
@export var resistances: Dictionary = {}
@export var growth_per_level: Dictionary = {"max_hp": 0.10, "attack": 0.08, "defense": 0.05}
@export var ability_ids: Array[String] = []
@export var trait_ids: Array[String] = []
@export var equipment_slots: Array[String] = ["weapon", "armor", "accessory"]
