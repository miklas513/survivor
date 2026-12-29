extends Node

const HUD_SCENE := "res://scenes/ui/hud.tscn"
const THEME_SETTING := "gui/theme/custom"
const HAVEN_DIRECTORY := "res://data/haven"
const CHARACTER_DIRECTORY := "res://data/characters"
const MENU_SCENES: Array[String] = [
	"res://scenes/map_select/map_select.tscn",
	"res://scenes/heroes/heroes.tscn",
	"res://scenes/equipment/equipment.tscn",
	"res://scenes/pets/pets.tscn",
	"res://scenes/haven/haven.tscn",
	"res://scenes/quests/quests.tscn",
	"res://scenes/settings/settings.tscn",
]
const EQUIPMENT_SCENE := "res://scenes/equipment/equipment.tscn"
const MENU_THEME := "res://assets/menu/menu_theme.tres"
const TREASURE_ROOM := "res://assets/menu/room_boss_treasures.webp"
const DIRECTIONS: Array[Side] = [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]
const VIEW_SIZES: Array[Vector2i] = [
	Vector2i(1280, 720),
	Vector2i(1600, 720),
	Vector2i(1680, 720),
	Vector2i(1280, 960),
]
const SMALLEST_TOUCH_TARGET := Vector2(46.0, 40.0)
const READABLE_CONTRAST := 4.5
const CLEAR_HUE_DISTANCE := deg_to_rad(40.0)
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
	_check_text_on_leather()
	_check_fade()
	_fill_save()
	for scene_path in MENU_SCENES:
		for view_size in VIEW_SIZES:
			await _check_layout(scene_path, view_size)
		await _check_use(scene_path)
		_check_is_freed(scene_path)
	await _check_treasures()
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
	var menu_theme := load(MENU_THEME) as Theme
	for sheet in Parchment.SHEETS:
		var style := menu_theme.get_stylebox("panel", sheet) as BakedStyleBox
		var paper := _get_middle_color(style) * QuestNote.FADED_PAPER
		for ink: Color in [
			Parchment.INK, Parchment.FADED_INK, Parchment.RED_INK, Parchment.GREEN_INK
		]:
			var contrast := _get_contrast(paper, ink)
			_expect(contrast >= READABLE_CONTRAST, "ink on %s, got %.1f" % [sheet, contrast])


func _get_middle_color(style: BakedStyleBox) -> Color:
	var picture := style.texture.get_image()
	picture.decompress()
	var part := Rect2i(style.region) if style.region.has_area() else picture.get_used_rect()
	var middle := Rect2i(part.position + part.size / 4, part.size / 2)
	var center := picture.get_region(middle)
	center.resize(1, 1, Image.INTERPOLATE_LANCZOS)
	return center.get_pixel(0, 0)


func _get_contrast(bright: Color, dark: Color) -> float:
	var bright_level := bright.srgb_to_linear().get_luminance()
	return (bright_level + 0.05) / (dark.srgb_to_linear().get_luminance() + 0.05)


func _check_text_on_leather() -> void:
	var menu_theme := load(MENU_THEME) as Theme
	for variation: StringName in [&"CardPanel", &"UniqueCardPanel"]:
		var leather := _get_middle_color(menu_theme.get_stylebox("panel", variation))
		for color: Color in [
			CardBuilder.ACCENT_COLOR,
			CardBuilder.DESCRIPTION_COLOR,
			CardBuilder.VALUE_COLOR,
			CardBuilder.HINT_COLOR,
			CardBuilder.SUCCESS_COLOR,
			ItemComparison.WORSE_COLOR,
		]:
			var contrast := _get_contrast(color, leather)
			_expect(contrast >= READABLE_CONTRAST, "%s on %s: %.1f" % [color, variation, contrast])


func _check_fade() -> void:
	_expect(FadingScroll.get_fade(0.0) == 0.0, "a list that ends here is not faded")
	_expect(FadingScroll.get_fade(900.0) == FadingScroll.FADE_LENGTH, "a longer list fades out")


