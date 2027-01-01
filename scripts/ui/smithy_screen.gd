extends Control

const EQUIPMENT_SCENE := "res://scenes/equipment/equipment.tscn"
const ACTION_BUTTON_SIZE := Vector2(150.0, 44.0)
const CHOICE_BUTTON_SIZE := Vector2(58.0, 46.0)
const SET_BUTTON_SIZE := Vector2(118.0, 42.0)
const SET_FONT_SIZE := 14
const ICON_SIZE := Vector2(46.0, 46.0)
const ICON_WIDTH := 32
const CHOICE_VARIATION := &"SlotButton"
const RARITY_SHINE := 1.5
const PERCENT := 100.0

var _smithy := Smithy.new(EquipmentInventory.new())
var _materials := MaterialCatalog.new()
var _characters := CharacterCatalog.new()
var _slot: EquipmentSlotDefinition
var _set: EquipmentSetDefinition
var _craft_buttons: Dictionary[StringName, Button] = {}
var _upgrade_buttons: Dictionary[int, Button] = {}

@onready var _gold_label: Label = %GoldLabel
@onready var _back_button: Button = %BackButton
@onready var _stock: MaterialStock = %Stock
@onready var _slots: HBoxContainer = %Slots
@onready var _sets: HBoxContainer = %Sets
@onready var _recipes: VBoxContainer = %Recipes
@onready var _items: VBoxContainer = %Items
@onready var _message: Label = %MessageLabel


func _ready() -> void:
	get_tree().paused = false
	_back_button.pressed.connect(_on_back_pressed)
	var catalog := _smithy.inventory.catalog
	_slot = catalog.slots[0]
	_set = catalog.sets[0]
	_list_slots(catalog.slots)
	_list_sets(catalog.sets)
	_refresh()
	_back_button.grab_focus()


func get_craft_button(rarity: StringName) -> Button:
	return _craft_buttons.get(rarity)


func get_upgrade_button(item_id: int) -> Button:
	return _upgrade_buttons.get(item_id)


func _list_slots(slots: Array[EquipmentSlotDefinition]) -> void:
	var group := ButtonGroup.new()
	for slot in slots:
		var button := _create_choice(CHOICE_BUTTON_SIZE, group, slot == _slot)
		button.icon = slot.icon
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.tooltip_text = slot.display_name
		button.add_theme_constant_override("icon_max_width", ICON_WIDTH)
		button.pressed.connect(_on_slot_chosen.bind(slot))
		_slots.add_child(button)


func _list_sets(sets: Array[EquipmentSetDefinition]) -> void:
	var group := ButtonGroup.new()
	for definition in sets:
		var button := _create_choice(SET_BUTTON_SIZE, group, definition == _set)
		button.text = definition.display_name
		button.add_theme_font_size_override("font_size", SET_FONT_SIZE)
		button.pressed.connect(_on_set_chosen.bind(definition))
		_sets.add_child(button)


func _create_choice(button_size: Vector2, group: ButtonGroup, is_chosen: bool) -> Button:
	var button := CardBuilder.create_button(button_size)
	button.theme_type_variation = CHOICE_VARIATION
	button.toggle_mode = true
	button.button_group = group
	button.button_pressed = is_chosen
	return button


func _refresh() -> void:
	_gold_label.text = "Gold: %d" % SaveManager.get_gold()
	_stock.refresh()
	for list: Control in [_recipes, _items]:
		for child in list.get_children():
			list.remove_child(child)
			child.queue_free()
	_craft_buttons.clear()
	_upgrade_buttons.clear()
	_list_recipes()
	_list_items()



func _list_recipes() -> void:
	for recipe in _smithy.recipes:
		var rarity := _smithy.inventory.catalog.get_rarity(recipe.rarity)
		var title := "%s %s" % [_slot.display_name, _set.genitive]
		var info := _create_info(title, rarity.color)
		info.add_child(_create_detail("%s: %s" % [rarity.display_name, _count_stats(rarity)]))
		info.add_child(PriceTag.new(_smithy.get_crafting_price(recipe), _materials))
		var button := _create_action("Herstellen", _smithy.can_craft(recipe))
		button.pressed.connect(_on_craft_pressed.bind(recipe))
		_craft_buttons[recipe.rarity] = button
		_recipes.add_child(_create_card(_slot.icon, rarity.color, info, button))


func _count_stats(rarity: EquipmentRarityDefinition) -> String:
	return "1 Bonus" if rarity.stat_count == 1 else "%d Boni" % rarity.stat_count


