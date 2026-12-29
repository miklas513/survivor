extends Control
class_name TownView

const PLACE_SCENE := preload("res://scenes/main_menu/town_place.tscn")
const PLACE_DIRECTORY := "res://data/town"

@onready var _picture: TextureRect = $Picture
@onready var _places: Control = $Places


func _ready() -> void:
	size = TownFrame.PICTURE_SIZE
	var definitions := ResourceDirectory.load_of_type(PLACE_DIRECTORY, TownPlaceDefinition)
	definitions.sort_custom(
		func(a: TownPlaceDefinition, b: TownPlaceDefinition) -> bool:
			return a.sort_order < b.sort_order
	)
	for definition: TownPlaceDefinition in definitions:
		var place: TownPlace = PLACE_SCENE.instantiate()
		_places.add_child(place)
		place.show_definition(definition, _picture.texture)


func get_places() -> Array[TownPlace]:
	var places: Array[TownPlace] = []
	places.assign(_places.get_children())
	return places


func fit_into(view_size: Vector2, insets: Vector4) -> void:
	var frame := TownFrame.fit(view_size, insets)
	scale = frame.get_scale()
	position = frame.origin
