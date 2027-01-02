extends Control

const EQUIPMENT_SCENE := "res://scenes/equipment/equipment.tscn"
const CHOICE_BUTTON_SIZE := Vector2(58.0, 46.0)
const SET_BUTTON_SIZE := Vector2(118.0, 42.0)
const SET_FONT_SIZE := 14
const ICON_WIDTH := 32
const RUNE_TAB := 1
const TAB_BUTTON_SIZE := Vector2(170.0, 48.0)
const GEAR_HINT := (
	"Material findest du auf allen Karten und in deinem Hafen. "
	+ "Jede Stufe macht alle Werte 10 % stärker."
)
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
@onready var _slots: ChoiceRow = %Slots
@onready var _sets: ChoiceRow = %Sets
@onready var _recipes: VBoxContainer = %Recipes
@onready var _items: VBoxContainer = %Items
@onready var _message: Label = %MessageLabel
@onready var _tabs: ChoiceRow = %Tabs
@onready var _gear_page: Control = %Columns
@onready var _workshop: RuneWorkshop = %RuneWorkshop


func _ready() -> void:
	get_tree().paused = false
	_back_button.pressed.connect(_on_back_pressed)
	var catalog := _smithy.inventory.catalog
	_slot = catalog.slots[0]
	_set = catalog.sets[0]
	_list_slots(catalog.slots)
	_list_sets(catalog.sets)
	_slots.chosen.connect(_on_slot_chosen)
	_sets.chosen.connect(_on_set_chosen)
	_add_tabs()
	_refresh()
	_back_button.grab_focus()


func get_craft_button(rarity: StringName) -> Button:
	return _craft_buttons.get(rarity)


func get_upgrade_button(item_id: int) -> Button:
	return _upgrade_buttons.get(item_id)


func _list_slots(slots: Array[EquipmentSlotDefinition]) -> void:
	for slot in slots:
		var button := _slots.add_choice(CHOICE_BUTTON_SIZE)
		button.icon = slot.icon
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.tooltip_text = slot.display_name
		button.add_theme_constant_override("icon_max_width", ICON_WIDTH)


func _list_sets(sets: Array[EquipmentSetDefinition]) -> void:
	for definition in sets:
		var button := _sets.add_choice(SET_BUTTON_SIZE)
		button.text = definition.display_name
		button.add_theme_font_size_override("font_size", SET_FONT_SIZE)


func _add_tabs() -> void:
	for title: String in ["Ausrüstung", "Runen"]:
		_tabs.add_choice(TAB_BUTTON_SIZE).text = title
	_tabs.chosen.connect(_on_tab_chosen)
	_workshop.changed.connect(_on_runes_changed)


func _show_stock() -> void:
	_gold_label.text = "Gold: %d" % SaveManager.get_gold()
	_stock.refresh()


func _refresh() -> void:
	_show_stock()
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
		var info := SmithyCard.create_info(title, rarity.color)
		var quality := "%s: %s" % [rarity.display_name, _count_stats(rarity)]
		info.add_child(SmithyCard.create_detail(quality))
		info.add_child(PriceTag.new(_smithy.get_crafting_price(recipe), _materials))
		var button := SmithyCard.create_action("Herstellen", _smithy.can_craft(recipe))
		button.pressed.connect(_on_craft_pressed.bind(recipe))
		_craft_buttons[recipe.rarity] = button
		_recipes.add_child(SmithyCard.create(_slot.icon, rarity.color, info, button))


func _count_stats(rarity: EquipmentRarityDefinition) -> String:
	return "1 Bonus" if rarity.stat_count == 1 else "%d Boni" % rarity.stat_count


func _list_items() -> void:
	var items := _smithy.inventory.get_sorted_items()
	if items.is_empty():
		var hint := "Noch keine Ausrüstung. Stell links dein erstes Teil her."
		_items.add_child(CardBuilder.create_paragraph(hint, 16, CardBuilder.DESCRIPTION_COLOR))
	for item in items:
		_items.add_child(_create_item_card(item))


func _create_item_card(item: EquipmentItem) -> PanelContainer:
	var catalog := _smithy.inventory.catalog
	var rarity := catalog.get_rarity(item.rarity)
	var info := SmithyCard.create_info(catalog.get_item_name(item), rarity.color)
	info.add_child(SmithyCard.create_detail(catalog.describe_stats(item)))
	var wearer := _characters.get_definition(_smithy.inventory.get_wearer(item))
	if wearer != null:
		var text := "Trägt gerade: %s" % wearer.display_name
		info.add_child(CardBuilder.create_colored_label(text, 14, CardBuilder.ACCENT_COLOR))
	if not _is_worn_by_hero(item):
		info.add_child(WornComparison.new(item, _smithy.inventory))
	var button := SmithyCard.create_action("Verbessern", _smithy.can_upgrade(item))
	if item.is_fully_upgraded():
		button.text = "Maximal"
	else:
		info.add_child(PriceTag.new(_smithy.get_upgrade_price(item), _materials))
	button.pressed.connect(_on_upgrade_pressed.bind(item))
	_upgrade_buttons[item.id] = button
	return SmithyCard.create(catalog.get_item_icon(item), rarity.color, info, button)


func _is_worn_by_hero(item: EquipmentItem) -> bool:
	return _smithy.inventory.get_wearer(item) == SaveManager.get_selected_character()


func _focus(button: Button) -> void:
	if button == null or button.disabled:
		_back_button.grab_focus()
	else:
		button.grab_focus()


func _on_slot_chosen(index: int) -> void:
	_slot = _smithy.inventory.catalog.slots[index]
	_refresh()


func _on_set_chosen(index: int) -> void:
	_set = _smithy.inventory.catalog.sets[index]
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


func _on_tab_chosen(index: int) -> void:
	var shows_runes := index == RUNE_TAB
	_gear_page.visible = not shows_runes
	_message.text = RuneWorkshop.HINT if shows_runes else GEAR_HINT
	if shows_runes:
		_workshop.open(_smithy.inventory)
	else:
		_workshop.hide()
		_refresh()


func _on_runes_changed(message: String) -> void:
	_message.text = message
	_show_stock()


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(EQUIPMENT_SCENE)
