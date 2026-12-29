extends RefCounted
class_name WeaponEffects

const SECTOR_STEP_DEGREES := 12.0
const BLAST_START_SCALE := 0.15
const LIGHTNING_WIDTH := 0.16
const LIGHTNING_JITTER := 0.35
const LIGHTNING_PIECES := 4
const BLAST_MATERIAL: ShaderMaterial = preload("res://assets/materials/blast.tres")


static func blast(center: Vector3, radius: float, color: Color) -> FadingEffect:
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 16
	sphere.rings = 8
	var effect := _create(sphere, color)
	effect.position = center
	effect.scale = Vector3.ONE * radius
	effect.grow_from = BLAST_START_SCALE
	effect.look = BLAST_MATERIAL
	return effect


static func sector(inner_ratio: float, arc_degrees: float, color: Color) -> FadingEffect:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := ceili(arc_degrees / SECTOR_STEP_DEGREES)
	var start := deg_to_rad(-arc_degrees * 0.5)
	var step := deg_to_rad(arc_degrees) / float(steps)
	for index in steps:
		var from := Vector3.FORWARD.rotated(Vector3.UP, start + step * index)
		var to := Vector3.FORWARD.rotated(Vector3.UP, start + step * (index + 1))
		var inner_color := Color(1.0, 1.0, 1.0, 0.0)
		_add_quad(tool, [from * inner_ratio, from, to, to * inner_ratio], inner_color)
	return _create(tool.commit(), color)


static func lightning(points: PackedVector3Array, color: Color) -> FadingEffect:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var path := _jagged(points)
	for index in path.size() - 1:
		var from := path[index]
		var to := path[index + 1]
		var side := (to - from).cross(Vector3.UP).normalized() * LIGHTNING_WIDTH * 0.5
		_add_quad(tool, [from - side, from + side, to + side, to - side], Color.WHITE)
	return _create(tool.commit(), color)


static func _jagged(points: PackedVector3Array) -> PackedVector3Array:
	var path := PackedVector3Array([points[0]])
	for index in range(1, points.size()):
		for piece in range(1, LIGHTNING_PIECES):
			var straight := points[index - 1].lerp(points[index], float(piece) / LIGHTNING_PIECES)
			var jitter := Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0))
			path.append(straight + jitter * LIGHTNING_JITTER)
		path.append(points[index])
	return path


static func _add_quad(tool: SurfaceTool, corners: Array[Vector3], inner_color: Color) -> void:
	for corner in [0, 1, 2, 0, 2, 3]:
		tool.set_color(inner_color if corner == 0 or corner == 3 else Color.WHITE)
		tool.add_vertex(corners[corner])


static func _create(mesh: Mesh, color: Color) -> FadingEffect:
	var effect := FadingEffect.new()
	effect.mesh = mesh
	effect.color = color
	return effect
