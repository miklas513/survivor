extends CanvasLayer

const OFFER_COUNT := 3
const LEVEL_UP_TITLE := "Level Up"
const BOSS_REWARD_TITLE := "Mini-Boss besiegt!"
const CARD_SCENE: PackedScene = preload("res://scenes/ui/upgrade_card.tscn")

@onready var _cards: HBoxContainer = $Center/Panel/VBox/Cards
@onready var _title: Label = $Center/Panel/VBox/Title

@onready var _subtitle: Label = $Center/Panel/VBox/Subtitle


func _ready() -> void:
	RunManager.leveled_up.connect(_on_leveled_up)
	RunManager.boss_reward_opened.connect(_open.bind(BOSS_REWARD_TITLE))
	hide()


func _on_leveled_up(_new_level: int) -> void:
	_open(LEVEL_UP_TITLE)


func _open(title: String) -> void:
	var system := _find_upgrade_system()
	if system == null:
		RunManager.consume_level_up()
		return

	var offers: Array[UpgradeDefinition] = system.call("get_offers", OFFER_COUNT)
	if offers.is_empty():
		hide()
		RunManager.consume_level_up()
		return

	_title.text = title
	_subtitle.text = "Wähle dein Upgrade! · %s" % UpgradeOverview.describe_slots(system)
	_show_offers(offers, system)
	show()


func _find_upgrade_system() -> Node:
	return get_tree().get_first_node_in_group("upgrade_system")


func _show_offers(offers: Array[UpgradeDefinition], system: Node) -> void:
	for child in _cards.get_children():
		child.queue_free()

	for upgrade in offers:
		var next_level := int(system.call("get_level", upgrade.id)) + 1
		_add_card(upgrade, next_level)


func _add_card(upgrade: UpgradeDefinition, next_level: int) -> void:
	var card := CARD_SCENE.instantiate() as UpgradeCard
	_cards.add_child(card)
	card.show_upgrade(upgrade, next_level)
	card.pressed.connect(_on_offer_selected.bind(upgrade))


func _on_offer_selected(upgrade: UpgradeDefinition) -> void:
	var system := _find_upgrade_system()
	if system != null:
		system.call("apply", upgrade)
	hide()
	RunManager.consume_level_up()
