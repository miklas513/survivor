extends HBoxContainer
class_name RuneWorkshop

signal changed(message: String)

const HINT := (
	"Runen bleiben dir immer: Herausnehmen ist kostenlos, "
	+ "und beim Verkauf kommen sie in den Beutel zurück."
)
const LIST_TITLE := "Runen einsetzen"
const TIER_NAMES: Array[String] = ["I", "II", "III"]
const TIER_BUTTON_SIZE := Vector2(104.0, 48.0)
const SOCKET_BUTTON_SIZE := Vector2(190.0, 48.0)
const SOCKET_FONT_SIZE := 14
const SOCKET_ICON_WIDTH := 28
const SOCKET_GAP := 8
const UNKNOWN_ICON: Texture2D = preload("res://assets/icons/unknown.webp")
const UNKNOWN_NAME := "Unbekannte Rune"

var _smith: RuneSmith
var _materials := MaterialCatalog.new()
var _characters := CharacterCatalog.new()
var _tier := 1
var _picked_item: EquipmentItem
var _picked_socket := 0
var _craft_buttons: Dictionary[StringName, Button] = {}
var _insert_buttons: Dictionary[StringName, Button] = {}
var _socket_buttons: Dictionary[String, Button] = {}
var _remove_button: Button

@onready var _tiers: ChoiceRow = %Tiers
@onready var _runes: VBoxContainer = %Runes
@onready var _title: Label = %SocketTitle
@onready var _list_button: Button = %ListButton
@onready var _items: VBoxContainer = %SocketItems
@onready var _scroll: ScrollContainer = %SocketScroll


func open(inventory: EquipmentInventory) -> void:
	if _smith == null:
		_start(inventory)
	_picked_item = null
	refresh()
	show()


func refresh() -> void:
	_list_runes()
	_list_button.visible = _picked_item != null
	for child in _items.get_children():
		_items.remove_child(child)
		child.queue_free()
	_socket_buttons.clear()
	_insert_buttons.clear()
	_remove_button = null
	if _picked_item == null:
		_title.text = LIST_TITLE
		_list_items()
	else:
		_title.text = _smith.inventory.catalog.get_item_name(_picked_item)
		_list_choices()


func get_craft_button(rune_id: StringName) -> Button:
	return _craft_buttons.get(rune_id)


func get_insert_button(rune_id: StringName) -> Button:
	return _insert_buttons.get(rune_id)


func get_remove_button() -> Button:
	return _remove_button


func get_socket_button(item_id: int, socket: int) -> Button:
	return _socket_buttons.get(_get_socket_key(item_id, socket))


func _start(inventory: EquipmentInventory) -> void:
	_smith = RuneSmith.new(inventory)
	for tier in _smith.runes.get_tiers():
		_tiers.add_choice(TIER_BUTTON_SIZE).text = "Stufe %s" % TIER_NAMES[tier - 1]
	_tiers.chosen.connect(_on_tier_chosen)
	_list_button.pressed.connect(_on_list_pressed)


func _list_runes() -> void:
	for child in _runes.get_children():
		_runes.remove_child(child)
		child.queue_free()
	_craft_buttons.clear()
	for rune in _smith.runes.get_of_tier(_tier):
		var info := _create_rune_info(rune)
		info.add_child(PriceTag.new(_smith.get_price(rune), _materials))
		var button := SmithyCard.create_action("Herstellen", _smith.can_craft(rune))
		button.pressed.connect(_on_craft_pressed.bind(rune))
		_craft_buttons[rune.id] = button
		_runes.add_child(SmithyCard.create(rune.icon, Color.WHITE, info, button))


func _create_rune_info(rune: RuneDefinition) -> VBoxContainer:
	var info := SmithyCard.create_info(rune.display_name, CardBuilder.ACCENT_COLOR)
	var effect := _smith.inventory.catalog.describe_rune(rune)
	var count := "· %d im Beutel" % RunePouch.get_amount(rune.id)
	count = count.replace(" ", EquipmentCatalog.NO_BREAK_SPACE)
	info.add_child(SmithyCard.create_detail("%s %s" % [effect, count]))
	return info


func _list_items() -> void:
	var items := _smith.inventory.get_sorted_items()
	if items.is_empty():
		_add_hint("Noch keine Ausrüstung, in die eine Rune passt.")
	for item in items:
		_items.add_child(_create_item_card(item))


func _create_item_card(item: EquipmentItem) -> PanelContainer:
	var catalog := _smith.inventory.catalog
	var rarity := catalog.get_rarity(item.rarity)
	var info := SmithyCard.create_info(catalog.get_item_name(item), rarity.color)
	var wearer := _characters.get_definition(_smith.inventory.get_wearer(item))
	if wearer != null:
		var text := "Trägt gerade: %s" % wearer.display_name
		info.add_child(CardBuilder.create_colored_label(text, 14, CardBuilder.ACCENT_COLOR))
	var sockets := HFlowContainer.new()
	sockets.add_theme_constant_override("h_separation", SOCKET_GAP)
	sockets.add_theme_constant_override("v_separation", SOCKET_GAP)
	for socket in maxi(catalog.get_socket_count(item), item.runes.size()):
		sockets.add_child(_create_socket(item, socket))
	info.add_child(sockets)
	return SmithyCard.create_without_action(catalog.get_item_icon(item), rarity.color, info)


