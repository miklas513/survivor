extends Control

const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const GAME_SCENE := "res://scenes/game/game.tscn"
const PLAY_BUTTON_SIZE := Vector2(250.0, 60.0)
const LOCKED_COLOR := Color(0.82, 0.5, 0.42)
const LOCKED_ICON_TINT := Color(0.4, 0.4, 0.45)

var _catalog := MapCatalog.new()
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


func _create_card(definition: MapDefinition) -> PanelContainer:
	var unlocked := _catalog.is_unlocked(definition)
	var medallion := CardBuilder.create_medallion(definition.icon)
	if not unlocked:
		medallion.modulate = LOCKED_ICON_TINT

	var row := CardBuilder.create_row(24)
	row.add_child(medallion)
	row.add_child(_create_info(definition))
	row.add_child(_create_play_button(definition))

	var card := CardBuilder.create_card(row)
	card.name = "Map_" + String(definition.id)
	return card


func _create_info(definition: MapDefinition) -> VBoxContainer:
	var info := CardBuilder.create_column(6)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(
		CardBuilder.create_colored_label(definition.display_name, 26, CardBuilder.ACCENT_COLOR)
	)
	info.add_child(
		CardBuilder.create_paragraph(definition.description, 16, CardBuilder.DESCRIPTION_COLOR)
	)
	if not _catalog.is_unlocked(definition):
		var hint := "Gesperrt: " + definition.unlock_text
		info.add_child(CardBuilder.create_paragraph(hint, 15, LOCKED_COLOR))
	return info


func _create_play_button(definition: MapDefinition) -> Button:
	var button := CardBuilder.create_button(PLAY_BUTTON_SIZE)
	button.name = "PlayButton"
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
