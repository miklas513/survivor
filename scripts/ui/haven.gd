extends Control

const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const BUY_BUTTON_SIZE := Vector2(250.0, 52.0)
const LEVEL_BAR_SIZE := Vector2(320.0, 12.0)
const TITLE_VARIATION := &"SectionLabel"

var _catalog := PermanentUpgradeCatalog.new()
var _buy_buttons: Dictionary = {}
var _level_labels: Dictionary = {}
var _level_bars: Dictionary = {}

@onready var _buildings: VBoxContainer = $Margin/Root/Scroll/Buildings
@onready var _gold_label: Label = $Margin/Root/Header/GoldLabel
@onready var _back_button: Button = $Margin/Root/Header/BackButton
@onready var _message_label: Label = $Margin/Root/MessageLabel


func _ready() -> void:
	get_tree().paused = false
	_back_button.pressed.connect(_on_back_pressed)
	SaveManager.save_loaded.connect(_refresh)
	_build()
	_refresh()


func get_catalog() -> PermanentUpgradeCatalog:
	return _catalog


func get_buy_button(id: StringName) -> Button:
	return _buy_buttons.get(id) as Button


func get_level_label(id: StringName) -> Label:
	return _level_labels.get(id) as Label


func get_building_count() -> int:
	return _buildings.get_child_count()


func _build() -> void:
	for child in _buildings.get_children():
		child.queue_free()
	_buy_buttons.clear()
	_level_labels.clear()
	_level_bars.clear()

	var buildings: Array[StringName] = []
	for definition in _catalog.get_definitions():
		if definition.building not in buildings:
			buildings.append(definition.building)

	for building in buildings:
		_build_building(building)


func _build_building(building: StringName) -> void:
	var definitions := _definitions_for(building)
	if definitions.is_empty():
		return

	var box := CardBuilder.create_column(12)
	box.add_child(_create_title(definitions[0].building_name))
	box.add_child(HSeparator.new())
	for definition in definitions:
		box.add_child(_create_upgrade_row(definition))

	var card := CardBuilder.create_card(box)
	card.name = "Building_" + String(building)
	_buildings.add_child(card)


func _create_title(text: String) -> Label:
	var title := Label.new()
	title.text = text
	title.theme_type_variation = TITLE_VARIATION
	title.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return title


func _create_upgrade_row(definition: PermanentUpgradeDefinition) -> HBoxContainer:
	var row := CardBuilder.create_row(18)
	row.name = "Upgrade_" + String(definition.id)
	row.add_child(CardBuilder.create_medallion(definition.icon))
	row.add_child(_create_upgrade_info(definition))
	row.add_child(_create_buy_button(definition.id))
	return row


func _create_upgrade_info(definition: PermanentUpgradeDefinition) -> VBoxContainer:
	var level_label := CardBuilder.create_colored_label("", 16, CardBuilder.VALUE_COLOR)
	level_label.name = "LevelLabel"
	_level_labels[definition.id] = level_label

	var info := CardBuilder.create_column(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(CardBuilder.create_label(definition.display_name, 20))
	info.add_child(
		CardBuilder.create_paragraph(definition.description, 16, CardBuilder.DESCRIPTION_COLOR)
	)
	info.add_child(level_label)
	info.add_child(_create_level_bar(definition))
	return info


func _create_level_bar(definition: PermanentUpgradeDefinition) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = LEVEL_BAR_SIZE
	bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	bar.show_percentage = false
	bar.max_value = definition.max_level
	_level_bars[definition.id] = bar
	return bar


func _create_buy_button(id: StringName) -> Button:
	var button := CardBuilder.create_button(BUY_BUTTON_SIZE)
	button.name = "BuyButton"
	button.pressed.connect(_on_buy_pressed.bind(id))
	_buy_buttons[id] = button
	return button


func _definitions_for(building: StringName) -> Array[PermanentUpgradeDefinition]:
	var result: Array[PermanentUpgradeDefinition] = []
	for definition in _catalog.get_definitions():
		if definition.building == building:
			result.append(definition)
	return result


func _refresh() -> void:
	_gold_label.text = "Gold: %d" % SaveManager.get_gold()

	for definition in _catalog.get_definitions():
		var level_label := get_level_label(definition.id)
		if level_label != null:
			level_label.text = _level_text(definition)

		var level_bar := _level_bars.get(definition.id) as ProgressBar
		if level_bar != null:
			level_bar.value = _catalog.get_level(definition.id)

		var button := get_buy_button(definition.id)
		if button == null:
			continue
		if _catalog.is_maxed(definition.id):
			button.text = "Maximal"
			button.disabled = true
		else:
			button.text = "Kaufen (%d Gold)" % _catalog.get_cost(definition.id)
			button.disabled = not _catalog.can_buy(definition.id)


func _level_text(definition: PermanentUpgradeDefinition) -> String:
	var level := _catalog.get_level(definition.id)
	if definition.single_use:
		return "Nächster Run: +%d Level (höchstens %d)" % [level, definition.max_level]
	return "Stufe %d/%d" % [level, definition.max_level]


func _on_buy_pressed(id: StringName) -> void:
	var definition := _catalog.get_definition(id)
	if not _catalog.buy(id):
		_message_label.text = "Nicht genug Gold."
		_refresh()
		return
	_message_label.text = "%s verbessert." % definition.display_name
	_refresh()


func _on_back_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
