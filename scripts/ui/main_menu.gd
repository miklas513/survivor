extends Control

const MAP_SELECT_SCENE := "res://scenes/map_select/map_select.tscn"
const HAVEN_SCENE := "res://scenes/haven/haven.tscn"
const HEROES_SCENE := "res://scenes/heroes/heroes.tscn"
const EQUIPMENT_SCENE := "res://scenes/equipment/equipment.tscn"
const PETS_SCENE := "res://scenes/pets/pets.tscn"
const QUESTS_SCENE := "res://scenes/quests/quests.tscn"
const SETTINGS_SCENE := "res://scenes/settings/settings.tscn"

@onready var _gold_label: Label = $Center/Panel/VBox/MetaBox/GoldLabel
@onready var _best_level_label: Label = $Center/Panel/VBox/MetaBox/BestLevelLabel
@onready var _play_button: Button = $Center/Panel/VBox/Buttons/PlayButton
@onready var _heroes_button: Button = $Center/Panel/VBox/Buttons/HeroesButton
@onready var _equipment_button: Button = $Center/Panel/VBox/Buttons/EquipmentButton
@onready var _pets_button: Button = $Center/Panel/VBox/Buttons/PetsButton
@onready var _new_items_badge: CountBadge = $Center/Panel/VBox/Buttons/EquipmentButton/NewItemsBadge
@onready var _upgrades_button: Button = $Center/Panel/VBox/Buttons/UpgradesButton
@onready var _quests_button: Button = $Center/Panel/VBox/Buttons/QuestsButton
@onready var _settings_button: Button = $Center/Panel/VBox/Buttons/SettingsButton


func _ready() -> void:
	get_tree().paused = false
	_play_button.pressed.connect(_open_scene.bind(MAP_SELECT_SCENE))
	_heroes_button.pressed.connect(_open_scene.bind(HEROES_SCENE))
	_equipment_button.pressed.connect(_open_scene.bind(EQUIPMENT_SCENE))
	_pets_button.pressed.connect(_open_scene.bind(PETS_SCENE))
	_upgrades_button.pressed.connect(_open_scene.bind(HAVEN_SCENE))
	_quests_button.pressed.connect(_open_scene.bind(QUESTS_SCENE))
	_settings_button.pressed.connect(_open_scene.bind(SETTINGS_SCENE))
	SaveManager.save_loaded.connect(refresh_meta)
	refresh_meta()
	_play_button.grab_focus()


func refresh_meta() -> void:
	var best := SaveManager.get_best_run()
	_gold_label.text = "Gold: %d" % SaveManager.get_gold()
	_best_level_label.text = "Bestes Level: %d" % maxi(1, int(best.get("level", 1)))
	_pets_button.text = "Haustiere (neu!)" if PetCatalog.new().has_new_pet() else "Haustiere"
	_new_items_badge.show_count(EquipmentInventory.new().get_new_items().size())


func _open_scene(scene_path: String) -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(scene_path)
