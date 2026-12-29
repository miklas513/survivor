extends Control

const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const SELECT_BUTTON_SIZE := Vector2(250.0, 50.0)
const GEAR_BUTTON_SIZE := Vector2(250.0, 42.0)
const LOCKED_COLOR := Color(0.82, 0.5, 0.42)
const UNKNOWN_ICON: Texture2D = preload("res://assets/icons/unknown.webp")
const HEROES_SCENE := "res://scenes/heroes/heroes.tscn"
const EquipmentScreen := preload("res://scripts/ui/equipment.gd")

var _catalog := CharacterCatalog.new()
var _inventory := EquipmentInventory.new()
var _select_buttons: Dictionary = {}
var _status_labels: Dictionary = {}
var _gear_labels: Dictionary = {}
var _gear_buttons: Dictionary = {}

@onready var _characters: VBoxContainer = $Margin/Root/Scroll/Characters
@onready var _selected_label: Label = $Margin/Root/Header/SelectedLabel
@onready var _gold_label: Label = $Margin/Root/Header/GoldLabel
@onready var _back_button: Button = $Margin/Root/Header/BackButton
@onready var _message_label: Label = $Margin/Root/MessageLabel


func _ready() -> void:
	get_tree().paused = false
	_back_button.pressed.connect(_on_back_pressed)
	SaveManager.save_loaded.connect(_refresh)
	_build()
	_refresh()


func get_catalog() -> CharacterCatalog:
	return _catalog


func get_select_button(id: StringName) -> Button:
	return _select_buttons.get(id) as Button


func get_status_label(id: StringName) -> Label:
	return _status_labels.get(id) as Label


func get_gear_label(id: StringName) -> Label:
	return _gear_labels.get(id) as Label


func get_gear_button(id: StringName) -> Button:
	return _gear_buttons.get(id) as Button


func get_card_count() -> int:
	return _characters.get_child_count()


func select_character(id: StringName) -> bool:
	if not _catalog.select(id):
		return false
	var definition := _catalog.get_definition(id)
	_message_label.text = "%s ausgewählt." % definition.display_name
	_refresh()
	return true


func _build() -> void:
	for child in _characters.get_children():
		child.queue_free()
	_select_buttons.clear()
	_status_labels.clear()
	_gear_labels.clear()
	_gear_buttons.clear()

	for definition in _catalog.get_definitions():
		_build_card(definition)


func _build_card(definition: CharacterDefinition) -> void:
	var row := CardBuilder.create_row(24)
	if _catalog.is_revealed(definition):
		row.add_child(CardBuilder.create_medallion(definition.icon))
		row.add_child(_create_character_info(definition))
	else:
		row.add_child(CardBuilder.create_medallion(UNKNOWN_ICON))
		row.add_child(_create_unknown_info())
	row.add_child(_create_selection_column(definition.id))

	var card := CardBuilder.create_card(row)
	card.name = "Character_" + String(definition.id)
	_characters.add_child(card)


func _create_unknown_info() -> VBoxContainer:
	var info := CardBuilder.create_column(4)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_child(CardBuilder.create_colored_label("???", 24, CardBuilder.HINT_COLOR))
	info.add_child(
		CardBuilder.create_paragraph(
			"Erfülle das Ziel, um diesen Helden zu entdecken.", 15, CardBuilder.HINT_COLOR
		)
	)
	return info


func _create_character_info(definition: CharacterDefinition) -> VBoxContainer:
	var heading := "%s · %s" % [definition.display_name, definition.title]
	var stats := _catalog.get_stat_summary(definition)
	var weapon := "Startwaffe: " + definition.start_weapon_name

	var info := CardBuilder.create_column(4)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(CardBuilder.create_colored_label(heading, 24, CardBuilder.ACCENT_COLOR))
	info.add_child(
		CardBuilder.create_paragraph(definition.description, 15, CardBuilder.DESCRIPTION_COLOR)
	)
	info.add_child(CardBuilder.create_paragraph(stats, 15, CardBuilder.VALUE_COLOR))
	if not definition.trait_text.is_empty():
		info.add_child(
			CardBuilder.create_paragraph(definition.trait_text, 15, CardBuilder.SUCCESS_COLOR)
		)
	info.add_child(CardBuilder.create_colored_label(weapon, 14, CardBuilder.HINT_COLOR))
	info.add_child(_create_gear_label(definition.id))
	return info


func _create_gear_label(id: StringName) -> Label:
	var label := CardBuilder.create_colored_label("", 14, CardBuilder.ACCENT_COLOR)
	label.name = "GearLabel"
	_gear_labels[id] = label
	return label


func _create_selection_column(id: StringName) -> VBoxContainer:
	var status_label := CardBuilder.create_label("", 14)
	status_label.name = "StatusLabel"
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status_labels[id] = status_label

	var select_button := CardBuilder.create_button(SELECT_BUTTON_SIZE)
	select_button.name = "SelectButton"
	select_button.pressed.connect(_on_select_pressed.bind(id))
	_select_buttons[id] = select_button

	var column := CardBuilder.create_column(8)
	column.custom_minimum_size = Vector2(SELECT_BUTTON_SIZE.x, 0.0)
	column.add_child(status_label)
	column.add_child(select_button)
	column.add_child(_create_gear_button(id))
	return column


func _create_gear_button(id: StringName) -> Button:
	var button := CardBuilder.create_button(GEAR_BUTTON_SIZE)
	button.name = "GearButton"
	button.text = "Ausrüstung"
	button.pressed.connect(_on_gear_pressed.bind(id))
	_gear_buttons[id] = button
	return button


func _refresh() -> void:
	_gold_label.text = "Gold: %d" % SaveManager.get_gold()
	var selected := _catalog.get_selected_definition()
	_selected_label.text = "Ausgewählt: " + (selected.display_name if selected != null else "—")

	for definition in _catalog.get_definitions():
		_refresh_gear(definition)
		var status_label := get_status_label(definition.id)
		if status_label != null:
			status_label.text = _catalog.get_status_text(definition)
			status_label.add_theme_color_override("font_color", _status_color(definition))

		var button := get_select_button(definition.id)
		if button == null:
			continue
		button.text = _catalog.get_button_text(definition)
		button.disabled = not _can_press(definition)


func _refresh_gear(definition: CharacterDefinition) -> void:
	var is_owned := _catalog.is_owned(definition)
	get_gear_button(definition.id).visible = is_owned
	var label := get_gear_label(definition.id)
	if label != null:
		label.visible = is_owned
		label.text = _inventory.describe_gear(definition.id)


func _can_press(definition: CharacterDefinition) -> bool:
	if _catalog.is_owned(definition):
		return _catalog.get_selected_id() != definition.id
	return _catalog.can_buy(definition)


func _status_color(definition: CharacterDefinition) -> Color:
	if not _catalog.is_revealed(definition):
		return LOCKED_COLOR
	if not _catalog.is_owned(definition):
		return CardBuilder.VALUE_COLOR
	if _catalog.get_selected_id() == definition.id:
		return CardBuilder.ACCENT_COLOR
	return CardBuilder.SUCCESS_COLOR


func _on_select_pressed(id: StringName) -> void:
	var definition := _catalog.get_definition(id)
	if _catalog.is_owned(definition):
		select_character(id)
		return
	if _catalog.buy(definition):
		_message_label.text = "%s gehört jetzt zu dir." % definition.display_name
	_refresh()


func _on_gear_pressed(id: StringName) -> void:
	EquipmentScreen.open_for_hero(get_tree(), id, HEROES_SCENE)


func _on_back_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
