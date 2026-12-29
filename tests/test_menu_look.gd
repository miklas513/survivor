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
const RESTYLED_MENUS: Array[String] = [
	"res://scenes/quests/quests.tscn",
	"res://scenes/equipment/equipment.tscn",
]
const VIEW_SIZES: Array[Vector2i] = [
	Vector2i(1280, 720),
	Vector2i(1600, 720),
	Vector2i(1680, 720),
	Vector2i(1280, 960),
]
const SMALLEST_TOUCH_TARGET := Vector2(46.0, 40.0)
const READABLE_CONTRAST := 4.5
const TEST_SAVE := "user://test_menu_look.cfg"

var _failures: Array[String] = []


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset_progress()
	var theme_path: String = ProjectSettings.get_setting(THEME_SETTING, "")
	_expect(ResourceLoader.exists(theme_path), "the project uses one shared theme")
	_check_icons(ResourceDirectory.load_of_type(HAVEN_DIRECTORY, PermanentUpgradeDefinition))
	_check_icons(ResourceDirectory.load_of_type(CHARACTER_DIRECTORY, CharacterDefinition))
	_check_menu_backgrounds()
	_check_theme_stays_out_of_runs(theme_path)
	_check_menu_frame()
	_check_ink()
	for scene_path in RESTYLED_MENUS:
		for view_size in VIEW_SIZES:
			await _check_layout(scene_path, view_size)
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


func _check_theme_stays_out_of_runs(theme_path: String) -> void:
	var needed := ResourceLoader.get_dependencies(theme_path)
	_expect(needed.is_empty(), "the project theme needs no imported pictures")
	var project_theme := load(theme_path) as Theme
	for variation: StringName in [&"CardPanel", &"CompactCardPanel", &"UniqueCardPanel"]:
		var style := project_theme.get_stylebox("panel", variation)
		_expect(style is StyleBoxFlat, "%s keeps its look during a run" % variation)


func _check_menu_frame() -> void:
	var smallest := Vector4(48.0, 32.0, 48.0, 28.0)
	var notch := Vector4(60.0, 0.0, 0.0, 10.0)
	var narrow := MenuFrame.get_margins(Vector2(1280.0, 720.0), smallest, 1240.0, notch)
	_expect(narrow == Vector4(108.0, 32.0, 48.0, 38.0), "the frame keeps clear of a notch")
	var wide := MenuFrame.get_margins(Vector2(1600.0, 720.0), smallest, 1240.0, Vector4.ZERO)
	_expect(wide == Vector4(180.0, 32.0, 180.0, 28.0), "the frame is centred on wide screens")


func _check_ink() -> void:
	var menu_theme := load("res://assets/menu/menu_theme.tres") as Theme
	for sheet in Parchment.SHEETS:
		var style := menu_theme.get_stylebox("panel", sheet) as BakedStyleBox
		var picture := style.texture.get_image()
		picture.decompress()
		var middle := Rect2i(picture.get_size() / 4, picture.get_size() / 2)
		var center := picture.get_region(middle)
		center.resize(1, 1, Image.INTERPOLATE_LANCZOS)
		var paper := center.get_pixel(0, 0) * QuestNote.FADED_PAPER
		for ink: Color in [Parchment.INK, Parchment.FADED_INK, Parchment.RED_INK, Parchment.GREEN_INK]:
			var contrast := _get_contrast(paper, ink)
			_expect(contrast >= READABLE_CONTRAST, "ink on %s, got %.1f" % [sheet, contrast])


func _get_contrast(bright: Color, dark: Color) -> float:
	var bright_level := bright.srgb_to_linear().get_luminance()
	return (bright_level + 0.05) / (dark.srgb_to_linear().get_luminance() + 0.05)


func _check_layout(scene_path: String, view_size: Vector2i) -> void:
	var view := SubViewport.new()
	view.size = view_size
	add_child(view)
	var menu := (load(scene_path) as PackedScene).instantiate() as Control
	view.add_child(menu)
	for frame in 3:
		await get_tree().process_frame
	var place := "%s at %s" % [scene_path.get_file(), view_size]
	var screen := Rect2(Vector2.ZERO, view_size)
	var header := menu.get_node("Margin/Root/Header") as Control
	_expect(screen.encloses(header.get_global_rect()), "the header fits, " + place)
	for button: Button in menu.find_children("*", "Button", true, false):
		if button.is_visible_in_tree():
			var target := button.size
			var is_big := target.x >= SMALLEST_TOUCH_TARGET.x and target.y >= SMALLEST_TOUCH_TARGET.y
			_expect(is_big, "%s is easy to touch, %s" % [button.name, place])
	for label: Label in menu.find_children("*", "Label", true, false):
		if label.is_visible_in_tree():
			var area := label.get_global_rect()
			var is_inside := area.position.x >= 0.0 and area.end.x <= view_size.x
			_expect(is_inside, "'%s' is not cut off, %s" % [label.text, place])
	view.free()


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
