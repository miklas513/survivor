extends Control

const SETTINGS_SCENE := "res://scenes/settings/settings.tscn"
const FIRST_PLACE := 0

var _notices := {
	&"new_items": _describe_new_items,
	&"new_pet": _describe_new_pet,
	&"city_goods": _describe_city_goods,
}

@onready var _town: TownView = $Town
@onready var _top_bar: MarginContainer = $TopBar
@onready var _gold_label: Label = $TopBar/Row/GoldLabel
@onready var _best_level_label: Label = $TopBar/Row/BestLevelLabel
@onready var _settings_button: Button = $TopBar/Row/SettingsButton


func _ready() -> void:
	get_tree().paused = false
	for place in _town.get_places():
		place.pressed.connect(_open_scene.bind(place.definition.target_scene))
	_settings_button.pressed.connect(_open_scene.bind(SETTINGS_SCENE))
	SaveManager.save_loaded.connect(refresh_meta)
	resized.connect(_arrange)
	_arrange()
	_link_focus()
	refresh_meta()
	_town.get_places()[FIRST_PLACE].grab_focus()


func refresh_meta() -> void:
	var best := SaveManager.get_best_run()
	_gold_label.text = "Gold: %d" % SaveManager.get_gold()
	_best_level_label.text = "Bestes Level: %d" % maxi(1, int(best.get("level", 1)))
	for place in _town.get_places():
		if _notices.has(place.definition.notice):
			place.show_notice(_notices[place.definition.notice].call())


func _describe_new_items() -> String:
	var count := EquipmentInventory.new().get_new_items().size()
	return "%d neu" % count if count > 0 else ""


func _describe_new_pet() -> String:
	return "neu!" if PetCatalog.new().has_new_pet() else ""


func _describe_city_goods() -> String:
	return "abholen" if City.new().is_worth_collecting() else ""


func _arrange() -> void:
	var insets := SafeArea.get_insets(size)
	_town.fit_into(size, insets)
	_top_bar.offset_left = insets.x
	_top_bar.offset_top = insets.y
	_top_bar.offset_right = -insets.z


func _link_focus() -> void:
	var stops: Array[Control] = []
	stops.assign(_town.get_places())
	stops.sort_custom(_is_further_left)
	stops.append(_settings_button)
	for index in stops.size():
		var following := stops[(index + 1) % stops.size()]
		stops[index].focus_neighbor_right = stops[index].get_path_to(following)
		following.focus_neighbor_left = following.get_path_to(stops[index])
	for place in _town.get_places():
		var above := _find_next_place(place, -1.0)
		var below := _find_next_place(place, 1.0)
		place.focus_neighbor_top = place.get_path_to(above if above != null else _settings_button)
		place.focus_neighbor_bottom = place.get_path_to(below if below != null else place)


func _is_further_left(a: Control, b: Control) -> bool:
	var from := a.get_rect().get_center()
	var to := b.get_rect().get_center()
	return from.y < to.y if is_equal_approx(from.x, to.x) else from.x < to.x


func _find_next_place(from: TownPlace, direction: float) -> TownPlace:
	var nearest: TownPlace = null
	var shortest := INF
	for place in _town.get_places():
		var way := place.get_rect().get_center() - from.get_rect().get_center()
		var climb := way.y * direction
		if climb > absf(way.x) and way.length() < shortest:
			nearest = place
			shortest = way.length()
	return nearest


func _open_scene(scene_path: String) -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(scene_path)
