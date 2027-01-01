extends Node

const TEST_SAVE_PATH := "user://test_town_save.cfg"
const MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const SETTINGS_SCENE := "res://scenes/settings/settings.tscn"
const OLD_DESTINATIONS: Array[String] = [
	"res://scenes/map_select/map_select.tscn",
	"res://scenes/heroes/heroes.tscn",
	"res://scenes/equipment/equipment.tscn",
	"res://scenes/pets/pets.tscn",
	"res://scenes/haven/haven.tscn",
	"res://scenes/quests/quests.tscn",
	"res://scenes/city/city.tscn",
	"res://scenes/market/market.tscn",
]
const SCREENS: Array[Vector2] = [
	Vector2(1280, 720),
	Vector2(1600, 720),
	Vector2(1680, 720),
	Vector2(960, 720),
	Vector2(1280, 960),
]
const NOTCH := Vector4(80, 0, 40, 24)
const SMALLEST_TAP_AREA := 90.0
const ENOUGH_KILLS := 1000000

var _failures: Array[String] = []
var _menu: Control


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE_PATH
	SaveManager.reset_progress()
	_menu = _open_menu()
	await get_tree().process_frame

	_check_places()
	_check_focus()
	_check_focus_by_position()
	_check_picture_parts()
	_check_feedback()
	for screen in SCREENS:
		await _check_screen(screen)
	_check_notch()
	_menu.free()
	_check_notices()
	_finish()


func _open_menu() -> Control:
	var menu: Control = (load(MENU_SCENE) as PackedScene).instantiate()
	add_child(menu)
	return menu


func _get_places(menu: Control) -> Array[TownPlace]:
	return (menu.get_node("Town") as TownView).get_places()


func _get_stops() -> Array[Control]:
	var stops: Array[Control] = []
	stops.assign(_get_places(_menu))
	stops.append(_menu.get_node("TopBar/Row/SettingsButton"))
	return stops


func _check_places() -> void:
	var destinations := {}
	for place in _get_places(_menu):
		var definition := place.definition
		_expect(ResourceLoader.exists(definition.target_scene), "%s opens a scene" % definition.id)
		_expect(place.pressed.get_connections().size() > 0, "%s is connected" % definition.id)
		var texts := place.get_node("Sign/Texts")
		_expect(
			texts.get_node("NameLabel").text == definition.display_name.to_upper(),
			"%s shows its name" % definition.id
		)
		_expect(
			texts.get_node("PurposeLabel").text == definition.purpose,
			"%s shows its purpose" % definition.id
		)
		_expect(texts.is_visible_in_tree(), "%s is always labelled" % definition.id)
		destinations[definition.target_scene] = true
	for destination in OLD_DESTINATIONS:
		_expect(destinations.has(destination), "%s is reachable" % destination)
	_expect(ResourceLoader.exists(SETTINGS_SCENE), "the settings exist")


func _check_focus() -> void:
	var stops := _get_stops()
	var first := get_viewport().gui_get_focus_owner()
	_expect(first == stops[0], "the city gate has the focus first")
	_expect(stops[0].definition.id == &"city_gate", "the city gate comes first")
	for way: String in ["focus_neighbor_right", "focus_neighbor_left"]:
		var reached := {}
		var at := first
		for step in stops.size():
			reached[at] = true
			at = at.get_node(at.get(way) as NodePath)
		for stop in stops:
			_expect(reached.has(stop), "%s reaches %s" % [way, stop.name])
	var by_tab := {}
	var next := first
	for step in stops.size():
		by_tab[next] = true
		next = next.find_next_valid_focus()
	for stop in stops:
		_expect(by_tab.has(stop), "tab reaches %s" % stop.name)


func _check_focus_by_position() -> void:
	var settings := _menu.get_node("TopBar/Row/SettingsButton")
	for place in _get_places(_menu):
		var above := place.get_node(place.focus_neighbor_top) as Control
		var below := place.get_node(place.focus_neighbor_bottom) as Control
		var middle := place.get_global_rect().get_center().y
		_expect(
			above == settings or above.get_global_rect().get_center().y < middle,
			"up from %s leads up" % place.name
		)
		_expect(
			below == place or below.get_global_rect().get_center().y > middle,
			"down from %s leads down" % place.name
		)
	var gate := _get_places(_menu)[0]
	_expect(
		(gate.get_node(gate.focus_neighbor_bottom) as TownPlace).definition.id == &"notice_board",
		"down from the city gate leads to the notice board"
	)


