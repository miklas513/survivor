extends Control

const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"

var _notes: Dictionary[StringName, QuestNote] = {}

@onready var _main_quests: GridContainer = %MainQuests
@onready var _side_quests: GridContainer = %SideQuests
@onready var _challenges: GridContainer = %Challenges
@onready var _mine_label: Label = %MineLabel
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
	var note: QuestNote = _notes.get(id)
	return null if note == null else note.progress_label


func get_status_label(id: StringName) -> Label:
	var note: QuestNote = _notes.get(id)
	return null if note == null else note.status_label


func get_mine_label() -> Label:
	return _mine_label


func _build() -> void:
	for list: GridContainer in [_main_quests, _side_quests, _challenges]:
		for child in list.get_children():
			child.queue_free()
	_notes.clear()

	for definition in QuestManager.get_main_quests():
		_build_card(definition, _main_quests)
	for definition in QuestManager.get_side_quests():
		_build_card(definition, _side_quests)
	for definition in QuestManager.get_challenges():
		_build_card(definition, _challenges)


func _build_card(definition: QuestDefinition, parent: GridContainer) -> void:
	var note := QuestNote.new(definition, _reward_text(definition), _notes.size())
	_notes[definition.id] = note
	parent.add_child(note)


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
		if _notes.has(definition.id):
			_notes[definition.id].show_state(definition)
	_mine_label.visible = QuestManager.is_mine_unlocked()


func _on_back_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
