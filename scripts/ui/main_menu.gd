extends Control

const GAME_SCENE := "res://scenes/game/game.tscn"
const HAVEN_SCENE := "res://scenes/haven/haven.tscn"
const HEROES_SCENE := "res://scenes/heroes/heroes.tscn"
const QUESTS_SCENE := "res://scenes/quests/quests.tscn"
const SETTINGS_SCENE := "res://scenes/settings/settings.tscn"

@onready var _gold_label: Label = $Center/Panel/VBox/MetaBox/GoldLabel
@onready var _best_level_label: Label = $Center/Panel/VBox/MetaBox/BestLevelLabel
@onready var _play_button: Button = $Center/Panel/VBox/Buttons/PlayButton
@onready var _heroes_button: Button = $Center/Panel/VBox/Buttons/HeroesButton
@onready var _upgrades_button: Button = $Center/Panel/VBox/Buttons/UpgradesButton
@onready var _quests_button: Button = $Center/Panel/VBox/Buttons/QuestsButton
@onready var _settings_button: Button = $Center/Panel/VBox/Buttons/SettingsButton


func _ready() -> void:
	get_tree().paused = false
	_play_button.pressed.connect(_on_play_pressed)
	_heroes_button.pressed.connect(_on_heroes_pressed)
	_upgrades_button.pressed.connect(_on_upgrades_pressed)
	_quests_button.pressed.connect(_on_quests_pressed)
	_settings_button.pressed.connect(_on_settings_pressed)
	SaveManager.save_loaded.connect(refresh_meta)
	refresh_meta()
	_play_button.grab_focus()


func refresh_meta() -> void:
	var best := SaveManager.get_best_run()
	_gold_label.text = "Gold: %d" % SaveManager.get_gold()
	_best_level_label.text = "Bestes Level: %d" % maxi(1, int(best.get("level", 1)))


func _on_play_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(GAME_SCENE)


func _on_heroes_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(HEROES_SCENE)


func _on_upgrades_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(HAVEN_SCENE)


func _on_quests_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(QUESTS_SCENE)


func _on_settings_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(SETTINGS_SCENE)
