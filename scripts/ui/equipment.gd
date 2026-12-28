extends Control

const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const ACTION_BUTTON_SIZE := Vector2(150.0, 38.0)
const TAKE_OFF_BUTTON_SIZE := Vector2(110.0, 38.0)
const ICON_SIZE := Vector2(52.0, 52.0)
const EMPTY_TINT := Color(0.4, 0.4, 0.45)

var _inventory := EquipmentInventory.new()

@onready var _gold_label: Label = %GoldLabel
@onready var _back_button: Button = %BackButton
@onready var _worn: VBoxContainer = %Worn
@onready var _items: VBoxContainer = %Items


func _ready() -> void:
	get_tree().paused = false
	_back_button.pressed.connect(_on_back_pressed)
	_refresh()
	_back_button.grab_focus()


func _refresh() -> void:
	_gold_label.text = "Gold: %d" % SaveManager.get_gold()
	for list: VBoxContainer in [_worn, _items]:
		for child in list.get_children():
			list.remove_child(child)
			child.queue_free()
	_list_worn()
	_list_set_bonuses()
	_list_items()


func _list_worn() -> void:
	for slot in _inventory.catalog.slots:
		var item: EquipmentItem = _inventory.equipped.get(slot.id)
		_worn.add_child(_create_empty_card(slot) if item == null else _create_worn_card(item))


func _create_empty_card(slot: EquipmentSlotDefinition) -> PanelContainer:
	var row := CardBuilder.create_row(14)
	var icon := _create_icon(slot)
	icon.modulate = EMPTY_TINT
	row.add_child(icon)
	row.add_child(
		CardBuilder.create_colored_label(
			"%s: leer" % slot.display_name, 17, CardBuilder.HINT_COLOR
		)
	)
	return CardBuilder.create_card(row)


func _create_worn_card(item: EquipmentItem) -> PanelContainer:
	var row := _create_item_row(item)
	var button := CardBuilder.create_button(TAKE_OFF_BUTTON_SIZE)
	button.text = "Ablegen"
	button.pressed.connect(_on_take_off_pressed.bind(item.slot))
	row.add_child(button)
	return CardBuilder.create_card(row)


func _list_set_bonuses() -> void:
	for definition in _inventory.catalog.sets:
		var pieces := _inventory.count_pieces(definition.id)
		if pieces > 0:
			_worn.add_child(_create_set_card(definition, pieces))


func _create_set_card(definition: EquipmentSetDefinition, pieces: int) -> PanelContainer:
	var column := CardBuilder.create_column(2)
	column.add_child(
		CardBuilder.create_colored_label(
			"Set %s (%d Teile)" % [definition.display_name, pieces], 17, CardBuilder.ACCENT_COLOR
		)
	)
	for bonus in definition.bonuses:
		var active := pieces >= bonus.pieces
		var text := _inventory.catalog.get_stat(bonus.stat).describe(bonus.value)
		column.add_child(
			CardBuilder.create_colored_label(
				"%d Teile: %s" % [bonus.pieces, text],
				15,
				CardBuilder.SUCCESS_COLOR if active else CardBuilder.HINT_COLOR
			)
		)
	return CardBuilder.create_card(column)


func _list_items() -> void:
	_items.add_child(
		CardBuilder.create_colored_label(
			"Inventar: %d/%d" % [_inventory.items.size(), EquipmentInventory.MAX_ITEMS],
			20,
			CardBuilder.ACCENT_COLOR
		)
	)
	if _inventory.items.is_empty():
		_items.add_child(
			CardBuilder.create_paragraph(
				"Bosse lassen Ausrüstung fallen. Höhere Schwierigkeit bringt bessere Beute.",
				16,
				CardBuilder.DESCRIPTION_COLOR
			)
		)
	var sorted := _inventory.items.duplicate()
	sorted.sort_custom(_is_better)
	for item: EquipmentItem in sorted:
		_items.add_child(_create_item_card(item))


func _is_better(first: EquipmentItem, second: EquipmentItem) -> bool:
	var catalog := _inventory.catalog
	return catalog.get_rarity(first.rarity).rank > catalog.get_rarity(second.rarity).rank


func _create_item_card(item: EquipmentItem) -> PanelContainer:
	var equip := CardBuilder.create_button(ACTION_BUTTON_SIZE)
	equip.text = "Anlegen"
	equip.pressed.connect(_on_equip_pressed.bind(item))
	var sell := CardBuilder.create_button(ACTION_BUTTON_SIZE)
	sell.text = "Verkaufen +%d" % _inventory.get_price(item)
	sell.add_theme_font_size_override("font_size", 15)
	sell.pressed.connect(_on_sell_pressed.bind(item))
	var actions := CardBuilder.create_column(6)
	actions.add_child(equip)
	actions.add_child(sell)
	var row := _create_item_row(item)
	row.add_child(actions)
	return CardBuilder.create_card(row)


func _create_item_row(item: EquipmentItem) -> HBoxContainer:
	var catalog := _inventory.catalog
	var rarity := catalog.get_rarity(item.rarity)
	var info := CardBuilder.create_column(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(CardBuilder.create_paragraph(catalog.get_item_name(item), 17, rarity.color))
	info.add_child(
		CardBuilder.create_paragraph(
			catalog.describe_stats(item), 14, CardBuilder.DESCRIPTION_COLOR
		)
	)
	var row := CardBuilder.create_row(14)
	row.add_child(_create_icon(catalog.get_slot(item.slot)))
	row.add_child(info)
	return row


func _create_icon(slot: EquipmentSlotDefinition) -> PanelContainer:
	var medallion := CardBuilder.create_medallion(slot.icon)
	medallion.custom_minimum_size = ICON_SIZE
	return medallion


func _on_equip_pressed(item: EquipmentItem) -> void:
	_inventory.equip(item)
	_refresh()


func _on_take_off_pressed(slot: StringName) -> void:
	_inventory.unequip(slot)
	_refresh()


func _on_sell_pressed(item: EquipmentItem) -> void:
	_inventory.sell(item)
	_refresh()


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