func _create_socket(item: EquipmentItem, socket: int) -> Button:
	var button := CardBuilder.create_button(SOCKET_BUTTON_SIZE)
	button.add_theme_font_size_override("font_size", SOCKET_FONT_SIZE)
	button.text = "Freier Platz"
	if socket < item.runes.size():
		var rune := _smith.runes.get_definition(item.runes[socket])
		button.text = UNKNOWN_NAME
		button.icon = UNKNOWN_ICON
		if rune != null:
			button.text = _smith.inventory.catalog.describe_rune(rune)
			button.icon = rune.icon
		button.add_theme_constant_override("icon_max_width", SOCKET_ICON_WIDTH)
	button.pressed.connect(_on_socket_pressed.bind(item, socket))
	_socket_buttons[_get_socket_key(item.id, socket)] = button
	return button


func _list_choices() -> void:
	if _picked_socket < _picked_item.runes.size():
		_add_current_rune()
	var choices := _smith.get_choices(_picked_item, _picked_socket)
	if choices.is_empty():
		_add_hint(
			"Keine passende Rune im Beutel. Jede Art passt nur einmal in dasselbe Teil."
		)
	for rune in choices:
		var button := SmithyCard.create_action("Einsetzen", true)
		button.pressed.connect(_on_insert_pressed.bind(rune))
		_insert_buttons[rune.id] = button
		var info := _create_rune_info(rune)
		_items.add_child(SmithyCard.create(rune.icon, Color.WHITE, info, button))


func _add_current_rune() -> void:
	var rune := _smith.runes.get_definition(_picked_item.runes[_picked_socket])
	var is_known := rune != null
	var info := _create_rune_info(rune) if is_known else _create_unknown_info()
	info.add_child(
		CardBuilder.create_colored_label("Jetzt eingesetzt", 14, CardBuilder.SUCCESS_COLOR)
	)
	_remove_button = SmithyCard.create_action("Herausnehmen", true)
	_remove_button.pressed.connect(_on_remove_pressed)
	var icon := rune.icon if is_known else UNKNOWN_ICON
	_items.add_child(SmithyCard.create(icon, Color.WHITE, info, _remove_button))


func _create_unknown_info() -> VBoxContainer:
	var info := SmithyCard.create_info(UNKNOWN_NAME, CardBuilder.ACCENT_COLOR)
	info.add_child(SmithyCard.create_detail("Wirkt erst in einer neueren Version."))
	return info


func _add_hint(text: String) -> void:
	_items.add_child(CardBuilder.create_paragraph(text, 16, CardBuilder.DESCRIPTION_COLOR))


func _get_socket_key(item_id: int, socket: int) -> String:
	return "%d:%d" % [item_id, socket]


func _return_to_list() -> void:
	var item := _picked_item
	_picked_item = null
	refresh()
	var last_socket := _smith.inventory.catalog.get_socket_count(item) - 1
	get_socket_button(item.id, mini(_picked_socket, last_socket)).grab_focus()


func _on_tier_chosen(index: int) -> void:
	_tier = _smith.runes.get_tiers()[index]
	_list_runes()


func _on_craft_pressed(rune: RuneDefinition) -> void:
	if not _smith.craft(rune):
		return
	refresh()
	var button := get_craft_button(rune.id)
	if button.disabled:
		_tiers.get_child(_tier - 1).grab_focus()
	else:
		button.grab_focus()
	AudioManager.play_sfx(&"level_up")
	changed.emit("Hergestellt: %s. Sie liegt im Beutel." % rune.display_name)


func _on_socket_pressed(item: EquipmentItem, socket: int) -> void:
	_picked_item = item
	_picked_socket = socket
	refresh()
	_scroll.scroll_vertical = 0
	_list_button.grab_focus()


func _on_insert_pressed(rune: RuneDefinition) -> void:
	if not _smith.insert(_picked_item, rune, _picked_socket):
		return
	var item_name := _smith.inventory.catalog.get_item_name(_picked_item)
	_return_to_list()
	AudioManager.play_sfx(&"level_up")
	changed.emit("%s steckt jetzt in: %s." % [rune.display_name, item_name])


func _on_remove_pressed() -> void:
	if not _smith.remove(_picked_item, _picked_socket):
		return
	refresh()
	_list_button.grab_focus()
	changed.emit("Die Rune liegt wieder im Beutel.")


func _on_list_pressed() -> void:
	_return_to_list()
