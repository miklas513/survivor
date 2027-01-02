extends Node3D

const MARKER_HEIGHT := 0.04
const LINE_WIDTH := 1.2
const PROGRESS_PARAMETER := &"progress"
const PROGRESS_PATH := "instance_shader_parameters/progress"
const DANGER_GROUP := &"danger_zones"
const LIGHT_RADIUS_META := &"light_radius"
const LONGEST_LINE_LIGHT := 6.5
const DISC_LIGHT_SHARE := 1.8
const WARNING_MATERIAL: ShaderMaterial = preload("res://assets/materials/danger.tres")
const SUMMON_MATERIAL: ShaderMaterial = preload("res://assets/materials/summon.tres")
const AURA_MATERIAL: ShaderMaterial = preload("res://assets/materials/aura_rage.tres")
const SPIKE_LIFETIME := 0.35
const SPIKE_RISE := 0.07
const SPIKE_START_SCALE := 0.6

@export var spike_mesh: Mesh = preload("res://assets/drawn/props/boss_spike.res")


func clear() -> void:
	for child in get_children():
		child.queue_free()


func add_disc(center: Vector3, radius: float, color: Color, seconds: float) -> void:
	var marker := _create_marker(Vector2.ONE * radius, color, true)
	add_child(marker)
	_fill(marker, seconds)
	marker.global_position = Vector3(center.x, MARKER_HEIGHT, center.z)


func add_summon_circle(center: Vector3, radius: float, seconds: float) -> void:
	var circle := _create_plane(Vector2.ONE * radius, SUMMON_MATERIAL, true)
	add_child(circle)
	_fill(circle, seconds)
	circle.global_position = Vector3(center.x, MARKER_HEIGHT, center.z)


func add_line(origin: Vector3, path: Vector3, color: Color, seconds: float) -> void:
	var length := path.length()
	var visual := _create_marker(Vector2(LINE_WIDTH, length) * 0.5, color, false)
	visual.position = Vector3(0.0, 0.0, length * 0.5)

	var marker := Node3D.new()
	marker.rotation.y = atan2(path.x, path.z)
	marker.add_child(visual)
	add_child(marker)
	_fill(visual, seconds)
	marker.global_position = Vector3(origin.x, MARKER_HEIGHT, origin.z)


func _create_marker(half_size: Vector2, color: Color, is_round: bool) -> MeshInstance3D:
	var marker := _create_plane(half_size, WARNING_MATERIAL, is_round)
	marker.set_instance_shader_parameter(&"color", color)
	marker.set_instance_shader_parameter(&"half_size", half_size)
	marker.set_instance_shader_parameter(&"is_round", is_round)
	return marker


func _create_plane(half_size: Vector2, material: Material, is_round: bool) -> MeshInstance3D:
	var plane := PlaneMesh.new()
	plane.size = half_size * 2.0
	var marker := MeshInstance3D.new()
	marker.mesh = plane
	marker.material_override = material
	marker.set_instance_shader_parameter(PROGRESS_PARAMETER, 0.0)
	marker.set_meta(LIGHT_RADIUS_META, _get_light_radius(half_size, is_round))
	marker.add_to_group(DANGER_GROUP)
	marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return marker


func _get_light_radius(half_size: Vector2, is_round: bool) -> float:
	if is_round:
		return half_size.x * DISC_LIGHT_SHARE
	return minf(half_size.length(), LONGEST_LINE_LIGHT)


func _fill(marker: MeshInstance3D, seconds: float) -> void:
	marker.set_instance_shader_parameter(PROGRESS_PARAMETER, 0.0)
	marker.create_tween().tween_property(marker, PROGRESS_PATH, 1.0, seconds)


func add_spike(ground_position: Vector3) -> void:
	var spike := MeshInstance3D.new()
	spike.mesh = spike_mesh
	add_child(spike)
	spike.global_position = Vector3(ground_position.x, 0.0, ground_position.z)
	spike.scale = Vector3.ONE * SPIKE_START_SCALE

	var tween := spike.create_tween()
	tween.tween_property(spike, "scale", Vector3.ONE, SPIKE_RISE)
	tween.tween_interval(SPIKE_LIFETIME - SPIKE_RISE)
	tween.tween_callback(spike.queue_free)


func create_aura(radius: float) -> MeshInstance3D:
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * radius * 2.0
	plane.material = AURA_MATERIAL
	var aura := MeshInstance3D.new()
	aura.mesh = plane
	aura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return aura
