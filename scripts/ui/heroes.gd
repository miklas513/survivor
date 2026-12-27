extends Control
## Character select screen: shows unlocks, stats and the Mage selection.

const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"

@onready var _characters: VBoxContainer = $Margin/Root/Scroll/Characters
@onready var _selected_label: Label = $Margin/Root/Header/SelectedLabel
@onready var _back_button: Button = $Margin/Root/Header/BackButton
@onready var _message_label: Label = $Margin/Root/MessageLabel

var _catalog := CharacterCatalog.new()
var _select_buttons: Dictionary = {}
var _status_labels: Dictionary = {}


func _ready() -> void:
	get_tree().paused = false
	_back_button.pressed.connect(_on_back_pressed)
	SaveManager.save_loaded.connect(_refresh)
	_catalog.refresh_unlocks()
	_build()
	_refresh()


func get_catalog() -> CharacterCatalog:
	return _catalog


func get_select_button(id: StringName) -> Button:
	return _select_buttons.get(id) as Button


func get_status_label(id: StringName) -> Label:
	return _status_labels.get(id) as Label


func get_card_count() -> int:
	return _characters.get_child_count()


func select_character(id: StringName) -> bool:
	if not _catalog.select(id):
		return false
	var definition := _catalog.get_definition(id)
	_message_label.text = "%s ausgewählt." % definition.display_name
	_refresh()
	return true


func refresh() -> void:
	_catalog.refresh_unlocks()
	_build()
	_refresh()


func _build() -> void:
	for child in _characters.get_children():
		child.queue_free()
	_select_buttons.clear()
	_status_labels.clear()

	for definition in _catalog.get_definitions():
		_build_card(definition)


func _build_card(definition: CharacterDefinition) -> void:
	var panel := PanelContainer.new()
	panel.name = "Character_" + String(definition.id)
	panel.add_theme_stylebox_override("panel", _panel_style())

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	margin.add_child(row)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 4)

	var name_label := Label.new()
	name_label.text = "%s · %s" % [definition.display_name, definition.title]
	name_label.add_theme_font_size_override("font_size", 24)
	name_label.add_theme_color_override("font_color", Color(0.91, 0.79, 0.36))
	info.add_child(name_label)

	var description_label := Label.new()
	description_label.text = definition.description
	description_label.add_theme_font_size_override("font_size", 15)
	description_label.add_theme_color_override("font_color", Color(0.66, 0.69, 0.62))
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(description_label)

	var stats_label := Label.new()
	stats_label.text = _catalog.get_stat_summary(definition)
	stats_label.add_theme_font_size_override("font_size", 15)
	stats_label.add_theme_color_override("font_color", Color(0.66, 0.83, 0.92))
	stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(stats_label)

	var weapon_label := Label.new()
	weapon_label.text = "Startwaffe: " + definition.start_weapon_name
	weapon_label.add_theme_font_size_override("font_size", 14)
	weapon_label.add_theme_color_override("font_color", Color(0.52, 0.6, 0.55))
	info.add_child(weapon_label)

	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(250, 0)
	side.add_theme_constant_override("separation", 8)

	var status_label := Label.new()
	status_label.name = "StatusLabel"
	status_label.add_theme_font_size_override("font_size", 14)
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	side.add_child(status_label)

	var select_button := Button.new()
	select_button.name = "SelectButton"
	select_button.custom_minimum_size = Vector2(250, 50)
	select_button.add_theme_font_size_override("font_size", 18)
	select_button.pressed.connect(_on_select_pressed.bind(definition.id))
	side.add_child(select_button)

	row.add_child(info)
	row.add_child(side)
	_characters.add_child(panel)

	_select_buttons[definition.id] = select_button
	_status_labels[definition.id] = status_label


func _refresh() -> void:
	var selected := _catalog.get_selected_definition()
	_selected_label.text = "Ausgewählt: " + (selected.display_name if selected != null else "—")

	for definition in _catalog.get_definitions():
		var status_label := get_status_label(definition.id)
		if status_label != null:
			status_label.text = _catalog.get_status_text(definition)
			status_label.add_theme_color_override("font_color", _status_color(definition))

		var button := get_select_button(definition.id)
		if button == null:
			continue
		button.text = _catalog.get_button_text(definition)
		button.disabled = not _catalog.can_select(definition.id) or _catalog.get_selected_id() == definition.id


func _status_color(definition: CharacterDefinition) -> Color:
	if not _catalog.is_unlocked(definition):
		return Color(0.82, 0.5, 0.42)
	if not definition.playable:
		return Color(0.66, 0.83, 0.92)
	if _catalog.get_selected_id() == definition.id:
		return Color(0.91, 0.79, 0.36)
	return Color(0.55, 0.78, 0.5)


func _on_select_pressed(id: StringName) -> void:
	if not select_character(id):
		_message_label.text = "Dieser Held ist noch nicht verfügbar."


func _on_back_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.08, 0.1, 0.97)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = Color(0.32, 0.34, 0.42)
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_right = 12
	style.corner_radius_bottom_left = 12
	return style
