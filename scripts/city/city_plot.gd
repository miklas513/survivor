extends Control
class_name CityPlot

const PLACE_SCENE := preload("res://scenes/main_menu/town_place.tscn")
const CHANGE_SECONDS := 0.7
const PURPOSE_FONT_SIZE := 19

var building: CityBuildingDefinition
var place: TownPlace

var _look: CityLookDefinition
var _picture: TextureRect


func _init(new_building: CityBuildingDefinition) -> void:
	building = new_building
	name = String(building.id).to_pascal_case()
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func create_place() -> TownPlace:
	place = PLACE_SCENE.instantiate()
	return place


func show_state(city: City) -> void:
	var level := city.get_level(building)
	_show_look(building.get_look(level))
	place.show_definition(_describe_place(city), _look.picture, _look.area)
	place.show_notice("Ausbau" if city.can_build(building) else "")


func get_look() -> CityLookDefinition:
	return _look


func _show_look(look: CityLookDefinition) -> void:
	if look == _look:
		return
	var old := _picture
	_look = look
	_picture = TextureRect.new()
	_picture.texture = look.picture
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.position = look.area.position
	_picture.size = look.area.size
	add_child(_picture)
	if old != null:
		_replace(old)


func _replace(old: TextureRect) -> void:
	_picture.modulate.a = 0.0
	var change := create_tween()
	change.tween_property(_picture, "modulate:a", 1.0, CHANGE_SECONDS)
	change.tween_property(old, "modulate:a", 0.0, CHANGE_SECONDS)
	change.tween_callback(old.queue_free)


func _describe_place(city: City) -> TownPlaceDefinition:
	var definition := TownPlaceDefinition.new()
	definition.id = building.id
	definition.display_name = building.display_name
	definition.purpose = _describe_state(city)
	definition.purpose_font_size = PURPOSE_FONT_SIZE
	definition.tap_area = building.tap_area
	definition.sign_area = building.sign_area
	definition.highlight = _look.highlight
	definition.highlight_area = _look.highlight_area
	return definition


func _describe_state(city: City) -> String:
	var level := city.get_level(building)
	if level > 0:
		return "Stufe %d" % level
	if city.is_unlocked(building):
		return "Bauplatz"
	return "ab Flaggschiff %d" % building.needed_castle_level
