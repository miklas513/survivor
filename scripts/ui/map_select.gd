extends Control

const PRESSED_LIGHTENING := 0.6
const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const GAME_SCENE := "res://scenes/game/game.tscn"
const PLAY_BUTTON_SIZE := Vector2(250.0, 60.0)
const DIFFICULTY_BUTTON_SIZE := Vector2(130.0, 40.0)
const LOCKED_TINT := Color(0.42, 0.42, 0.52)
const PLAY_VARIATION := &"PrimaryButton"
const SHOWN_MATERIALS := 3

var _catalog := MapCatalog.new()
var _difficulties := DifficultyCatalog.new()
var _materials := MaterialCatalog.new()
var _chosen_difficulties: Dictionary[StringName, DifficultyDefinition] = {}
var _play_buttons: Dictionary[StringName, Button] = {}

@onready var _maps: VBoxContainer = $Margin/Root/Scroll/Maps
@onready var _back_button: Button = $Margin/Root/Header/BackButton


func _ready() -> void:
	get_tree().paused = false
	_back_button.pressed.connect(_open_scene.bind(MAIN_MENU_SCENE))
	for definition in _catalog.definitions:
		_maps.add_child(_create_card(definition))
	_play_buttons[_catalog.definitions[0].id].grab_focus()


func get_play_button(id: StringName) -> Button:
	return _play_buttons.get(id)


func choose(definition: MapDefinition) -> void:
	RunManager.map = definition
	RunManager.difficulty = _chosen_difficulties[definition.id]


func choose_difficulty(definition: MapDefinition, difficulty: DifficultyDefinition) -> void:
	_chosen_difficulties[definition.id] = difficulty


func _create_card(definition: MapDefinition) -> PanelContainer:
	choose_difficulty(definition, _difficulties.definitions[0])
	var unlocked := _catalog.is_unlocked(definition)
	var medallion := CardBuilder.create_medallion(definition.icon)
	if not unlocked:
		medallion.modulate = LOCKED_TINT

	var row := CardBuilder.create_row(24)
	row.add_child(medallion)
	row.add_child(_create_info(definition))
	row.add_child(_create_play_button(definition))

	var card := CardBuilder.create_card(row)
	card.name = "Map_" + String(definition.id)
	card.theme_type_variation = Parchment.get_sheet(_maps.get_child_count())
	if not unlocked:
		card.self_modulate = QuestNote.FADED_PAPER
	return card


func _create_info(definition: MapDefinition) -> VBoxContainer:
	var info := CardBuilder.create_column(6)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(CardBuilder.create_colored_label(definition.display_name, 26, Parchment.RED_INK))
	info.add_child(CardBuilder.create_paragraph(definition.description, 16, Parchment.INK))
	info.add_child(
		CardBuilder.create_paragraph(_describe_loot(definition), 15, Parchment.GREEN_INK)
	)
	if not _catalog.is_unlocked(definition):
		var hint := "Gesperrt: " + definition.unlock_text
		info.add_child(CardBuilder.create_paragraph(hint, 15, Parchment.RED_INK))
		return info
	info.add_child(_create_difficulty_row(definition))
	var record := SaveManager.get_endless_record(definition.id)
	if record > 0:
		var text := "Rekord im Endlosmodus: " + TimeFormat.minutes_and_seconds(record)
		info.add_child(CardBuilder.create_paragraph(text, 15, Parchment.GREEN_INK))
	return info


func _describe_loot(definition: MapDefinition) -> String:
	var ids := definition.material_weights.keys()
	ids.sort_custom(
		func(a: StringName, b: StringName) -> bool:
			return definition.material_weights[a] > definition.material_weights[b]
	)
	var names := ids.slice(0, SHOWN_MATERIALS).map(
		func(id: StringName) -> String: return _materials.get_definition(id).display_name
	)
	return "Häufiges Material: " + ", ".join(names)


func _create_difficulty_row(definition: MapDefinition) -> HBoxContainer:
	var row := CardBuilder.create_row(8)
	row.name = "Difficulties"
	var group := ButtonGroup.new()
	for difficulty in _difficulties.definitions:
		var button := CardBuilder.create_button(DIFFICULTY_BUTTON_SIZE)
		button.text = difficulty.display_name
		button.tooltip_text = difficulty.description
		button.toggle_mode = true
		button.button_group = group
		button.button_pressed = difficulty.rank == 0
		button.disabled = not _difficulties.is_unlocked(difficulty, definition)
		button.add_theme_font_size_override("font_size", 16)
		button.add_theme_color_override(
			"font_pressed_color", difficulty.color.lightened(PRESSED_LIGHTENING)
		)
		button.pressed.connect(choose_difficulty.bind(definition, difficulty))
		row.add_child(button)
	return row


func _create_play_button(definition: MapDefinition) -> Button:
	var button := CardBuilder.create_button(PLAY_BUTTON_SIZE)
	button.name = "PlayButton"
	button.theme_type_variation = PLAY_VARIATION
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.disabled = not _catalog.is_unlocked(definition)
	button.text = "Gesperrt" if button.disabled else "Betreten"
	button.pressed.connect(_on_play_pressed.bind(definition))
	_play_buttons[definition.id] = button
	return button


func _on_play_pressed(definition: MapDefinition) -> void:
	choose(definition)
	_open_scene(GAME_SCENE)


func _open_scene(scene_path: String) -> void:
	get_tree().change_scene_to_file(scene_path)
