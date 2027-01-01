extends Control
class_name CityView

signal building_chosen(building: CityBuildingDefinition)

var _plots: Array[CityPlot] = []

@onready var _pictures: Control = $Pictures
@onready var _places: Control = $Places
@onready var _smoke: TownSmoke = $Smoke


func _ready() -> void:
	size = TownFrame.PICTURE_SIZE


func open(city: City) -> void:
	var from_back_to_front := city.buildings.duplicate()
	from_back_to_front.sort_custom(
		func(a: CityBuildingDefinition, b: CityBuildingDefinition) -> bool:
			return a.sign_area.position.y < b.sign_area.position.y
	)
	for building: CityBuildingDefinition in from_back_to_front:
		var plot := CityPlot.new(building)
		_plots.append(plot)
		_pictures.add_child(plot)
		_places.add_child(plot.create_place())
		plot.place.pressed.connect(building_chosen.emit.bind(building))
	show_state(city)


func show_state(city: City) -> void:
	var chimneys := PackedVector3Array()
	for plot in _plots:
		plot.show_state(city)
		chimneys.append_array(plot.get_look().smoke)
	_smoke.chimneys = chimneys
	_smoke.queue_redraw()


func get_plot(id: StringName) -> CityPlot:
	for plot in _plots:
		if plot.building.id == id:
			return plot
	return null


func fit_into(view_size: Vector2, insets: Vector4) -> void:
	var frame := TownFrame.fit(view_size, insets)
	scale = frame.get_scale()
	position = frame.origin