func _list_items() -> void:
	var items := _smithy.inventory.get_all_items()
	items.sort_custom(_is_listed_first)
	if items.is_empty():
		var hint := "Noch keine Ausrüstung. Stell links dein erstes Teil her."
		_items.add_child(CardBuilder.create_paragraph(hint, 16, CardBuilder.DESCRIPTION_COLOR))
	for item in items:
		_items.add_child(_create_item_card(item))


func _is_listed_first(first: EquipmentItem, second: EquipmentItem) -> bool:
	var is_first_worn := _smithy.inventory.get_wearer(first) != &""
	if is_first_worn != (_smithy.inventory.get_wearer(second) != &""):
		return is_first_worn
	var catalog := _smithy.inventory.catalog
	var first_rank := catalog.get_rarity(first.rarity).rank
	var second_rank := catalog.get_rarity(second.rarity).rank
	return first.id < second.id if first_rank == second_rank else first_rank > second_rank


func _create_item_card(item: EquipmentItem) -> PanelContainer:
	var catalog := _smithy.inventory.catalog
	var rarity := catalog.get_rarity(item.rarity)
	var info := _create_info(catalog.get_item_name(item), rarity.color)
	info.add_child(_create_detail(catalog.describe_stats(item)))
	var wearer := _characters.get_definition(_smithy.inventory.get_wearer(item))
	if wearer != null:
		var text := "Trägt gerade: %s" % wearer.display_name
		info.add_child(CardBuilder.create_colored_label(text, 14, CardBuilder.ACCENT_COLOR))
	var button := _create_action("Verbessern", _smithy.can_upgrade(item))
	if item.is_fully_upgraded():
		button.text = "Maximal"
	else:
		info.add_child(PriceTag.new(_smithy.get_upgrade_price(item), _materials))
	button.pressed.connect(_on_upgrade_pressed.bind(item))
	_upgrade_buttons[item.id] = button
	return _create_card(catalog.get_item_icon(item), rarity.color, info, button)


func _create_info(title: String, color: Color) -> VBoxContainer:
	var info := CardBuilder.create_column(3)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(CardBuilder.create_paragraph(title, 17, color))
	return info


func _create_detail(text: String) -> Label:
	return CardBuilder.create_paragraph(text, 14, CardBuilder.DESCRIPTION_COLOR)


func _create_card(
	icon: Texture2D, color: Color, info: VBoxContainer, button: Button
) -> PanelContainer:
	var medallion := CardBuilder.create_medallion(icon)
	medallion.custom_minimum_size = ICON_SIZE
	medallion.self_modulate = color * RARITY_SHINE
	var row := CardBuilder.create_row(12)
	row.add_child(medallion)
	row.add_child(info)
	row.add_child(button)
	return CardBuilder.create_compact_card(row)


func _create_action(text: String, is_possible: bool) -> Button:
	var button := CardBuilder.create_button(ACTION_BUTTON_SIZE)
	button.text = text
	button.disabled = not is_possible
	return button


func _focus(button: Button) -> void:
	if button == null or button.disabled:
		_back_button.grab_focus()
	else:
		button.grab_focus()


func _on_slot_chosen(slot: EquipmentSlotDefinition) -> void:
	_slot = slot
	_refresh()


func _on_set_chosen(definition: EquipmentSetDefinition) -> void:
	_set = definition
	_refresh()


func _on_craft_pressed(recipe: CraftingRecipeDefinition) -> void:
	var item := _smithy.craft(recipe, _slot, _set)
	if item == null:
		return
	var catalog := _smithy.inventory.catalog
	_message.text = (
		"Hergestellt: %s (%s)" % [catalog.get_item_name(item), catalog.describe_stats(item)]
	)
	AudioManager.play_sfx(&"level_up")
	_refresh()
	_focus(get_craft_button(recipe.rarity))


func _on_upgrade_pressed(item: EquipmentItem) -> void:
	if not _smithy.upgrade(item):
		return
	var bonus := roundi(EquipmentItem.GROWTH_PER_LEVEL * item.level * PERCENT)
	var item_name := _smithy.inventory.catalog.get_item_name(item)
	_message.text = "%s: alle Werte jetzt +%d %% stärker." % [item_name, bonus]
	AudioManager.play_sfx(&"level_up")
	_refresh()
	_focus(get_upgrade_button(item.id))


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(EQUIPMENT_SCENE)
