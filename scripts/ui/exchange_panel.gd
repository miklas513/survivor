extends VBoxContainer
class_name ExchangePanel

signal traded(message: String)

const CHOICE_BUTTON_SIZE := Vector2(70.0, 54.0)
const TRADE_BUTTON_SIZE := Vector2(0.0, 52.0)
const ICON_WIDTH := 36
const AMOUNTS: Array[int] = [1, 10]
const FIRST_GIVEN := 1
const FIRST_WANTED := 5

var _exchange := MaterialExchange.new()
var _materials := MaterialCatalog.new().definitions
var _given := FIRST_GIVEN
var _wanted := FIRST_WANTED
var _trade_buttons: Dictionary[int, Button] = {}
var _trade_all_button: ConfirmButton

@onready var _given_row: ChoiceRow = %GivenRow
@onready var _wanted_row: ChoiceRow = %WantedRow
@onready var _trades: VBoxContainer = %Trades


func _ready() -> void:
	for row: ChoiceRow in [_given_row, _wanted_row]:
		for material in _materials:
			var button := row.add_choice(CHOICE_BUTTON_SIZE)
			button.icon = material.icon
			button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			button.tooltip_text = material.display_name
			button.add_theme_constant_override("icon_max_width", ICON_WIDTH)
	_given_row.chosen.connect(_on_given_chosen)
	_wanted_row.chosen.connect(_on_wanted_chosen)
	refresh()


func choose(given: int, wanted: int) -> void:
	_given = given
	_wanted = wanted
	refresh()


func refresh() -> void:
	(_given_row.get_child(_given) as Button).button_pressed = true
	(_wanted_row.get_child(_wanted) as Button).button_pressed = true
	for child in _trades.get_children():
		_trades.remove_child(child)
		child.queue_free()
	_trade_buttons.clear()
	for times in AMOUNTS:
		var button := Button.new()
		button.pressed.connect(_on_trade_pressed.bind(times))
		_add_trade(button, _describe(times), times)
		_trade_buttons[times] = button
	_add_trade_all()


func get_trade_button(times: int) -> Button:
	return _trade_buttons.get(times)


func get_trade_all_button() -> ConfirmButton:
	return _trade_all_button


func _add_trade_all() -> void:
	var possible := _count_possible()
	_trade_all_button = ConfirmButton.new()
	_trade_all_button.question = "Wirklich so viel tauschen?"
	_trade_all_button.confirmed.connect(_on_trade_pressed.bind(possible))
	var text := "Alles: %s" % _describe(possible) if possible > 0 else "Alles tauschen"
	_add_trade(_trade_all_button, text, maxi(possible, 1))


func _add_trade(button: Button, text: String, times: int) -> void:
	button.text = text
	button.custom_minimum_size = TRADE_BUTTON_SIZE
	button.disabled = times > _count_possible()
	button.add_theme_font_size_override("font_size", 18)
	_trades.add_child(button)


func _describe(times: int) -> String:
	var given := _materials[_given]
	var wanted := _materials[_wanted]
	var amounts := _exchange.get_rate(given, wanted) * times
	return (
		"%d %s gegen %d %s" % [amounts.x, given.display_name, amounts.y, wanted.display_name]
	)


func _count_possible() -> int:
	return _exchange.count_possible(_materials[_given], _materials[_wanted])


func _focus_trade(times: int) -> void:
	var button := get_trade_button(times)
	if button == null or button.disabled:
		_given_row.get_child(_given).grab_focus()
	else:
		button.grab_focus()


func _on_given_chosen(index: int) -> void:
	choose(index, _given if index == _wanted else _wanted)


func _on_wanted_chosen(index: int) -> void:
	choose(_wanted if index == _given else _given, index)


func _on_trade_pressed(times: int) -> void:
	var message := "Getauscht: %s." % _describe(times)
	if not _exchange.trade(_materials[_given], _materials[_wanted], times):
		return
	AudioManager.play_sfx(&"xp_pickup")
	refresh()
	_focus_trade(times)
	traded.emit(message)
