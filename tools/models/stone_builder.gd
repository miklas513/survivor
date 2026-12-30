extends RefCounted

enum Cell { BANNER, IRON, WAX, CRACK, BONES, CARPET }

const RECTS := {
	Cell.BANNER: Rect2(0.0, 0.75, 0.125, 0.25),
	Cell.IRON: Rect2(0.125, 0.75, 0.0625, 0.25),
	Cell.WAX: Rect2(0.1875, 0.75, 0.0625, 0.25),
	Cell.CRACK: Rect2(0.25, 0.75, 0.25, 0.25),
	Cell.BONES: Rect2(0.5, 0.75, 0.25, 0.25),
	Cell.CARPET: Rect2(0.75, 0.75, 0.25, 0.25),
}
const RECT_MARGIN := 0.004
const WALL_METERS := Vector2(3.2, 2.4)
const WALL_SHARE := 0.75
const QUAD: Array[int] = [0, 2, 1, 0, 3, 2]
const CORNERS: Array[Vector2] = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
const SHORE_PAGE := 8.0

var grows_at_shore := false

var _tool := SurfaceTool.new()


func _init() -> void:
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)


func add_block(center: Vector3, size: Vector3, turn := Vector3.ZERO, shade := 1.0, bevel := 0.04, taper := 1.0) -> void:
	var frame := Transform3D(Basis.from_euler(turn * PI / 180.0), center)
	var offset := Vector2(fposmod(center.x + center.z * 1.7, WALL_METERS.x), center.y)
	var levels: Array[Vector3] = [
		Vector3(size.x, -size.y, size.z) * 0.5,
		Vector3(size.x * taper, size.y - bevel * 2.0, size.z * taper) * 0.5,
		Vector3(size.x * taper - bevel * 2.0, size.y, size.z * taper - bevel * 2.0) * 0.5,
	]
	for level in 2:
		for side in 4:
			var corners: Array[Vector3] = [
				_corner(levels[level], side), _corner(levels[level], (side + 1) % 4),
				_corner(levels[level + 1], (side + 1) % 4), _corner(levels[level + 1], side)
			]
			var is_front := side % 2 == 0
			_add_masonry(frame, corners, offset, is_front, shade * (1.0 if level == 0 else 1.18))
	var top: Array[Vector3] = []
	for side in 4:
		top.append(_corner(levels[2], side))
	_add_masonry(frame, top, offset, true, shade * 1.08, true)


func add_tuft(cell: Cell, foot: Vector3, across: Vector3, up: Vector3, color := Color.WHITE) -> void:
	for side: float in [-1.0, 1.0]:
		var half := across * side
		add_card(cell, [foot - half, foot + half, foot + half + up, foot - half + up], color, 0.0, 1.0, Vector3.UP)


func add_card(
	cell: Cell, corners: Array[Vector3], color := Color.WHITE, from := 0.0, to := 1.0, facing := Vector3.ZERO
) -> void:
	var rect: Rect2 = (RECTS[cell] as Rect2).grow(-RECT_MARGIN)
	var places: Array[Vector2] = [Vector2(0, to), Vector2(1, to), Vector2(1, from), Vector2(0, from)]
	var normal := (corners[3] - corners[0]).cross(corners[1] - corners[0]).normalized() * -1.0
	if facing != Vector3.ZERO:
		normal = facing
	for index in QUAD:
		_add_vertex(corners[index], rect.position + rect.size * places[index], normal, color)


func add_flat_card(cell: Cell, center: Vector3, size: Vector2, degrees: float, color := Color.WHITE) -> void:
	var turn := Basis(Vector3.UP, deg_to_rad(degrees))
	var corners: Array[Vector3] = []
	for corner in CORNERS:
		corners.append(center + turn * Vector3(corner.x * size.x, 0.0, -corner.y * size.y) * 0.5)
	add_card(cell, corners, color)


func add_cloth(top: Vector3, across: Vector3, facing: Vector3, length: float, steps: int) -> void:
	for step in steps:
		var from := float(step) / steps
		var to := float(step + 1) / steps
		var upper := top + Vector3.DOWN * length * from + facing * _get_billow(from)
		var lower := top + Vector3.DOWN * length * to + facing * _get_billow(to)
		add_card(Cell.BANNER, [lower - across, lower + across, upper + across, upper - across], Color.WHITE, from, to)


func add_rod(cell: Cell, from: Vector3, to: Vector3, width: float, tip: float, color := Color.WHITE) -> void:
	var along := (to - from).normalized()
	var side := along.cross(Vector3.RIGHT if absf(along.x) < 0.9 else Vector3.UP).normalized()
	var other := side.cross(along)
	for face in 4:
		var first := side.rotated(along, face * PI * 0.5) + other.rotated(along, face * PI * 0.5)
		var second := side.rotated(along, (face + 1) * PI * 0.5) + other.rotated(along, (face + 1) * PI * 0.5)
		add_card(cell, [from + first * width, from + second * width, to + second * tip, to + first * tip], color)


func build() -> ArrayMesh:
	_tool.generate_tangents()
	_tool.index()
	return _tool.commit()


func _get_billow(share: float) -> float:
	return sin(share * PI * 1.3) * 0.06


func _corner(half: Vector3, side: int) -> Vector3:
	return Vector3(CORNERS[side].x * half.x, half.y, -CORNERS[side].y * half.z)


func _add_masonry(
	frame: Transform3D, corners: Array[Vector3], offset: Vector2, is_front: bool, shade: float, is_top := false
) -> void:
	var normal := (corners[2] - corners[0]).cross(corners[1] - corners[0]).normalized() * -1.0
	for index in QUAD:
		var corner := corners[index]
		var along := (corner.x if is_front else corner.z) + offset.x
		var height := corner.z + WALL_METERS.y * 0.5 if is_top else corner.y + offset.y
		var share := clampf(height / WALL_METERS.y, 0.01, 0.99)
		var place := Vector2(along / WALL_METERS.x, (1.0 - share) * WALL_SHARE)
		_add_vertex(frame * corner, place, frame.basis * normal, Color(shade, shade, shade))


func _add_vertex(place: Vector3, uv: Vector2, normal: Vector3, color: Color) -> void:
	_tool.set_uv(uv + Vector2.RIGHT * SHORE_PAGE if grows_at_shore else uv)
	_tool.set_normal(normal)
	_tool.set_color(color)
	_tool.add_vertex(place)
