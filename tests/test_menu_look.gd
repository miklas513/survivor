extends Node

const HUD_SCENE := preload("res://scenes/ui/hud.tscn")
const THEME_SETTING := "gui/theme/custom"
const HAVEN_DIRECTORY := "res://data/haven"
const CHARACTER_DIRECTORY := "res://data/characters"
const MENU_SCENES: Array[String] = [
	"res://scenes/haven/haven.tscn",
	"res://scenes/heroes/heroes.tscn",
	"res://scenes/quests/quests.tscn",
	"res://scenes/settings/settings.tscn",
]

var _failures: Array[String] = []


func _ready() -> void:
	var theme_path: String = ProjectSettings.get_setting(THEME_SETTING, "")
	_expect(ResourceLoader.exists(theme_path), "the project uses one shared theme")
	_check_icons(ResourceDirectory.load_of_type(HAVEN_DIRECTORY, PermanentUpgradeDefinition))
	_check_icons(ResourceDirectory.load_of_type(CHARACTER_DIRECTORY, CharacterDefinition))
	_check_menu_backgrounds()
	await _check_hud()

	if _failures.is_empty():
		print("TEST_MENU_LOOK OK")
	else:
		push_error("TEST_MENU_LOOK FAILED: " + ", ".join(_failures))


func _check_icons(definitions: Array[Resource]) -> void:
	var icons := {}
	for definition in definitions:
		_expect(definition.get("icon") is Texture2D, "%s has an icon" % definition.resource_path)
		icons[definition.get("icon")] = true
	_expect(icons.size() == definitions.size(), "all icons differ")


func _check_menu_backgrounds() -> void:
	for scene_path in MENU_SCENES:
		var menu := (load(scene_path) as PackedScene).instantiate()
		var background := menu.get_node("Background") as TextureRect
		_expect(background != null and background.texture != null, "%s has a scene" % scene_path)
		menu.free()


func _check_hud() -> void:
	var player := Node3D.new()
	player.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(player)
	var hud := HUD_SCENE.instantiate()
	add_child(hud)
	await get_tree().process_frame

	hud.call("_on_health_changed", 62.4, 90.0)
	var health_text := (hud.get_node("HPBox/HPBar/HPLabel") as Label).text
	_expect(health_text == "63 / 90", "the health bar shows numbers, got " + health_text)

	var fills := {}
	for bar_path: String in ["HPBox/HPBar", "BossBox/BossBar", "XPBar"]:
		var bar := hud.get_node(bar_path) as ProgressBar
		fills[(bar.get_theme_stylebox("fill") as StyleBoxFlat).bg_color] = true
	_expect(fills.size() == 3, "health, boss and XP bars differ in colour")


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
