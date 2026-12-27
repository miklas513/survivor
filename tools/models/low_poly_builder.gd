extends RefCounted

const FULL_GLOW_ALPHA := 0.0

var _tool := SurfaceTool.new()
var _limb := Vector2.ZERO
var _bob := Vector2.ZERO
var _scale := 1.0


func _init() -> void:
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)


func bob_with_steps() -> void:
	_bob.x = 1.0


func swing_from(pivot_height: float, amplitude: float) -> void:
	_limb = Vector2(amplitude, pivot_height)


func stop_swinging() -> void:
	_limb = Vector2.ZERO


func add_box(center: Vector3, size: Vector3, color: Color, turn := Vector3.ZERO) -> void:
	add_tapered_box(center, size, 1.0, color, turn)


func add_tapered_box(
	center: Vector3, size: Vector3, top_scale: float, color: Color, turn := Vector3.ZERO
) -> void:
	var half := size * 0.5
	var bottom := _rectangle(-half.y, half.x, half.z)
	var top := _rectangle(half.y, half.x * top_scale, half.z * top_scale)
	_add_loft([bottom, top], center, color, turn)


func add_blob(center: Vector3, radii: Vector3, color: Color, sides := 8) -> void:
	var rings: Array[PackedVector3Array] = []
	for step in [-0.95, -0.55, 0.05, 0.6, 0.95]:
		var width := sqrt(1.0 - step * step)
		rings.append(_ellipse(step * radii.y, radii.x * width, radii.z * width, sides))
	_add_loft(rings, center, color, Vector3.ZERO)


func add_cone(
	center: Vector3, radius: float, height: float, color: Color, turn := Vector3.ZERO, sides := 6
) -> void:
	var base := _ellipse(-height * 0.5, radius, radius, sides)
	var tip := _ellipse(height * 0.5, 0.001, 0.001, sides)
	_add_loft([base, tip], center, color, turn)


func add_gem(center: Vector3, radius: float, height: float, color: Color, sides := 6) -> void:
	var bottom := _ellipse(-height * 0.5, 0.001, 0.001, sides)
	var girdle := _ellipse(height * 0.12, radius, radius, sides)
	var top := _ellipse(height * 0.5, 0.001, 0.001, sides)
	_add_loft([bottom, girdle, top], center, color, Vector3.ZERO)


func scale_everything(factor: float) -> void:
	_scale = factor


func flap_from(pivot_height: float, amplitude: float) -> void:
	_limb = Vector2(0.0, pivot_height)
	_bob.y = amplitude


func stop_flapping() -> void:
	_limb = Vector2.ZERO
	_bob.y = 0.0


func glowing(color: Color) -> Color:
	return Color(color, FULL_GLOW_ALPHA)


func build() -> ArrayMesh:
	_tool.index()
	return _tool.commit()


func _rectangle(height: float, half_x: float, half_z: float) -> PackedVector3Array:
	return PackedVector3Array(
		[
			Vector3(-half_x, height, -half_z),
			Vector3(half_x, height, -half_z),
			Vector3(half_x, height, half_z),
			Vector3(-half_x, height, half_z),
		]
	)


func _ellipse(height: float, radius_x: float, radius_z: float, sides: int) -> PackedVector3Array:
	var ring := PackedVector3Array()
	for side in sides:
		var angle := TAU * (side + 0.5) / sides
		ring.append(Vector3(cos(angle) * radius_x, height, sin(angle) * radius_z))
	return ring


func _add_loft(
	rings: Array[PackedVector3Array], center: Vector3, color: Color, turn_degrees: Vector3
) -> void:
	var placement := Transform3D(Basis.from_euler(turn_degrees * PI / 180.0), center)
	var placed: Array[PackedVector3Array] = []
	for ring in rings:
		placed.append(placement * ring)
	_add_cap(placed.front(), center, color)
	_add_cap(placed.back(), center, color)
	for index in placed.size() - 1:
		_add_band(placed[index], placed[index + 1], center, color)


func _add_cap(ring: PackedVector3Array, center: Vector3, color: Color) -> void:
	for corner in range(1, ring.size() - 1):
		_add_triangle(PackedVector3Array([ring[0], ring[corner], ring[corner + 1]]), center, color)


func _add_band(
	lower: PackedVector3Array, upper: PackedVector3Array, center: Vector3, color: Color
) -> void:
	for corner in lower.size():
		var next := (corner + 1) % lower.size()
		_add_triangle(PackedVector3Array([lower[corner], lower[next], upper[next]]), center, color)
		_add_triangle(PackedVector3Array([lower[corner], upper[next], upper[corner]]), center, color)


func _add_triangle(corners: PackedVector3Array, center: Vector3, color: Color) -> void:
	var normal := (corners[1] - corners[0]).cross(corners[2] - corners[0]).normalized()
	var middle := (corners[0] + corners[1] + corners[2]) / 3.0
	if normal.dot(middle - center) > 0.0:
		corners.reverse()
	else:
		normal = -normal
	for corner in corners:
		_tool.set_color(color)
		_tool.set_normal(normal)
		_tool.set_uv(_bob)
		_tool.set_uv2(Vector2(_limb.x, _limb.y * _scale))
		_tool.add_vertex(corner * _scale)
