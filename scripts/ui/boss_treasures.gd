extends Control

signal closed

const ICON_SIZE := Vector2(76.0, 76.0)
const CARD_HEIGHT := 128.0
const NAME_FONT_SIZE := 19
const TEXT_FONT_SIZE := 14
const UNKNOWN_NAME := "???"
const SILHOUETTE: Material = preload("res://assets/materials/silhouette.tres")
const ROOM := "res://assets/menu/room_boss_treasures.webp"

var _maps := MapCatalog.new()

@onready var _background: TextureRect = %Background
@onready var _title: Label = %TreasureTitle
@onready var _cards: GridContainer = %Treasures
@onready var _close_button: Button = %CloseButton


static func describe_progress(inventory: EquipmentInventory) -> String:
	var uniques := inventory.catalog.uniques
	var is_found := func(definition: UniqueItemDefinition) -> bool:
		return inventory.has_found_unique(definition.id)
	return "Boss-Schätze %d/%d" % [uniques.filter(is_found).size(), uniques.size()]


func _ready() -> void:
	hide()
	_close_button.pressed.connect(_close)


func open(inventory: EquipmentInventory) -> void:
	_background.texture = load(ROOM)
	_title.text = describe_progress(inventory)
	for card in _cards.get_children():
		card.free()
	for definition in inventory.catalog.uniques:
		_cards.add_child(_create_card(definition, inventory))
	show()
	_close_button.grab_focus()


func _close() -> void:
	hide()
	_background.texture = null
	closed.emit()


func _create_card(
	definition: UniqueItemDefinition, inventory: EquipmentInventory
) -> PanelContainer:
	var is_found := inventory.has_found_unique(definition.id)
	var icon := CardBuilder.create_medallion(definition.icon)
	icon.custom_minimum_size = ICON_SIZE
	var info := CardBuilder.create_column(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	if is_found:
		_describe_found(info, definition, inventory)
	else:
		(icon.get_child(0) as TextureRect).material = SILHOUETTE
		_describe_unknown(info, definition)
	var row := CardBuilder.create_row(16)
	row.add_child(icon)
	row.add_child(info)
	var card := CardBuilder.create_compact_card(row)
	card.name = String(definition.id)
	card.custom_minimum_size.y = CARD_HEIGHT
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if is_found:
		UniqueCard.frame(card)
	return card


func _describe_found(
	info: VBoxContainer, definition: UniqueItemDefinition, inventory: EquipmentInventory
) -> void:
	var item_name := definition.display_name
	if not inventory.owns_unique(definition.id):
		item_name += " (verkauft)"
	info.add_child(
		CardBuilder.create_colored_label(
			item_name, NAME_FONT_SIZE, EquipmentCatalog.UNIQUE_RARITY.color
		)
	)
	_add_text(info, definition.effect_text, CardBuilder.ACCENT_COLOR)
	_add_text(info, "„%s“" % definition.flavour, CardBuilder.DESCRIPTION_COLOR)
	var origin := "%s · %s" % [definition.boss_name, _get_map_name(definition)]
	_add_text(info, origin, CardBuilder.HINT_COLOR)


func _describe_unknown(info: VBoxContainer, definition: UniqueItemDefinition) -> void:
	info.add_child(
		CardBuilder.create_colored_label(UNKNOWN_NAME, NAME_FONT_SIZE, CardBuilder.HINT_COLOR)
	)
	_add_text(info, "Verborgen in: %s" % _get_map_name(definition), CardBuilder.HINT_COLOR)


func _add_text(info: VBoxContainer, text: String, color: Color) -> void:
	info.add_child(CardBuilder.create_paragraph(text, TEXT_FONT_SIZE, color))


func _get_map_name(definition: UniqueItemDefinition) -> String:
	for map in _maps.definitions:
		if map.boss_id == definition.boss_id:
			return map.display_name
	push_error("BossTreasures: no map has the boss '%s'" % definition.boss_id)
	return ""
