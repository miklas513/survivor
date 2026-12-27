extends CanvasLayer
## Pauses the run and offers three random upgrade cards.

@onready var _cards: HBoxContainer = $Center/Panel/VBox/Cards

var _offers: Array[UpgradeDefinition] = []


func _ready() -> void:
	RunManager.leveled_up.connect(_on_leveled_up)
	hide()


func _on_leveled_up(new_level: int) -> void:
	var system := _find_upgrade_system()
	if system == null:
		RunManager.consume_level_up()
		return

	_offers = system.call("get_offers", 3)
	if _offers.is_empty():
		hide()
		RunManager.consume_level_up()
		return

	_populate(new_level)
	show()


func _find_upgrade_system() -> Node:
	return get_tree().get_first_node_in_group("upgrade_system")


func _populate(new_level: int) -> void:
	for child in _cards.get_children():
		child.queue_free()

	for upgrade in _offers:
		var button := Button.new()
		button.custom_minimum_size = Vector2(280.0, 230.0)
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var system := _find_upgrade_system()
		var next_level := 1
		if system != null:
			next_level = int(system.call("get_level", upgrade.id)) + 1
		button.text = "%s\n%s  %d/%d\n\n%s" % [
			upgrade.display_name,
			upgrade.category,
			next_level,
			upgrade.max_level,
			upgrade.description,
		]
		button.pressed.connect(_on_offer_selected.bind(upgrade))
		_cards.add_child(button)


func _on_offer_selected(upgrade: UpgradeDefinition) -> void:
	var system := _find_upgrade_system()
	if system != null:
		system.call("apply", upgrade)
	hide()
	RunManager.consume_level_up()
