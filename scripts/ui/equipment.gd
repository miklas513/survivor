extends Control

const EQUIPMENT_SCENE := "res://scenes/equipment/equipment.tscn"
const SMITHY_SCENE := "res://scenes/smithy/smithy.tscn"
const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const ACTION_BUTTON_SIZE := Vector2(150.0, 40.0)
const TAKE_OFF_BUTTON_SIZE := Vector2(90.0, 42.0)
const WEARER_ICON_SIZE := Vector2(24.0, 24.0)
const ICON_SIZE := Vector2(46.0, 46.0)
const EMPTY_TINT := Color(0.4, 0.4, 0.45)
const NEW_TEXT := "Neu"
const NEW_VARIATION := &"BadgePanel"
const BADGE_GAP := 6
const RARITY_SHINE := 1.5

static var _requested_hero: StringName = &""
static var _return_scene: String = MAIN_MENU_SCENE

var _inventory := EquipmentInventory.new()
var _advisor := EquipmentAdvisor.new(_inventory)
var _outfit := HeroOutfit.new(_inventory.catalog)
var _new_items := _inventory.get_new_items()
var _characters := CharacterCatalog.new()
var _hero_id: StringName = _characters.get_selected_id()
var _back_scene: String = _return_scene
var _slot_filter: StringName = &""

@onready var _gold_label: Label = %GoldLabel
@onready var _back_button: Button = %BackButton
@onready var _hero_tabs: HBoxContainer = %HeroTabs
@onready var _slot_buttons: HBoxContainer = %SlotFilter
@onready var _totals: Label = %Totals
@onready var _bag_label: Label = %BagLabel
@onready var _worn: VBoxContainer = %Worn
@onready var _items: VBoxContainer = %Items
@onready var _item_scroll: ScrollContainer = %ItemScroll
@onready var _smithy_button: Button = %SmithyButton
@onready var _treasure_button: Button = %TreasureButton
@onready var _treasures: Control = %BossTreasures
@onready var _preview: HeroPreview = %HeroPreview
@onready var _best_button: Button = %BestButton


static func open_for_hero(tree: SceneTree, hero_id: StringName, return_scene: String) -> void:
	_requested_hero = hero_id
	_return_scene = return_scene
	tree.change_scene_to_file(EQUIPMENT_SCENE)


func _ready() -> void:
	get_tree().paused = false
	_take_request()
	_back_button.pressed.connect(_on_back_pressed)
	_smithy_button.pressed.connect(_on_smithy_pressed)
	_treasure_button.pressed.connect(_on_treasures_pressed)
	_treasures.connect("closed", _treasure_button.grab_focus)
	_best_button.pressed.connect(_on_best_pressed)
	_hero_tabs.connect("hero_chosen", _on_hero_chosen)
	_slot_buttons.connect("slot_chosen", _on_slot_chosen)
	_hero_tabs.call("show_heroes", _get_owned_heroes(), _hero_id)
	_slot_buttons.call("show_slots", _inventory.catalog.slots)
	_refresh()
	_back_button.grab_focus()
	_inventory.mark_all_seen()


func get_shown_hero() -> StringName:
	return _hero_id


func _take_request() -> void:
	if _inventory.can_wear(_requested_hero):
		_hero_id = _requested_hero
	_requested_hero = &""
	_return_scene = MAIN_MENU_SCENE


func _get_owned_heroes() -> Array[CharacterDefinition]:
	return _characters.get_definitions().filter(_characters.is_owned)


func _refresh() -> void:
	_gold_label.text = "Gold: %d" % SaveManager.get_gold()
	_bag_label.text = "Inventar: %d/%d" % [_inventory.items.size(), EquipmentInventory.MAX_ITEMS]
	_treasure_button.text = _treasures.call("describe_progress", _inventory)
	for list: VBoxContainer in [_worn, _items]:
		for child in list.get_children():
			list.remove_child(child)
			child.queue_free()
	_caption_tabs()
	_show_hero()
	_show_totals()
	_list_worn()
	_list_set_bonuses()
	_list_items()


func _caption_tabs() -> void:
	for hero in _get_owned_heroes():
		var pieces := _inventory.get_worn(hero.id).size()
		var caption := "%s\n%d/%d" % [hero.display_name, pieces, _inventory.catalog.slots.size()]
		_hero_tabs.call("set_caption", hero.id, caption)


func _show_hero() -> void:
	var hero := _characters.get_definition(_hero_id)
	_preview.show_hero(hero, _outfit.create_mesh(hero.gear, _inventory.get_worn(_hero_id)))
	var has_better := _advisor.has_better(_hero_id)
	_best_button.disabled = not has_better
	_best_button.text = "Beste anlegen" if has_better else "Beste angelegt"


