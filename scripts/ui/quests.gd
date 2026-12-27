extends Control
## Quest overview: forest main quest chain and the three 0.1 challenges.

const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"

@onready var _main_quests: VBoxContainer = $Margin/Root/Scroll/Content/MainQuests
@onready var _challenges: VBoxContainer = $Margin/Root/Scroll/Content/Challenges
@onready var _mine_label: Label = $Margin/Root/Scroll/Content/MineLabel
@onready var _gold_label: Label = $Margin/Root/Header/GoldLabel
@onready var _back_button: Button = $Margin/Root/Header/BackButton

var _progress_labels: Dictionary = {}
var _status_labels: Dictionary = {}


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
	return _main_quests.get_child_count() + _challenges.get_child_count()


func get_progress_label(id: StringName) -> Label:
	return _progress_labels.get(id) as Label


func get_status_label(id: StringName) -> Label:
	return _status_labels.get(id) as Label


func get_mine_label() -> Label:
	return _mine_label


func _build() -> void:
	for child in _main_quests.get_children():
		child.queue_free()
	for child in _challenges.get_children():
		child.queue_free()
	_progress_labels.clear()
	_status_labels.clear()

	for definition in QuestManager.get_main_quests():
		_build_card(definition, _main_quests)
	for definition in QuestManager.get_challenges():
		_build_card(definition, _challenges)


func _build_card(definition: QuestDefinition, parent: VBoxContainer) -> void:
	var panel := PanelContainer.new()
	panel.name = "Quest_" + String(definition.id)
	panel.add_theme_stylebox_override("panel", _panel_style())

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 16)
	panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 5)
	margin.add_child(content)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 20)
	content.add_child(header)

	var title := Label.new()
	title.text = definition.title
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.91, 0.79, 0.36))
	header.add_child(title)

	var status := Label.new()
	status.name = "StatusLabel"
	status.add_theme_font_size_override("font_size", 15)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header.add_child(status)

	var description := Label.new()
	description.text = definition.description
	description.add_theme_font_size_override("font_size", 15)
	description.add_theme_color_override("font_color", Color(0.66, 0.69, 0.62))
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(description)

	var progress := Label.new()
	progress.name = "ProgressLabel"
	progress.add_theme_font_size_override("font_size", 16)
	progress.add_theme_color_override("font_color", Color(0.66, 0.83, 0.92))
	progress.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(progress)

	var reward_text := "Belohnung: %d Gold" % definition.reward_gold
	if definition.reward_gold <= 0:
		reward_text = "Keine Goldbelohnung"
	if definition.id == &"forest_boss":
		reward_text += " · Schaltet die Vergessene Mine frei"
	var reward := Label.new()
	reward.text = reward_text
	reward.add_theme_font_size_override("font_size", 14)
	reward.add_theme_color_override("font_color", Color(0.52, 0.6, 0.55))
	content.add_child(reward)

	parent.add_child(panel)
	_progress_labels[definition.id] = progress
	_status_labels[definition.id] = status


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
		return Color(0.55, 0.78, 0.5)
	if QuestManager.is_active(definition):
		return Color(0.91, 0.79, 0.36)
	return Color(0.58, 0.6, 0.58)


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
