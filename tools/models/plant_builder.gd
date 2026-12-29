extends RefCounted

enum Cell { SPRUCE, FERN, LEAVES, GRASS, BRAMBLE, BARK, DRY_GRASS, CAP, STONE, BERRY, STEM }

const RECTS := {
	Cell.SPRUCE: Rect2(0.0, 0.0, 0.25, 0.5),
	Cell.FERN: Rect2(0.25, 0.0, 0.25, 0.5),
	Cell.LEAVES: Rect2(0.5, 0.0, 0.25, 0.5),
	Cell.GRASS: Rect2(0.75, 0.0, 0.25, 0.5),
	Cell.BRAMBLE: Rect2(0.0, 0.5, 0.25, 0.5),
	Cell.BARK: Rect2(0.25, 0.5, 0.25, 0.5),
	Cell.DRY_GRASS: Rect2(0.5, 0.5, 0.25, 0.5),
	Cell.CAP: Rect2(0.75, 0.5, 0.125, 0.25),
	Cell.STONE: Rect2(0.875, 0.5, 0.125, 0.25),
	Cell.BERRY: Rect2(0.75, 0.75, 0.125, 0.25),
	Cell.STEM: Rect2(0.875, 0.75, 0.125, 0.25),
}
const RECT_MARGIN := 0.004

var _tool := SurfaceTool.new()


func _init() -> void:
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)


func add_card(
	cell: Cell, root: Vector3, along: Vector3, across: Vector3, normal: Vector3, shades: Vector2, droop := 0.0, steps := 1
) -> void:
	for step in steps:
		var corners: Array[Array] = []
		for corner: Vector2 in [Vector2(-0.5, 0), Vector2(0.5, 0), Vector2(0.5, 1), Vector2(-0.5, 1)]:
			var share := (step + corner.y) / steps
			var place := root + along * share + across * corner.x + Vector3.DOWN * droop * share * share
			corners.append([place, Vector2(corner.x + 0.5, 1.0 - share), lerpf(shades.x, shades.y, share), share])
		for index: int in [0, 1, 2, 0, 2, 3]:
			_add_vertex(cell, corners[index][0], corners[index][1], normal, corners[index][2], corners[index][3])


func add_tube(cell: Cell, points: Array[Vector3], radii: Array[float], sides: int, shade := 1.0) -> void:
	for piece in points.size() - 1:
		var lower := _create_ring(points, radii, piece, sides)
		var upper := _create_ring(points, radii, piece + 1, sides)
		for side in sides:
			var next := side + 1
			var corners := [
				[lower[side], Vector2(float(side) / sides, piece % 2), points[piece]],
				[lower[next], Vector2(float(next) / sides, piece % 2), points[piece]],
				[upper[next], Vector2(float(next) / sides, (piece + 1) % 2), points[piece + 1]],
				[upper[side], Vector2(float(side) / sides, (piece + 1) % 2), points[piece + 1]],
			]
			for index: int in [0, 1, 2, 0, 2, 3]:
				var corner: Array = corners[index]
				_add_vertex(cell, corner[0], corner[1], (corner[0] - corner[2]).normalized(), shade, 0.0)


func add_dome(cell: Cell, center: Vector3, radii: Vector3, sides: int, shade := 1.0) -> void:
	var levels := [Vector2(1.0, -0.15), Vector2(0.78, 0.6), Vector2(0.0, 1.0)]
	for level in 2:
		for side in sides:
			var corners: Array[Vector3] = []
			for corner: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var angle := TAU * (side + corner.x) / sides
				var ring: Vector2 = levels[level + corner.y]
				corners.append(Vector3(cos(angle) * ring.x, ring.y, sin(angle) * ring.x))
			for index: int in [0, 1, 2, 0, 2, 3]:
				if level == 1 and index == 3:
					continue
				var ball := corners[index]
				_add_vertex(cell, center + ball * radii, Vector2(ball.x, ball.z) * 0.48 + Vector2.ONE * 0.5, (ball / radii).normalized(), shade, 0.0)
			if level == 1:
				_add_vertex(cell, center + corners[2] * radii, Vector2.ONE * 0.5, Vector3.UP, shade, 0.0)


func build() -> ArrayMesh:
	_tool.index()
	return _tool.commit()


func _create_ring(points: Array[Vector3], radii: Array[float], index: int, sides: int) -> Array[Vector3]:
	var before := points[maxi(index - 1, 0)]
	var after := points[mini(index + 1, points.size() - 1)]
	var along := (after - before).normalized()
	var reference := Vector3.RIGHT if absf(along.x) < 0.8 else Vector3.BACK
	var side := along.cross(reference).normalized()
	var up := along.cross(side)
	var ring: Array[Vector3] = []
	for step in sides + 1:
		var angle := TAU * step / sides
		ring.append(points[index] + (side * cos(angle) + up * sin(angle)) * radii[index])
	return ring


func _add_vertex(cell: Cell, place: Vector3, spot: Vector2, normal: Vector3, shade: float, sway: float) -> void:
	var rect: Rect2 = RECTS[cell].grow(-RECT_MARGIN)
	_tool.set_uv(rect.position + rect.size * spot)
	_tool.set_normal(normal)
	_tool.set_color(Color(shade * 0.5, shade * 0.5, shade * 0.5, sway))
	_tool.add_vertex(place)
