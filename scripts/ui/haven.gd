extends Control
## Haven meta screen: spend gold on permanent upgrades that apply to every run.

const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"

@onready var _buildings: VBoxContainer = $Margin/Root/Scroll/Buildings
@onready var _gold_label: Label = $Margin/Root/Header/GoldLabel
@onready var _back_button: Button = $Margin/Root/Header/BackButton
@onready var _message_label: Label = $Margin/Root/MessageLabel

var _catalog := PermanentUpgradeCatalog.new()
var _buy_buttons: Dictionary = {}
var _level_labels: Dictionary = {}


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

	var panel := PanelContainer.new()
	panel.name = "Building_" + String(building)
	panel.add_theme_stylebox_override("panel", _panel_style())

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	margin.add_child(box)

	var title := Label.new()
	title.text = definitions[0].building_name
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.91, 0.79, 0.36))
	box.add_child(title)
	box.add_child(HSeparator.new())

	for definition in definitions:
		_build_upgrade(box, definition)

	_buildings.add_child(panel)


func _build_upgrade(parent: VBoxContainer, definition: PermanentUpgradeDefinition) -> void:
	var row := HBoxContainer.new()
	row.name = "Upgrade_" + String(definition.id)
	row.add_theme_constant_override("separation", 18)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 2)

	var name_label := Label.new()
	name_label.text = definition.display_name
	name_label.add_theme_font_size_override("font_size", 20)
	info.add_child(name_label)

	var description_label := Label.new()
	description_label.text = definition.description
	description_label.add_theme_font_size_override("font_size", 14)
	description_label.add_theme_color_override("font_color", Color(0.66, 0.69, 0.62))
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(description_label)

	var level_label := Label.new()
	level_label.name = "LevelLabel"
	level_label.add_theme_font_size_override("font_size", 16)
	level_label.add_theme_color_override("font_color", Color(0.66, 0.83, 0.92))
	info.add_child(level_label)

	var buy_button := Button.new()
	buy_button.name = "BuyButton"
	buy_button.custom_minimum_size = Vector2(250, 52)
	buy_button.add_theme_font_size_override("font_size", 18)
	buy_button.pressed.connect(_on_buy_pressed.bind(definition.id))

	row.add_child(info)
	row.add_child(buy_button)
	parent.add_child(row)

	_buy_buttons[definition.id] = buy_button
	_level_labels[definition.id] = level_label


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
			level_label.text = "Stufe %d/%d" % [
				_catalog.get_level(definition.id), definition.max_level,
			]

		var button := get_buy_button(definition.id)
		if button == null:
			continue
		if _catalog.is_maxed(definition.id):
			button.text = "Maximal"
			button.disabled = true
		else:
			button.text = "Kaufen (%d Gold)" % _catalog.get_cost(definition.id)
			button.disabled = not _catalog.can_buy(definition.id)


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


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.09, 0.08, 0.97)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = Color(0.42, 0.36, 0.2)
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_right = 12
	style.corner_radius_bottom_left = 12
	return style
