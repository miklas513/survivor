extends CanvasLayer

const OFFER_COUNT := 3
const CARD_SIZE := Vector2(280.0, 230.0)

@onready var _cards: HBoxContainer = $Center/Panel/VBox/Cards


func _ready() -> void:
	RunManager.leveled_up.connect(_on_leveled_up)
	hide()


func _on_leveled_up(_new_level: int) -> void:
	var system := _find_upgrade_system()
	if system == null:
		RunManager.consume_level_up()
		return

	var offers: Array[UpgradeDefinition] = system.call("get_offers", OFFER_COUNT)
	if offers.is_empty():
		hide()
		RunManager.consume_level_up()
		return

	_show_offers(offers, system)
	show()


func _find_upgrade_system() -> Node:
	return get_tree().get_first_node_in_group("upgrade_system")


func _show_offers(offers: Array[UpgradeDefinition], system: Node) -> void:
	for child in _cards.get_children():
		child.queue_free()

	for upgrade in offers:
		var next_level := int(system.call("get_level", upgrade.id)) + 1
		_cards.add_child(_create_offer_button(upgrade, next_level))


func _create_offer_button(upgrade: UpgradeDefinition, next_level: int) -> Button:
	var button := Button.new()
	button.custom_minimum_size = CARD_SIZE
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.text = (
		"%s\n%s  %d/%d\n\n%s"
		% [
			upgrade.display_name,
			upgrade.category,
			next_level,
			upgrade.max_level,
			upgrade.description,
		]
	)
	button.pressed.connect(_on_offer_selected.bind(upgrade))
	return button


func _on_offer_selected(upgrade: UpgradeDefinition) -> void:
	var system := _find_upgrade_system()
	if system != null:
		system.call("apply", upgrade)
	hide()
	RunManager.consume_level_up()
