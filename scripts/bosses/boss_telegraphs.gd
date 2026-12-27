extends Node3D

const MARKER_HEIGHT := 0.04
const LINE_WIDTH := 1.2
const TELEGRAPH_GLOW_ENERGY := 2.0
const SPIKE_COLOR := Color(0.45, 0.08, 0.06, 1.0)
const SPIKE_GLOW_COLOR := Color(0.9, 0.25, 0.1)
const SPIKE_GLOW_ENERGY := 1.2
const SPIKE_HEIGHT := 1.2
const SPIKE_BASE_RADIUS := 0.16
const SPIKE_LIFETIME := 0.35


func clear() -> void:
	for child in get_children():
		child.queue_free()


func add_disc(center: Vector3, radius: float, color: Color) -> void:
	var marker := MeshInstance3D.new()
	marker.mesh = create_disc_mesh(radius, MARKER_HEIGHT, color)
	add_child(marker)
	marker.global_position = Vector3(center.x, MARKER_HEIGHT, center.z)


func add_line(origin: Vector3, path: Vector3, color: Color) -> void:
	var length := path.length()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(LINE_WIDTH, MARKER_HEIGHT, length)
	mesh.material = _create_telegraph_material(color)

	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.position = Vector3(0.0, 0.0, length * 0.5)

	var marker := Node3D.new()
	marker.rotation.y = atan2(path.x, path.z)
	marker.add_child(visual)
	add_child(marker)
	marker.global_position = Vector3(origin.x, MARKER_HEIGHT, origin.z)


func add_spike(ground_position: Vector3) -> void:
	var spike := MeshInstance3D.new()
	spike.mesh = _create_spike_mesh()
	add_child(spike)
	spike.global_position = Vector3(ground_position.x, SPIKE_HEIGHT * 0.5, ground_position.z)

	var tween := spike.create_tween()
	tween.tween_interval(SPIKE_LIFETIME)
	tween.tween_callback(spike.queue_free)


func create_disc_mesh(radius: float, height: float, color: Color) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 32
	mesh.rings = 1
	mesh.material = _create_telegraph_material(color)
	return mesh


func _create_telegraph_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = Color(color.r, color.g, color.b)
	material.emission_energy_multiplier = TELEGRAPH_GLOW_ENERGY
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return material


func _create_spike_mesh() -> CylinderMesh:
	var material := StandardMaterial3D.new()
	material.albedo_color = SPIKE_COLOR
	material.emission_enabled = true
	material.emission = SPIKE_GLOW_COLOR
	material.emission_energy_multiplier = SPIKE_GLOW_ENERGY
	material.roughness = 0.7

	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = SPIKE_BASE_RADIUS
	mesh.height = SPIKE_HEIGHT
	mesh.radial_segments = 8
	mesh.rings = 1
	mesh.material = material
	return mesh