func _fill_save() -> void:
	SaveManager.add_gold(9000)
	for hero: StringName in [&"knight", &"rogue"]:
		SaveManager.unlock_character(hero)
	SaveManager.data["pets"] = {"fox": 3, "wolf": 1}
	SaveManager.set_quest_progress(&"forest_enter", 1)
	var inventory := EquipmentInventory.new()
	var catalog := inventory.catalog
	var forge := EquipmentForge.new(catalog)
	for index in 10:
		var slot := catalog.slots[index % catalog.slots.size()]
		var rarity := catalog.rarities[index % catalog.rarities.size()]
		var item := forge.create(slot, rarity, catalog.sets[index % catalog.sets.size()])
		inventory.add(item)
		if index < 5:
			inventory.equip(&"mage", item)
	for definition in catalog.uniques:
		SaveManager.discover(definition.id)


func _open(scene_path: String, view_size: Vector2i) -> SubViewport:
	var view := SubViewport.new()
	view.size = view_size
	add_child(view)
	view.add_child((load(scene_path) as PackedScene).instantiate())
	await _settle()
	return view


func _settle() -> void:
	for frame in 3:
		await get_tree().process_frame


func _check_layout(scene_path: String, view_size: Vector2i) -> void:
	var view: SubViewport = await _open(scene_path, view_size)
	_check_page(view.get_child(0), view_size, "%s at %s" % [scene_path.get_file(), view_size])
	view.free()


func _check_page(menu: Control, view_size: Vector2i, place: String) -> void:
	var screen := Rect2(Vector2.ZERO, view_size)
	for part: Control in menu.get_node("Margin/Root").get_children():
		_expect(screen.encloses(part.get_global_rect()), "%s fits, %s" % [part.name, place])
	for button: Button in menu.find_children("*", "Button", true, false):
		if button.is_visible_in_tree():
			var target := button.size
			var is_big := (
				target.x >= SMALLEST_TOUCH_TARGET.x and target.y >= SMALLEST_TOUCH_TARGET.y
			)
			_expect(is_big, "%s is easy to touch, %s" % [button.name, place])
	for label: Label in menu.find_children("*", "Label", true, false):
		if label.is_visible_in_tree():
			var area := label.get_global_rect()
			var is_inside := area.position.x >= 0.0 and area.end.x <= view_size.x
			_expect(is_inside, "'%s' is not cut off, %s" % [label.text, place])
	_check_overlaps(menu, place)


func _check_overlaps(menu: Control, place: String) -> void:
	var pieces: Array[Control] = []
	for type: String in ["Label", "BaseButton", "HSlider", "ProgressBar"]:
		for piece: Control in menu.find_children("*", type, true, false):
			if piece.is_visible_in_tree():
				pieces.append(piece)
	for index in pieces.size():
		var area := pieces[index].get_global_rect().grow(-1.0)
		for other: Control in pieces.slice(index + 1):
			if _get_scroll(pieces[index]) == _get_scroll(other):
				var is_clear := not area.intersects(other.get_global_rect().grow(-1.0))
				_expect(is_clear, "%s covers %s, %s" % [pieces[index], other, place])


func _get_scroll(piece: Node) -> Node:
	while piece != null and not piece is ScrollContainer:
		piece = piece.get_parent()
	return piece


func _check_use(scene_path: String) -> void:
	var place := scene_path.get_file()
	var view: SubViewport = await _open(scene_path, VIEW_SIZES[0])
	var menu := view.get_child(0) as Control
	var back := menu.get_node("Margin/Root/Header/BackButton") as Button
	var reached := _get_reachable(back)
	for control: Control in _get_usable(menu):
		_expect(control in reached, "a gamepad reaches %s in %s" % [control.get_path(), place])
	for scroll: ScrollContainer in menu.find_children("*", "ScrollContainer", true, false):
		if scroll.is_visible_in_tree():
			await _check_scroll(scroll, place)
	view.free()


func _get_usable(menu: Control) -> Array[Control]:
	var usable: Array[Control] = []
	for type: String in ["BaseButton", "HSlider"]:
		for control: Control in menu.find_children("*", type, true, false):
			var is_off := control is BaseButton and (control as BaseButton).disabled
			if control.is_visible_in_tree() and not is_off:
				usable.append(control)
	return usable


