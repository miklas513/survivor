extends CanvasLayer

const OFFER_COUNT := 3
const LEVEL_UP_TITLE := "Level Up"
const BOSS_REWARD_TITLE := "Mini-Boss besiegt!"
const REWARD_SUBTITLE := "Alles ist auf Maximum! Wähle deinen Bonus."
const REWARD_DIR := "res://data/level_rewards"
const CARD_SCENE: PackedScene = preload("res://scenes/ui/upgrade_card.tscn")

var _offers: Array[UpgradeDefinition] = []
var _pool: Array[UpgradeCard] = []
var _rewards := ResourceDirectory.load_of_type(REWARD_DIR, LevelRewardDefinition)

@onready var _dim: ColorRect = $Dim
@onready var _center: Control = $Center
@onready var _cards: HBoxContainer = $Center/Panel/VBox/Cards
@onready var _title: Label = $Center/Panel/VBox/Title
@onready var _subtitle: Label = $Center/Panel/VBox/Subtitle
@onready var _reroll_button: Button = $Center/Panel/VBox/RerollButton


func _ready() -> void:
	RunManager.leveled_up.connect(_on_leveled_up)
	RunManager.boss_reward_opened.connect(_open.bind(BOSS_REWARD_TITLE))
	_reroll_button.pressed.connect(_on_reroll_pressed)
	for index in OFFER_COUNT:
		var card := CARD_SCENE.instantiate() as UpgradeCard
		card.pressed.connect(_on_card_pressed.bind(index))
		_cards.add_child(card)
		_pool.append(card)
	_rehearse()


func _exit_tree() -> void:
	for card in _pool:
		if not card.is_inside_tree():
			card.queue_free()


func _rehearse() -> void:
	_dim.hide()
	var rehearsal := TextRehearsal.new(_center)
	rehearsal.finished.connect(_on_rehearsed)
	add_child(rehearsal)


func _on_rehearsed() -> void:
	_dim.show()
	visible = RunManager.level_up_active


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
		var card := _deal_card()
		card.show_upgrade(upgrade, int(system.call("get_level", upgrade.id)) + 1)
		card.show_ultra_hint(system.call("describe_ultra", upgrade))
	_show_rerolls()


func _show_rewards() -> void:
	_clear_cards()
	_subtitle.text = REWARD_SUBTITLE
	_reroll_button.hide()
	for reward: LevelRewardDefinition in _rewards:
		_deal_card().show_reward(reward)
	show()


func _clear_cards() -> void:
	for child in _cards.get_children():
		_cards.remove_child(child)


func _deal_card() -> UpgradeCard:
	var card := _pool[_cards.get_child_count()]
	_cards.add_child(card)
	return card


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


func _on_card_pressed(index: int) -> void:
	if _offers.is_empty():
		_on_reward_selected(_rewards[index])
	else:
		_on_offer_selected(_offers[index])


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
