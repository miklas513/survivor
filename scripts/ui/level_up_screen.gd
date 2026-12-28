extends CanvasLayer

const OFFER_COUNT := 3
const LEVEL_UP_TITLE := "Level Up"
const BOSS_REWARD_TITLE := "Mini-Boss besiegt!"
const REWARD_SUBTITLE := "Alles ist auf Maximum! Wähle deinen Bonus."
const REWARD_DIR := "res://data/level_rewards"
const CARD_SCENE: PackedScene = preload("res://scenes/ui/upgrade_card.tscn")

var _offers: Array[UpgradeDefinition] = []
var _rewards := ResourceDirectory.load_of_type(REWARD_DIR, LevelRewardDefinition)

@onready var _cards: HBoxContainer = $Center/Panel/VBox/Cards
@onready var _title: Label = $Center/Panel/VBox/Title
@onready var _subtitle: Label = $Center/Panel/VBox/Subtitle
@onready var _reroll_button: Button = $Center/Panel/VBox/RerollButton


func _ready() -> void:
	RunManager.leveled_up.connect(_on_leveled_up)
	RunManager.boss_reward_opened.connect(_open.bind(BOSS_REWARD_TITLE))
	_reroll_button.pressed.connect(_on_reroll_pressed)
	hide()


func _on_leveled_up(_new_level: int) -> void:
	_open(LEVEL_UP_TITLE)


func _open(title: String) -> void:
	var system := _find_upgrade_system()
	if system == null:
		RunManager.consume_level_up()
		return

	_offers = system.call("get_offers", OFFER_COUNT)
	_title.text = title
	if _offers.is_empty():
		_show_rewards()
		return
	_subtitle.text = "Wähle dein Upgrade! · %s" % UpgradeOverview.describe_slots(system)
	_show_offers(system)
	show()


func _find_upgrade_system() -> Node:
	return get_tree().get_first_node_in_group("upgrade_system")


func _show_offers(system: Node) -> void:
	_clear_cards()
	for upgrade in _offers:
		var next_level := int(system.call("get_level", upgrade.id)) + 1
		_add_card(upgrade, next_level, system.call("describe_ultra", upgrade))
	_show_rerolls()


func _show_rewards() -> void:
	_clear_cards()
	_subtitle.text = REWARD_SUBTITLE
	_reroll_button.hide()
	for reward: LevelRewardDefinition in _rewards:
		var card := CARD_SCENE.instantiate() as UpgradeCard
		_cards.add_child(card)
		card.show_reward(reward)
		card.pressed.connect(_on_reward_selected.bind(reward))
	show()


func _clear_cards() -> void:
	for child in _cards.get_children():
		child.queue_free()


func _show_rerolls() -> void:
	var rerolls := RunManager.get_rerolls_left()
	_reroll_button.text = "Neue Karten (%d)" % rerolls
	_reroll_button.visible = rerolls > 0


func _on_reroll_pressed() -> void:
	if not RunManager.use_reroll():
		return
	var system := _find_upgrade_system()
	_offers = system.call("get_offers", OFFER_COUNT, _offers)
	_show_offers(system)


func _add_card(upgrade: UpgradeDefinition, next_level: int, ultra_hint: String) -> void:
	var card := CARD_SCENE.instantiate() as UpgradeCard
	_cards.add_child(card)
	card.show_upgrade(upgrade, next_level)
	card.show_ultra_hint(ultra_hint)
	card.pressed.connect(_on_offer_selected.bind(upgrade))


func _on_offer_selected(upgrade: UpgradeDefinition) -> void:
	var system := _find_upgrade_system()
	if system != null:
		system.call("apply", upgrade)
	hide()
	RunManager.consume_level_up()


func _on_reward_selected(reward: LevelRewardDefinition) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player != null:
		reward.grant(player)
	hide()
	RunManager.consume_level_up()