func _show_totals() -> void:
	var text := _inventory.catalog.describe_values(_inventory.get_totals(_hero_id))
	var hero_name := _characters.get_definition(_hero_id).display_name
	_totals.text = "%s gesamt: %s" % [hero_name, text if not text.is_empty() else "keine Boni"]


func _list_worn() -> void:
	var worn := _inventory.get_worn(_hero_id)
	for slot in _inventory.catalog.slots:
		var item: EquipmentItem = worn.get(slot.id)
		_worn.add_child(_create_empty_card(slot) if item == null else _create_worn_card(item))


func _create_empty_card(slot: EquipmentSlotDefinition) -> PanelContainer:
	var row := CardBuilder.create_row(14)
	var icon := _create_icon(slot.icon)
	icon.modulate = EMPTY_TINT
	row.add_child(icon)
	row.add_child(
		CardBuilder.create_colored_label("%s: leer" % slot.display_name, 17, CardBuilder.HINT_COLOR)
	)
	return CardBuilder.create_compact_card(row)


func _create_worn_card(item: EquipmentItem) -> PanelContainer:
	var row := _create_item_row(item)
	var button := CardBuilder.create_button(TAKE_OFF_BUTTON_SIZE)
	button.text = "Ablegen"
	button.add_theme_font_size_override("font_size", 15)
	button.pressed.connect(_on_take_off_pressed.bind(item.slot))
	row.add_child(button)
	return _create_framed_card(item, row)


func _list_set_bonuses() -> void:
	for definition in _inventory.catalog.sets:
		var pieces := _inventory.count_pieces(_hero_id, definition.id)
		if pieces > 0:
			_worn.add_child(_create_set_card(definition, pieces))


