extends Control

const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const SECONDS_PER_MINUTE := 60.0
const MINUTES_PER_HOUR := 60

var _inventory := EquipmentInventory.new()
var _market := Market.new(_inventory)
var _materials := MaterialCatalog.new()
var _buy_buttons: Array[Button] = []

@onready var _gold_label: Label = %GoldLabel
@onready var _back_button: Button = %BackButton
@onready var _stock: MaterialStock = %Stock
@onready var _renewal: Label = %RenewalLabel
@onready var _offers: VBoxContainer = %Offers
@onready var _exchange: ExchangePanel = %Exchange
@onready var _message: Label = %MessageLabel


func _ready() -> void:
	get_tree().paused = false
	_back_button.pressed.connect(_on_back_pressed)
	_exchange.traded.connect(_on_traded)
	$DayTimer.timeout.connect(_on_time_passed)
	_refresh()
	_show_time_left()
	_back_button.grab_focus()


func get_market() -> Market:
	return _market


func get_buy_button(index: int) -> Button:
	return _buy_buttons[index]


func _refresh() -> void:
	_show_stock()
	for child in _offers.get_children():
		_offers.remove_child(child)
		child.queue_free()
	_buy_buttons.clear()
	for offer in _market.offers:
		_offers.add_child(_create_card(offer))


func _show_stock() -> void:
	_gold_label.text = "Gold: %d" % SaveManager.get_gold()
	_stock.refresh()


func _show_time_left() -> void:
	var minutes := ceili(_market.get_seconds_left() / SECONDS_PER_MINUTE)
	_renewal.text = (
		"Neue Angebote in %d Std. %d Min."
		% [floori(float(minutes) / MINUTES_PER_HOUR), minutes % MINUTES_PER_HOUR]
	)


func _create_card(offer: MarketOffer) -> PanelContainer:
	var info := SmithyCard.create_info(offer.title, offer.color)
	info.add_child(SmithyCard.create_detail(offer.detail))
	if offer.item != null and not offer.is_bought:
		info.add_child(WornComparison.new(offer.item, _inventory))
	var button := SmithyCard.create_action("Kaufen", _market.can_buy(offer))
	if offer.is_bought:
		button.text = "Gekauft"
	else:
		info.add_child(PriceTag.new(MaterialPrice.new(offer.gold, {}), _materials))
		if not _market.has_room(offer):
			button.text = "Inventar voll"
	button.pressed.connect(_on_buy_pressed.bind(offer))
	_buy_buttons.append(button)
	return SmithyCard.create(offer.icon, offer.color, info, button)


func _on_buy_pressed(offer: MarketOffer) -> void:
	if not _market.buy(offer):
		return
	_message.text = "Gekauft: %s (%s)" % [offer.title, offer.detail]
	AudioManager.play_sfx(&"level_up")
	_refresh()
	_exchange.refresh()
	_back_button.grab_focus()


func _on_traded(message: String) -> void:
	_message.text = message
	_show_stock()


func _on_time_passed() -> void:
	if _market.refresh():
		_message.text = "Ein neuer Tag: Der Händler hat neue Ware."
		_refresh()
		if get_viewport().gui_get_focus_owner() == null:
			_back_button.grab_focus()
	_show_time_left()


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
