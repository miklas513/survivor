extends RefCounted
class_name WeaponEffects

const FULL_CIRCLE := 360.0
const SECTOR_STEP_DEGREES := 12.0
const FILLED_CENTER_SHARE := 0.6
const BLAST_START_SCALE := 0.15
const LIGHTNING_WIDTH := 0.5
const LIGHTNING_JITTER := 0.35
const LIGHTNING_PIECES := 4
const FORK_LENGTH := 0.75
const FORK_WIDTH := 0.28
const FORK_CHANCE := 0.55
const FORK_POWER := 0.55
const BLAST_MATERIAL: ShaderMaterial = preload("res://assets/materials/blast.tres")
const SLASH_MATERIAL: ShaderMaterial = preload("res://assets/materials/slash.tres")
const WAVE_MATERIAL: ShaderMaterial = preload("res://assets/materials/wave.tres")
const LIGHTNING_MATERIAL: ShaderMaterial = preload("res://assets/materials/lightning.tres")


static func blast(center: Vector3, radius: float, color: Color) -> FadingEffect:
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 16
	sphere.rings = 8
	var effect := _create(sphere, color, BLAST_MATERIAL)
	effect.position = center
	effect.scale = Vector3.ONE * radius
	effect.grow_from = BLAST_START_SCALE
	return effect


static func sector(inner_ratio: float, arc_degrees: float, color: Color) -> FadingEffect:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := ceili(arc_degrees / SECTOR_STEP_DEGREES)
	var start := deg_to_rad(-arc_degrees * 0.5)
	var step := deg_to_rad(arc_degrees) / float(steps)
	var inner_share := FILLED_CENTER_SHARE if is_zero_approx(inner_ratio) else 0.0
	for index in steps:
		var from := Vector3.FORWARD.rotated(Vector3.UP, start + step * index)
		var to := Vector3.FORWARD.rotated(Vector3.UP, start + step * (index + 1))
		var along := Vector2(index, index + 1) / float(steps)
		_add_quad(
			tool,
			[from * inner_ratio, from, to, to * inner_ratio],
			[
				Vector2(along.x, 0.0),
				Vector2(along.x, 1.0),
				Vector2(along.y, 1.0),
				Vector2(along.y, 0.0)
			],
			[inner_share, 1.0, 1.0, inner_share]
		)
	var look := WAVE_MATERIAL if arc_degrees >= FULL_CIRCLE else SLASH_MATERIAL
	return _create(tool.commit(), color, look)


static func lightning(points: PackedVector3Array, color: Color) -> FadingEffect:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var path := _jagged(points)
	_add_bolt(tool, path, LIGHTNING_WIDTH, 1.0)
	for index in range(1, path.size() - 1):
		if randf() < FORK_CHANCE:
			var ahead := (path[index + 1] - path[index - 1]).normalized()
			_add_bolt(tool, _fork(path[index], ahead), FORK_WIDTH, FORK_POWER)
	return _create(tool.commit(), color, LIGHTNING_MATERIAL)


static func _jagged(points: PackedVector3Array) -> PackedVector3Array:
	var path := PackedVector3Array([points[0]])
	for index in range(1, points.size()):
		for piece in range(1, LIGHTNING_PIECES):
			var straight := points[index - 1].lerp(points[index], float(piece) / LIGHTNING_PIECES)
			var jitter := Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0))
			path.append(straight + jitter * LIGHTNING_JITTER)
		path.append(points[index])
	return path


static func _fork(root: Vector3, ahead: Vector3) -> PackedVector3Array:
	var turn := randf_range(0.5, 1.1) * (1.0 if randf() < 0.5 else -1.0)
	var way := ahead.rotated(Vector3.UP, turn) * FORK_LENGTH * randf_range(0.6, 1.0)
	var bend := way.rotated(Vector3.UP, -turn * 0.8)
	return PackedVector3Array([root, root + way * 0.5, root + way * 0.5 + bend * 0.5])


static func _add_bolt(
	tool: SurfaceTool, path: PackedVector3Array, width: float, power: float
) -> void:
	var walked := 0.0
	for index in path.size() - 1:
		var from := path[index]
		var to := path[index + 1]
		var side_from := _get_side(path, index) * width * 0.5
		var side_to := _get_side(path, index + 1) * width * 0.5
		var next := walked + from.distance_to(to)
		_add_quad(
			tool,
			[from - side_from, from + side_from, to + side_to, to - side_to],
			[Vector2(-1.0, walked), Vector2(1.0, walked), Vector2(1.0, next), Vector2(-1.0, next)],
			[power, power, power, power]
		)
		walked = next


static func _get_side(path: PackedVector3Array, index: int) -> Vector3:
	var before := path[maxi(index - 1, 0)]
	var after := path[mini(index + 1, path.size() - 1)]
	return (after - before).cross(Vector3.UP).normalized()


static func _add_quad(
	tool: SurfaceTool, corners: Array[Vector3], spots: Array[Vector2], shares: Array[float]
) -> void:
	for corner in [0, 1, 2, 0, 2, 3]:
		tool.set_color(Color(1.0, 1.0, 1.0, shares[corner]))
		tool.set_uv(spots[corner])
		tool.add_vertex(corners[corner])


static func _create(mesh: Mesh, color: Color, look: ShaderMaterial) -> FadingEffect:
	var effect := FadingEffect.new()
	effect.mesh = mesh
	effect.color = color
	effect.look = look
	return effect