func _create_set_card(definition: EquipmentSetDefinition, pieces: int) -> PanelContainer:
	var column := CardBuilder.create_column(2)
	column.add_child(
		CardBuilder.create_colored_label(
			"Set %s: %s" % [definition.display_name, _describe_pieces(pieces)],
			17,
			CardBuilder.ACCENT_COLOR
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
	return CardBuilder.create_compact_card(column)


func _describe_pieces(pieces: int) -> String:
	return "1 Teil" if pieces == 1 else "%d Teile" % pieces


func _list_items() -> void:
	var shown := _inventory.items + _inventory.get_items_of_others(_hero_id)
	if _slot_filter != &"":
		shown = shown.filter(_is_in_filter)
	shown.sort_custom(_is_better)
	if shown.is_empty():
		_items.add_child(_create_empty_hint())
	for item in shown:
		_items.add_child(_create_item_card(item))


func _create_empty_hint() -> Label:
	var text := "Bosse lassen Ausrüstung fallen. Höhere Schwierigkeit bringt bessere Beute."
	if _slot_filter != &"":
		text = "Kein Item für diesen Platz."
	return CardBuilder.create_paragraph(text, 16, CardBuilder.DESCRIPTION_COLOR)


func _is_in_filter(item: EquipmentItem) -> bool:
	return item.slot == _slot_filter


func _is_better(first: EquipmentItem, second: EquipmentItem) -> bool:
	if (first in _new_items) != (second in _new_items):
		return first in _new_items
	var catalog := _inventory.catalog
	return catalog.get_rarity(first.rarity).rank > catalog.get_rarity(second.rarity).rank


func _create_item_card(item: EquipmentItem) -> PanelContainer:
	var wearer := _characters.get_definition(_inventory.get_wearer(item))
	var row := _create_item_row(item)
	var info := row.get_node("Info")
	info.add_child(ItemComparison.new(_advisor.get_changes(_hero_id, item), _inventory.catalog))
	_warn_about_lost_effect(info, item.slot)
	if item in _new_items:
		_mark_as_new(info)
	if wearer == null:
		row.add_child(_create_bag_actions(item))
	else:
		info.add_child(_create_wearer_mark(wearer))
		row.add_child(_create_action("Übernehmen", _on_equip_pressed.bind(item)))
	return _create_framed_card(item, row)


func _warn_about_lost_effect(info: Node, slot: StringName) -> void:
	var worn: EquipmentItem = _inventory.get_worn(_hero_id).get(slot)
	if worn == null or not worn.is_unique():
		return
	var text := "Ersetzt den Effekt von: %s" % _inventory.catalog.get_item_name(worn)
	info.add_child(CardBuilder.create_colored_label(text, 14, ItemComparison.WORSE_COLOR))


func _create_framed_card(item: EquipmentItem, row: HBoxContainer) -> PanelContainer:
	var card := CardBuilder.create_compact_card(row)
	if item.is_unique():
		UniqueCard.frame(card)
	return card


func _mark_as_new(info: Node) -> void:
	var badge := CountBadge.new()
	badge.remove_theme_stylebox_override("panel")
	badge.theme_type_variation = NEW_VARIATION
	badge.show_text(NEW_TEXT)
	badge.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var room := MarginContainer.new()
	room.add_theme_constant_override("margin_top", BADGE_GAP)
	room.add_child(badge)
	info.add_child(room)
	info.move_child(room, 0)


func _create_wearer_mark(wearer: CharacterDefinition) -> HBoxContainer:
	var portrait := TextureRect.new()
	portrait.texture = wearer.icon
	portrait.custom_minimum_size = WEARER_ICON_SIZE
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var text := "Trägt gerade: %s" % wearer.display_name
	var mark := CardBuilder.create_row(6)
	mark.add_child(portrait)
	mark.add_child(CardBuilder.create_colored_label(text, 14, CardBuilder.ACCENT_COLOR))
	return mark


func _create_bag_actions(item: EquipmentItem) -> VBoxContainer:
	var actions := CardBuilder.create_column(6)
	actions.add_child(_create_action("Anlegen", _on_equip_pressed.bind(item)))
	actions.add_child(_create_sell_action(item))
	return actions


func _create_sell_action(item: EquipmentItem) -> Button:
	var text := "Verkaufen +%d" % _inventory.get_price(item)
	if not item.is_unique():
		return _create_action(text, _on_sell_pressed.bind(item))
	var button := ConfirmButton.new()
	button.question = "Wirklich weg?"
	button.confirmed.connect(_on_sell_pressed.bind(item))
	_style_action(button, text)
	return button


func _create_action(text: String, action: Callable) -> Button:
	var button := Button.new()
	_style_action(button, text)
	button.pressed.connect(action)
	return button


func _style_action(button: Button, text: String) -> void:
	button.text = text
	button.custom_minimum_size = ACTION_BUTTON_SIZE
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 15)


func _create_item_row(item: EquipmentItem) -> HBoxContainer:
	var catalog := _inventory.catalog
	var rarity := catalog.get_rarity(item.rarity)
	var info := CardBuilder.create_column(2)
	info.name = "Info"
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(CardBuilder.create_paragraph(catalog.get_item_name(item), 17, rarity.color))
	info.add_child(
		CardBuilder.create_paragraph(
			catalog.describe_stats(item), 14, CardBuilder.DESCRIPTION_COLOR
		)
	)
	if not catalog.get_active_runes(item).is_empty():
		info.add_child(RuneTags.new(catalog.get_active_runes(item), catalog))
	if item.is_unique():
		UniqueCard.add_details(info, catalog.get_unique(item.unique_id))
	var row := CardBuilder.create_row(14)
	row.add_child(_create_rarity_icon(catalog.get_item_icon(item), rarity.color))
	row.add_child(info)
	return row


func _create_icon(icon: Texture2D) -> PanelContainer:
	var medallion := CardBuilder.create_medallion(icon)
	medallion.custom_minimum_size = ICON_SIZE
	return medallion


func _create_rarity_icon(icon: Texture2D, color: Color) -> PanelContainer:
	var medallion := _create_icon(icon)
	medallion.self_modulate = color * RARITY_SHINE
	return medallion


func _on_equip_pressed(item: EquipmentItem) -> void:
	_inventory.equip(_hero_id, item)
	_refresh()


func _on_best_pressed() -> void:
	_advisor.wear_best(_hero_id)
	_refresh()


func _on_take_off_pressed(slot: StringName) -> void:
	_inventory.unequip(_hero_id, slot)
	_refresh()


func _on_sell_pressed(item: EquipmentItem) -> void:
	_inventory.sell(item)
	_refresh()


func _on_treasures_pressed() -> void:
	_treasures.call("open", _inventory)


func _on_smithy_pressed() -> void:
	get_tree().change_scene_to_file(SMITHY_SCENE)


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(_back_scene)


func _on_hero_chosen(hero_id: StringName) -> void:
	_hero_id = hero_id
	_show_from_top()


func _on_slot_chosen(slot_id: StringName) -> void:
	_slot_filter = slot_id
	_show_from_top()


func _show_from_top() -> void:
	_item_scroll.scroll_vertical = 0
	_refresh()
