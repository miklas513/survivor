extends RefCounted

const CORNER_SIGNS: Array[Vector3] = [
	Vector3(-1, -1, -1),
	Vector3(1, -1, -1),
	Vector3(1, 1, -1),
	Vector3(-1, 1, -1),
	Vector3(-1, -1, 1),
	Vector3(1, -1, 1),
	Vector3(1, 1, 1),
	Vector3(-1, 1, 1),
]
const LUMP_STEPS := 8

var _random := RandomNumberGenerator.new()


func create_block(seed_value: int, chamfer: float, jitter: float) -> ArrayMesh:
	_random.seed = seed_value
	var tool := _begin()
	var corners: Array[Array] = []
	for corner_sign in CORNER_SIGNS:
		var corner := corner_sign * 0.5 + _shake(jitter)
		var points: Array[Vector3] = []
		for axis in 3:
			var inset := corner - corner_sign * chamfer
			inset[axis] = corner[axis]
			points.append(inset)
		corners.append(points)
	_add_faces(tool, corners)
	for first in CORNER_SIGNS.size():
		_add_convex(tool, corners[first])
		for second in range(first + 1, CORNER_SIGNS.size()):
			_add_edge(tool, corners, first, second)
	return tool.commit()


func create_lump(seed_value: int, squareness: float, roughness: float) -> ArrayMesh:
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = 1.1
	var tool := _begin()
	for ring in LUMP_STEPS:
		for side in LUMP_STEPS * 2:
			for corner: Vector2i in _quad_corners(ring, side):
				var up := PI * float(corner.x) / LUMP_STEPS
				var around := -TAU * float(corner.y % (LUMP_STEPS * 2)) / (LUMP_STEPS * 2)
				var ball := Vector3(sin(up) * cos(around), cos(up), sin(up) * sin(around))
				var length := pow(
					(
						pow(absf(ball.x), squareness)
						+ pow(absf(ball.y), squareness)
						+ pow(absf(ball.z), squareness)
					),
					-1.0 / squareness
				)
				tool.set_smooth_group(0)
				tool.add_vertex(ball * length * 0.5 * (1.0 + noise.get_noise_3dv(ball) * roughness))
	tool.generate_normals()
	return tool.commit()


func create_lathe(profile: PackedVector2Array, sides: int) -> ArrayMesh:
	var tool := _begin()
	for ring in profile.size() - 1:
		for side in sides:
			for corner: Vector2i in _quad_corners(ring, side):
				var around := TAU * float(corner.y % sides) / sides
				var point := profile[corner.x]
				tool.set_smooth_group(ring if _is_sharp(profile, ring) else 100)
				tool.add_vertex(Vector3(point.x * cos(around), point.y, point.x * sin(around)))
	tool.generate_normals()
	return tool.commit()


func create_plate(outline: PackedVector2Array) -> ArrayMesh:
	var tool := _begin()
	tool.set_normal(Vector3.BACK)
	for index in Geometry2D.triangulate_polygon(outline):
		var point := outline[index]
		tool.add_vertex(Vector3(point.x, point.y, 0.0))
	return tool.commit()


func create_grid(
	columns: int, rows: int, shape: Callable, paint := Callable()
) -> ArrayMesh:
	var tool := _begin()
	for row in rows:
		for column in columns:
			for corner: Vector2i in _quad_corners(row, column):
				var point: Vector3 = shape.call(float(corner.y) / columns, float(corner.x) / rows)
				tool.set_smooth_group(0)
				tool.set_color(Color.WHITE if paint.is_null() else paint.call(point))
				tool.add_vertex(point)
	tool.index()
	tool.generate_normals()
	return tool.commit()


func _begin() -> SurfaceTool:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	return tool


func _quad_corners(row: int, column: int) -> Array[Vector2i]:
	return [
		Vector2i(row, column),
		Vector2i(row, column + 1),
		Vector2i(row + 1, column + 1),
		Vector2i(row, column),
		Vector2i(row + 1, column + 1),
		Vector2i(row + 1, column),
	]


func _is_sharp(profile: PackedVector2Array, ring: int) -> bool:
	return absf((profile[ring + 1] - profile[ring]).normalized().y) < 0.3


func _shake(amount: float) -> Vector3:
	return (
		Vector3(
			_random.randf_range(-1.0, 1.0),
			_random.randf_range(-1.0, 1.0),
			_random.randf_range(-1.0, 1.0)
		)
		* amount
	)


func _add_faces(tool: SurfaceTool, corners: Array[Array]) -> void:
	for axis in 3:
		for side: float in [-1.0, 1.0]:
			var points: Array[Vector3] = []
			for index in CORNER_SIGNS.size():
				if CORNER_SIGNS[index][axis] == side:
					points.append(corners[index][axis])
			_add_convex(tool, points)


func _add_edge(tool: SurfaceTool, corners: Array[Array], first: int, second: int) -> void:
	var shared: Array[int] = []
	for axis in 3:
		if CORNER_SIGNS[first][axis] == CORNER_SIGNS[second][axis]:
			shared.append(axis)
	if shared.size() != 2:
		return
	_add_convex(
		tool,
		[
			corners[first][shared[0]],
			corners[first][shared[1]],
			corners[second][shared[0]],
			corners[second][shared[1]],
		]
	)


func _add_convex(tool: SurfaceTool, points: Array) -> void:
	var middle := Vector3.ZERO
	for point: Vector3 in points:
		middle += point / points.size()
	var normal: Vector3 = (points[1] - points[0]).cross(points[2] - points[0]).normalized()
	if normal.dot(middle) < 0.0:
		normal = -normal
	var side: Vector3 = (points[0] - middle).normalized()
	var other := normal.cross(side)
	var sorted := points.duplicate()
	sorted.sort_custom(
		func(a: Vector3, b: Vector3) -> bool:
			var first := atan2((a - middle).dot(other), (a - middle).dot(side))
			var second := atan2((b - middle).dot(other), (b - middle).dot(side))
			return first > second
	)
	tool.set_normal(normal)
	for index in range(1, sorted.size() - 1):
		tool.add_vertex(sorted[0])
		tool.add_vertex(sorted[index])
		tool.add_vertex(sorted[index + 1])
