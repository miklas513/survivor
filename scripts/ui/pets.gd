extends Control

const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const BUTTON_SIZE := Vector2(270.0, 46.0)
const STEP_SIZE := Vector2(44.0, 8.0)
const EMPTY_STEP_COLOR := Color(0.38, 0.32, 0.26)
const REACHED_STEP_COLOR := Color(0.8, 0.58, 0.24)
const LOCKED_COLOR := Color(0.82, 0.5, 0.42)
const UNKNOWN_ICON: Texture2D = preload("res://assets/icons/unknown.svg")

var _catalog := PetCatalog.new()

@onready var _pets: VBoxContainer = $Margin/Root/Scroll/Pets
@onready var _active_label: Label = $Margin/Root/Header/ActiveLabel
@onready var _gold_label: Label = $Margin/Root/Header/GoldLabel
@onready var _back_button: Button = $Margin/Root/Header/BackButton
@onready var _message_label: Label = $Margin/Root/MessageLabel


func _ready() -> void:
	get_tree().paused = false
	_back_button.pressed.connect(_on_back_pressed)
	SaveManager.save_loaded.connect(_refresh)
	_refresh()


func get_card(id: StringName) -> Control:
	return _pets.get_node_or_null("Pet_" + String(id)) as Control


func get_card_count() -> int:
	return _pets.get_child_count()


func _refresh() -> void:
	var active := _catalog.get_active()
	_active_label.text = "Begleiter: " + (active.display_name if active != null else "—")
	_gold_label.text = "Gold: %d" % SaveManager.get_gold()
	for card in _pets.get_children():
		_pets.remove_child(card)
		card.queue_free()
	for definition in _catalog.definitions:
		_add_card(definition)


func _add_card(definition: PetDefinition) -> void:
	var row := CardBuilder.create_row(24)
	if _catalog.is_revealed(definition):
		row.add_child(CardBuilder.create_medallion(definition.icon))
		row.add_child(_create_info(definition))
		row.add_child(_create_actions(definition))
	else:
		row.add_child(CardBuilder.create_medallion(UNKNOWN_ICON))
		row.add_child(_create_unknown_info(definition))
	var card := CardBuilder.create_card(row)
	card.name = "Pet_" + String(definition.id)
	_pets.add_child(card)


func _create_unknown_info(definition: PetDefinition) -> VBoxContainer:
	var info := _create_info_column()
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_child(CardBuilder.create_colored_label("???", 24, CardBuilder.HINT_COLOR))
	info.add_child(
		CardBuilder.create_paragraph("Ziel: " + definition.unlock_text, 16, LOCKED_COLOR)
	)
	return info


func _create_info(definition: PetDefinition) -> VBoxContainer:
	var level := maxi(1, _catalog.get_level(definition))
	var heading := "%s · %s" % [definition.display_name, definition.title]
	var info := _create_info_column()
	info.add_child(CardBuilder.create_colored_label(heading, 24, CardBuilder.ACCENT_COLOR))
	info.add_child(
		CardBuilder.create_paragraph(definition.description, 15, CardBuilder.DESCRIPTION_COLOR)
	)
	info.add_child(_create_level_row(definition))
	info.add_child(_create_effect(definition, level, CardBuilder.VALUE_COLOR))
	if level < definition.get_max_level():
		info.add_child(_create_effect(definition, level + 1, CardBuilder.HINT_COLOR))
	return info


func _create_info_column() -> VBoxContainer:
	var info := CardBuilder.create_column(4)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return info


func _create_level_row(definition: PetDefinition) -> HBoxContainer:
	var row := CardBuilder.create_row(6)
	for step in definition.get_max_level():
		var reached := step < _catalog.get_level(definition)
		var color := REACHED_STEP_COLOR if reached else EMPTY_STEP_COLOR
		var bar := CardBuilder.create_step(color, STEP_SIZE)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(bar)
	return row


func _create_effect(definition: PetDefinition, level: int, color: Color) -> Label:
	var text := "Stufe %d: %s" % [level, definition.describe_effect(level)]
	return CardBuilder.create_paragraph(text, 15, color)


func _create_actions(definition: PetDefinition) -> VBoxContainer:
	var column := CardBuilder.create_column(8)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.custom_minimum_size = Vector2(BUTTON_SIZE.x, 0.0)
	if _catalog.is_owned(definition):
		column.add_child(_create_companion_button(definition))
	column.add_child(_create_buy_button(definition))
	return column


func _create_companion_button(definition: PetDefinition) -> Button:
	var button := CardBuilder.create_button(BUTTON_SIZE)
	button.name = "CompanionButton"
	if _catalog.get_active() == definition:
		button.text = "Zuhause lassen"
		button.pressed.connect(_on_send_home_pressed.bind(definition))
	else:
		button.text = "Mitnehmen"
		button.pressed.connect(_on_select_pressed.bind(definition))
	return button


func _create_buy_button(definition: PetDefinition) -> Button:
	var button := CardBuilder.create_button(BUTTON_SIZE)
	button.name = "BuyButton"
	button.text = _get_buy_text(definition)
	button.disabled = not _catalog.can_buy(definition)
	button.pressed.connect(_on_buy_pressed.bind(definition))
	return button


func _get_buy_text(definition: PetDefinition) -> String:
	if _catalog.is_maxed(definition):
		return "Höchste Stufe"
	var cost := _catalog.get_next_cost(definition)
	if not _catalog.is_owned(definition):
		return "Kaufen (%d Gold)" % cost
	return "Stufe %d (%d Gold)" % [_catalog.get_level(definition) + 1, cost]


func _on_select_pressed(definition: PetDefinition) -> void:
	if _catalog.select(definition):
		_message_label.text = "%s begleitet dich im nächsten Run." % definition.display_name
	_refresh()


func _on_send_home_pressed(definition: PetDefinition) -> void:
	_catalog.send_home()
	_message_label.text = "%s bleibt zuhause." % definition.display_name
	_refresh()


func _on_buy_pressed(definition: PetDefinition) -> void:
	var is_new := not _catalog.is_owned(definition)
	if _catalog.buy(definition):
		if is_new:
			_catalog.select(definition)
			_message_label.text = "%s begleitet dich ab jetzt." % definition.display_name
		else:
			_message_label.text = "%s ist stärker geworden." % definition.display_name
	_refresh()


func _on_back_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
