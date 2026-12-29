extends Node3D

const MARKER_HEIGHT := 0.04
const LINE_WIDTH := 1.2
const PROGRESS_PARAMETER := &"progress"
const WARNING_MATERIAL: ShaderMaterial = preload("res://assets/materials/danger.tres")
const AURA_MATERIAL: ShaderMaterial = preload("res://assets/materials/aura_rage.tres")
const SPIKE_MESH: Mesh = preload("res://assets/models/boss_spike.res")
const SPIKE_TURN := 2.4
const SPIKE_LIFETIME := 0.35


func clear() -> void:
	for child in get_children():
		child.queue_free()


func add_disc(center: Vector3, radius: float, color: Color, seconds: float) -> void:
	var marker := _create_marker(Vector2.ONE * radius, color, true)
	add_child(marker)
	_fill(marker, seconds)
	marker.global_position = Vector3(center.x, MARKER_HEIGHT, center.z)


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
	var plane := PlaneMesh.new()
	plane.size = half_size * 2.0
	var material := WARNING_MATERIAL.duplicate() as ShaderMaterial
	material.set_shader_parameter(&"color", color)
	material.set_shader_parameter(&"half_size", half_size)
	material.set_shader_parameter(&"is_round", is_round)
	var marker := MeshInstance3D.new()
	marker.mesh = plane
	marker.material_override = material
	marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return marker


func _fill(marker: MeshInstance3D, seconds: float) -> void:
	var material := marker.material_override as ShaderMaterial
	material.set_shader_parameter(PROGRESS_PARAMETER, 0.0)
	marker.create_tween().tween_property(material, "shader_parameter/progress", 1.0, seconds)


func add_spike(ground_position: Vector3) -> void:
	var spike := MeshInstance3D.new()
	spike.mesh = SPIKE_MESH
	add_child(spike)
	spike.global_position = Vector3(ground_position.x, 0.0, ground_position.z)
	spike.rotation.y = ground_position.x * SPIKE_TURN

	var tween := spike.create_tween()
	tween.tween_interval(SPIKE_LIFETIME)
	tween.tween_callback(spike.queue_free)


func create_aura(radius: float) -> MeshInstance3D:
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * radius * 2.0
	plane.material = AURA_MATERIAL
	var aura := MeshInstance3D.new()
	aura.mesh = plane
	aura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return aura