func _get_reachable(start: Control) -> Array[Control]:
	var reached: Array[Control] = [start]
	var index := 0
	while index < reached.size():
		for side in DIRECTIONS:
			var next := reached[index].find_valid_focus_neighbor(side)
			if next != null and next not in reached:
				reached.append(next)
		index += 1
	return reached


func _check_scroll(scroll: ScrollContainer, place: String) -> void:
	var bar := scroll.get_v_scroll_bar()
	var hidden_length := bar.max_value - bar.page
	if hidden_length < 60.0:
		return
	scroll.scroll_vertical = 0
	await _settle()
	await _drag_up(scroll)
	_expect(scroll.scroll_vertical > 0, "%s in %s scrolls by touch" % [scroll.name, place])
	var usable := _get_usable(scroll.get_child(0))
	if not usable.is_empty():
		scroll.get_viewport().gui_release_focus()
		usable[-1].grab_focus()
		await _settle()
		var is_shown := scroll.get_global_rect().grow(1.0).encloses(usable[-1].get_global_rect())
		_expect(is_shown, "%s in %s follows the gamepad" % [scroll.name, place])


func _drag_up(scroll: ScrollContainer) -> void:
	var view := scroll.get_viewport()
	var at := scroll.get_global_rect().position + scroll.size * Vector2(0.45, 0.7)
	var touch := InputEventMouseButton.new()
	touch.button_index = MOUSE_BUTTON_LEFT
	touch.position = at
	touch.pressed = true
	view.push_input(touch, true)
	for step in 6:
		var drag := InputEventMouseMotion.new()
		drag.button_mask = MOUSE_BUTTON_MASK_LEFT
		drag.relative = Vector2(0.0, -20.0)
		at += drag.relative
		drag.position = at
		view.push_input(drag, true)
		await get_tree().process_frame
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.position = at
	view.push_input(release, true)
	await get_tree().process_frame


func _check_is_freed(scene_path: String) -> void:
	var room := "res://assets/menu/room_%s.webp" % scene_path.get_file().get_basename()
	_expect(ResourceLoader.exists(room), "%s has its own room" % scene_path)
	for picture: String in [room, MENU_THEME, "res://assets/menu/board.webp"]:
		_expect(
			not ResourceLoader.has_cached(picture), "%s is freed after %s" % [picture, scene_path]
		)


func _check_treasures() -> void:
	for view_size in VIEW_SIZES:
		var view: SubViewport = await _open(EQUIPMENT_SCENE, view_size)
		var treasures := view.get_child(0).get_node("%BossTreasures") as Control
		_expect(not ResourceLoader.has_cached(TREASURE_ROOM), "the vault is not loaded in advance")
		treasures.call("open", EquipmentInventory.new())
		await _settle()
		_expect(ResourceLoader.has_cached(TREASURE_ROOM), "the vault has its own room")
		_check_page(treasures, view_size, "boss treasures at %s" % view_size)
		(treasures.get_node("%CloseButton") as Button).pressed.emit()
		_expect(not ResourceLoader.has_cached(TREASURE_ROOM), "the vault is freed when closed")
		view.free()


func _check_hud() -> void:
	var player := Node3D.new()
	player.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(player)
	var hud := (load(HUD_SCENE) as PackedScene).instantiate()
	add_child(hud)
	await get_tree().process_frame

	hud.call("_on_health_changed", 62.4, 90.0)
	var health_text := (hud.get_node("HPBox/HPBar/HPLabel") as Label).text
	_expect(health_text == "63 / 90", "the health bar shows numbers, got " + health_text)

	var fills: Array[Color] = []
	for bar_path: String in ["HPBox/HPBar", "BossBox/BossBar", "XPBar"]:
		var bar := hud.get_node(bar_path) as ProgressBar
		var fill := _get_middle_color(bar.get_theme_stylebox("fill"))
		for other in fills:
			var distance := absf(angle_difference(fill.h * TAU, other.h * TAU))
			_expect(distance >= CLEAR_HUE_DISTANCE, "%s has a colour of its own" % bar_path)
		fills.append(fill)


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
