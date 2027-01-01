extends Control

const CITY_SCENE := "res://scenes/city/city.tscn"
const CARD_SIZE := Vector2(440.0, 0.0)
const BUTTON_SIZE := Vector2(240.0, 52.0)
const NAME_SIZE := 24
const COUNT_SIZE := 56
const TEXT_SIZE := 17

var _army := Army.new()
var _add_buttons: Dictionary[StringName, Button] = {}
var _count_labels: Dictionary[StringName, Label] = {}

@onready var _back_button: Button = %BackButton
@onready var _size_label: Label = %SizeLabel
@onready var _troops: HBoxContainer = %Troops


func _ready() -> void:
	_back_button.pressed.connect(_on_back_pressed)
	_size_label.text = "Stufe %d · %d Soldaten" % [_army.get_level(), _army.get_size()]
	for troop in _army.troops:
		_troops.add_child(_create_card(troop))
	_refresh()
	_back_button.grab_focus()


func get_add_button(id: StringName) -> Button:
	return _add_buttons.get(id)


func get_count_text(id: StringName) -> String:
	return _count_labels[id].text


func _refresh() -> void:
	for troop in _army.troops:
		_count_labels[troop.id].text = str(_army.get_count(troop))
		_add_buttons[troop.id].disabled = not _army.can_add(troop)


func _create_card(troop: TroopDefinition) -> PanelContainer:
	var column := CardBuilder.create_column(8)
	var medallion := CardBuilder.create_medallion(troop.icon)
	medallion.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(medallion)
	column.add_child(_create_line(troop.display_name, NAME_SIZE, CardBuilder.ACCENT_COLOR))
	_count_labels[troop.id] = _create_line("", COUNT_SIZE, CardBuilder.VALUE_COLOR)
	column.add_child(_count_labels[troop.id])
	column.add_child(_create_line(_describe(troop), TEXT_SIZE, CardBuilder.VALUE_COLOR))
	column.add_child(_create_line(troop.description, TEXT_SIZE, CardBuilder.DESCRIPTION_COLOR))
	column.add_child(_create_button(troop))
	var card := CardBuilder.create_card(column)
	card.custom_minimum_size = CARD_SIZE
	return card


func _create_line(text: String, font_size: int, color: Color) -> Label:
	var line := CardBuilder.create_paragraph(text, font_size, color)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return line


func _describe(troop: TroopDefinition) -> String:
	var level := maxi(1, _army.get_level())
	return "%d Leben · %d Schaden" % [troop.get_health(level), troop.get_damage(level)]


func _create_button(troop: TroopDefinition) -> Button:
	var button := CardBuilder.create_button(BUTTON_SIZE)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.text = "Einer mehr"
	button.pressed.connect(_on_add_pressed.bind(troop))
	_add_buttons[troop.id] = button
	return button


func _on_add_pressed(troop: TroopDefinition) -> void:
	if not _army.add(troop):
		return
	AudioManager.play_sfx(&"xp_pickup")
	_refresh()
	if not _army.can_add(troop):
		_back_button.grab_focus()


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(CITY_SCENE)
