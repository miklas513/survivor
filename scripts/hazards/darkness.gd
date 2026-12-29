extends CanvasLayer

const GOAL_GROUP := &"goal_beacons"
const LIGHT_GROUP := &"light_sources"
const HERO_LIGHT_RADIUS := 7.0
const DANGER_GROUP := &"danger_zones"
const LIGHT_RADIUS := &"light_radius"
const MAX_LIGHTS := 20
const VISIBLE_DISTANCE := 32.0
const LIGHT_HEIGHT := Vector3(0.0, 0.8, 0.0)

@onready var _shade: ColorRect = $Shade


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	var hero := get_tree().get_first_node_in_group("player") as Node3D
	if camera == null or hero == null:
		return
	var lights: Array[Vector3] = [_on_screen(camera, hero.global_position, HERO_LIGHT_RADIUS)]
	for zone: Node3D in get_tree().get_nodes_in_group(DANGER_GROUP):
		if lights.size() < MAX_LIGHTS:
			lights.append(_on_screen(camera, zone.global_position, zone.get_meta(LIGHT_RADIUS)))
	for source: Node3D in _get_sources():
		if lights.size() == MAX_LIGHTS:
			break
		if source.global_position.distance_to(hero.global_position) < VISIBLE_DISTANCE:
			lights.append(_on_screen(camera, source.global_position, source.get(LIGHT_RADIUS)))
	_shade.material.set("shader_parameter/light_count", lights.size())
	lights.resize(MAX_LIGHTS)
	_shade.material.set("shader_parameter/lights", PackedVector3Array(lights))
	_shade.material.set("shader_parameter/screen_size", _shade.size)


func _get_sources() -> Array[Node]:
	var goals := get_tree().get_nodes_in_group(GOAL_GROUP)
	return goals + get_tree().get_nodes_in_group(LIGHT_GROUP)


func get_light_count() -> int:
	return _shade.material.get("shader_parameter/light_count")


func _on_screen(camera: Camera3D, place: Vector3, radius: float) -> Vector3:
	var center := camera.unproject_position(place + LIGHT_HEIGHT)
	var edge := camera.unproject_position(place + LIGHT_HEIGHT + camera.global_basis.x * radius)
	return Vector3(center.x, center.y, center.distance_to(edge))
