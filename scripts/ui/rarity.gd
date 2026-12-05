class_name Rarity
extends RefCounted

## Rarity order and display colors. Used by shop, inventory and tooltips.

const ORDER := ["common", "uncommon", "rare", "epic", "legendary"]

const COLORS := {
	"common": Color(0.75, 0.75, 0.75),
	"uncommon": Color(0.35, 0.85, 0.35),
	"rare": Color(0.35, 0.6, 1.0),
	"epic": Color(0.7, 0.4, 1.0),
	"legendary": Color(1.0, 0.6, 0.2),
}

static func color_for(rarity: String) -> Color:
	return COLORS.get(rarity, Color.WHITE)

static func rank_of(rarity: String) -> int:
	return ORDER.find(rarity)
