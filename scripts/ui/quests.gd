extends Control

const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const WAITING_COLOR := Color(0.58, 0.6, 0.58)

var _progress_labels: Dictionary = {}
var _status_labels: Dictionary = {}

@onready var _main_quests: VBoxContainer = $Margin/Root/Scroll/Content/MainQuests
@onready var _side_quests: VBoxContainer = $Margin/Root/Scroll/Content/SideQuests
@onready var _challenges: VBoxContainer = $Margin/Root/Scroll/Content/Challenges
@onready var _mine_label: Label = $Margin/Root/Scroll/Content/MineLabel
@onready var _gold_label: Label = $Margin/Root/Header/GoldLabel
@onready var _back_button: Button = $Margin/Root/Header/BackButton


func _ready() -> void:
	get_tree().paused = false
	_back_button.pressed.connect(_on_back_pressed)
	QuestManager.quests_changed.connect(_refresh)
	SaveManager.save_loaded.connect(refresh)
	_build()
	_refresh()


func refresh() -> void:
	_build()
	_refresh()


func get_quest_card_count() -> int:
	return (
		_main_quests.get_child_count()
		+ _side_quests.get_child_count()
		+ _challenges.get_child_count()
	)


func get_progress_label(id: StringName) -> Label:
	return _progress_labels.get(id) as Label


func get_status_label(id: StringName) -> Label:
	return _status_labels.get(id) as Label


func get_mine_label() -> Label:
	return _mine_label


func _build() -> void:
	for list: VBoxContainer in [_main_quests, _side_quests, _challenges]:
		for child in list.get_children():
			child.queue_free()
	_progress_labels.clear()
	_status_labels.clear()

	for definition in QuestManager.get_main_quests():
		_build_card(definition, _main_quests)
	for definition in QuestManager.get_side_quests():
		_build_card(definition, _side_quests)
	for definition in QuestManager.get_challenges():
		_build_card(definition, _challenges)


func _build_card(definition: QuestDefinition, parent: VBoxContainer) -> void:
	var progress := CardBuilder.create_paragraph("", 16, CardBuilder.VALUE_COLOR)
	progress.name = "ProgressLabel"
	_progress_labels[definition.id] = progress

	var content := CardBuilder.create_column(5)
	content.add_child(_create_card_header(definition))
	content.add_child(
		CardBuilder.create_paragraph(definition.description, 15, CardBuilder.DESCRIPTION_COLOR)
	)
	content.add_child(progress)
	content.add_child(
		CardBuilder.create_colored_label(_reward_text(definition), 14, CardBuilder.HINT_COLOR)
	)

	var card := CardBuilder.create_card(content)
	card.name = "Quest_" + String(definition.id)
	parent.add_child(card)


func _create_card_header(definition: QuestDefinition) -> HBoxContainer:
	var title := CardBuilder.create_colored_label(definition.title, 22, CardBuilder.ACCENT_COLOR)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var status := CardBuilder.create_label("", 15)
	status.name = "StatusLabel"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status_labels[definition.id] = status

	var header := CardBuilder.create_row(20)
	header.add_child(title)
	header.add_child(status)
	return header


func _reward_text(definition: QuestDefinition) -> String:
	var text := "Keine Goldbelohnung"
	if definition.reward_gold > 0:
		text = "Belohnung: %d Gold" % definition.reward_gold
	if not definition.unlocked_map_name.is_empty():
		text += " · Neue Karte: %s" % definition.unlocked_map_name
	return text


func _refresh() -> void:
	_gold_label.text = "Gold: %d" % SaveManager.get_gold()
	for definition in QuestManager.get_definitions():
		var progress := get_progress_label(definition.id)
		if progress != null:
			progress.text = QuestManager.get_progress_text(definition)

		var status := get_status_label(definition.id)
		if status != null:
			status.text = QuestManager.get_status_text(definition)
			status.add_theme_color_override("font_color", _status_color(definition))

	_mine_label.visible = QuestManager.is_mine_unlocked()


func _status_color(definition: QuestDefinition) -> Color:
	if QuestManager.is_completed(definition):
		return CardBuilder.SUCCESS_COLOR
	if QuestManager.is_active(definition):
		return CardBuilder.ACCENT_COLOR
	return WAITING_COLOR


func _on_back_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