func _check_picture_parts() -> void:
	var picture := Rect2(Vector2.ZERO, TownFrame.PICTURE_SIZE)
	for place in _get_places(_menu):
		var definition := place.definition
		_expect(
			TownFrame.SAFE_AREA.encloses(definition.tap_area), "%s is always visible" % place.name
		)
		_expect(
			definition.highlight_area.has_point(
				definition.tap_area.get_center() - Vector2(0, definition.sign_area.size.y * 0.5)
			),
			"%s glows where it is tapped" % place.name
		)
		_expect(picture.encloses(definition.highlight_area), "%s glows inside" % place.name)
	for walker: TownWalker in _menu.get_node("Town/Walkers").walkers:
		for seconds in range(0, 400, 7):
			_expect(picture.has_point(walker.get_feet(seconds)), "walkers stay in the town")


func _check_feedback() -> void:
	for place in _get_places(_menu):
		place.grab_focus()
		_expect(place.get_glow_goal() == TownPlace.CHOSEN, "%s glows with focus" % place.name)
		_expect(place.get_node("Sign/FocusFrame").visible, "%s shows its focus frame" % place.name)
		place.release_focus()
		_expect(
			not place.get_node("Sign/FocusFrame").visible, "%s hides its focus frame" % place.name
		)


func _check_screen(screen: Vector2) -> void:
	_menu.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_menu.size = screen
	await get_tree().process_frame
	var view := Rect2(Vector2.ZERO, screen)
	var areas := {}
	for stop in _get_stops():
		areas[stop.name] = stop.get_global_rect()
		_expect(view.encloses(stop.get_global_rect()), "%s stays on %s" % [stop.name, screen])
		var smallest := minf(stop.get_global_rect().size.x, stop.get_global_rect().size.y)
		_expect(smallest >= SMALLEST_TAP_AREA, "%s is big enough on %s" % [stop.name, screen])
	for place in _get_places(_menu):
		var sign_area := (place.get_node("Sign") as Control).get_global_rect()
		_expect(
			place.get_global_rect().grow(1.0).encloses(sign_area),
			"the sign of %s can be tapped" % place.name
		)
		var texts := place.get_node("Sign/Texts") as Control
		_expect(
			texts.get_combined_minimum_size().x <= place.definition.sign_area.size.x,
			"the text of %s fits its sign" % place.name
		)
	_expect_no_overlap(areas, screen)
	var picture := (_menu.get_node("Town/Picture") as Control).get_global_rect()
	_expect(picture.grow(1.0).encloses(view), "the town fills %s" % screen)


func _expect_no_overlap(areas: Dictionary, screen: Vector2) -> void:
	var names := areas.keys()
	for first in names.size():
		for second in range(first + 1, names.size()):
			_expect(
				not (areas[names[first]] as Rect2).intersects(areas[names[second]]),
				"%s and %s stay apart on %s" % [names[first], names[second], screen]
			)


func _check_notch() -> void:
	for screen in SCREENS:
		var frame := TownFrame.fit(screen, NOTCH)
		var free := Rect2(NOTCH.x, 0, screen.x - NOTCH.x - NOTCH.z, screen.y - NOTCH.w)
		var picture := frame * Rect2(Vector2.ZERO, TownFrame.PICTURE_SIZE)
		_expect(
			picture.grow(1.0).encloses(Rect2(Vector2.ZERO, screen)),
			"the town fills %s with a notch" % screen
		)
		for place in _get_places(_menu):
			var area := frame * place.definition.tap_area
			_expect(
				free.grow(1.0).encloses(area), "%s avoids the notch on %s" % [place.name, screen]
			)


func _check_notices() -> void:
	var menu := _open_menu()
	_expect(_read_notices(menu) == {}, "nothing is new at first, got %s" % _read_notices(menu))
	menu.free()

	var catalog := EquipmentCatalog.new()
	var item := EquipmentForge.new(catalog).create(
		catalog.get_slot(&"helmet"), catalog.get_rarity(&"rare"), catalog.sets[0]
	)
	EquipmentInventory.new().add(item)
	_reveal_a_pet()
	SavedCity.stage_level(&"sawmill", 1)
	menu = _open_menu()
	var notices := _read_notices(menu)
	_expect(notices.get(&"forge") == "1 neu", "the forge counts new items")
	_expect(notices.get(&"kennel") == "neu!", "the kennel announces a new pet")
	_expect(notices.get(&"town_hall") == "abholen", "the town hall calls for full stores")
	_expect(notices.size() == 3, "no other place has a notice")
	menu.free()


func _reveal_a_pet() -> void:
	SaveManager.data["total_kills"] = ENOUGH_KILLS


func _read_notices(menu: Control) -> Dictionary:
	var notices := {}
	for place in _get_places(menu):
		if not place.get_notice().is_empty():
			notices[place.definition.id] = place.get_notice()
	return notices


func _finish() -> void:
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))
	if _failures.is_empty():
		print("TEST_TOWN OK")
	else:
		push_error("TEST_TOWN FAILED: " + ", ".join(_failures))


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
