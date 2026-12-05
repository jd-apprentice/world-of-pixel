class_name ShopScreen
extends Control

## Real shop. Offers generate per visit, reroll costs rise, sold stays
## sold. Leaving advances the run. Fund checks happen in RunFlow.

var _gold: CurrencyDisplay
var _offers: VBoxContainer
var _status: Label

func _ready() -> void:
	var title := Label.new()
	title.text = "SHOP: Glacier Peddler"
	title.add_theme_font_size_override("font_size", UiStyle.FONT_L)
	title.add_theme_color_override("font_color", UiStyle.TEXT)
	title.position = Vector2(8, 44)
	add_child(title)
	_gold = CurrencyDisplay.new()
	_gold.position = Vector2(8, 74)
	add_child(_gold)
	_offers = VBoxContainer.new()
	_offers.position = Vector2(8, 100)
	add_child(_offers)
	_status = Label.new()
	_status.add_theme_font_size_override("font_size", 13)
	_status.position = Vector2(330, 100)
	add_child(_status)
	var reroll := Button.new()
	reroll.text = "Reroll"
	reroll.custom_minimum_size = Vector2(220, 36)
	reroll.position = Vector2(8, 262)
	reroll.pressed.connect(_on_reroll)
	add_child(reroll)
	var leave := Button.new()
	leave.text = "Continue Expedition"
	leave.custom_minimum_size = Vector2(220, 36)
	leave.position = Vector2(248, 262)
	leave.pressed.connect(func() -> void: RunManager.leave_shop())
	add_child(leave)
	visibility_changed.connect(_on_visibility)

func _on_visibility() -> void:
	if visible:
		RunManager.shop_open()
		_rebuild()

func _rebuild() -> void:
	for child in _offers.get_children():
		child.queue_free()
	_gold.refresh(RunManager.flow.state.gold)
	for offer in RunManager.flow.stock.offers:
		_offers.add_child(_offer_button(offer))

func _offer_button(offer: Dictionary) -> Button:
	var definition := Inventory.load_definition(str(offer["item_id"]))
	var button := Button.new()
	if definition == null:
		button.text = "Unknown ware"
		button.disabled = true
		return button
	button.text = "%s [%s] - %dg%s" % [definition.display_name, definition.rarity, definition.price, " (SOLD)" if bool(offer.get("sold", false)) else ""]
	button.modulate = Rarity.color_for(definition.rarity)
	button.tooltip_text = definition.description
	button.disabled = bool(offer.get("sold", false))
	button.pressed.connect(_on_buy.bind(str(offer["uid"])))
	return button

func _on_buy(uid: String) -> void:
	var result: Dictionary = RunManager.shop_buy(uid)
	if bool(result.get("ok", false)):
		_status.text = "Bought."
	else:
		_status.text = "Cannot buy: %s." % str(result.get("reason", "?"))
	_rebuild()

func _on_reroll() -> void:
	var cost: int = RunManager.flow.stock.reroll_cost()
	var result: Dictionary = RunManager.shop_reroll()
	if bool(result.get("ok", false)):
		_status.text = "Rerolled for %d gold." % cost
	else:
		_status.text = "Cannot reroll: %s." % str(result.get("reason", "?"))
	_rebuild()
