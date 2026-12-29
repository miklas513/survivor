extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const BLOCK_CELLS := 6
const FAR := 1000.0
const GRADIENT_STEP := 0.002
const CORNERS: Array[Vector3i] = [
	Vector3i(0, 0, 0), Vector3i(1, 0, 0), Vector3i(0, 1, 0), Vector3i(1, 1, 0),
	Vector3i(0, 0, 1), Vector3i(1, 0, 1), Vector3i(0, 1, 1), Vector3i(1, 1, 1),
]
const EDGES: Array[Vector2i] = [
	Vector2i(0, 1), Vector2i(2, 3), Vector2i(4, 5), Vector2i(6, 7),
	Vector2i(0, 2), Vector2i(1, 3), Vector2i(4, 6), Vector2i(5, 7),
	Vector2i(0, 4), Vector2i(1, 5), Vector2i(2, 6), Vector2i(3, 7),
]

var points := PackedVector3Array()
var indices := PackedInt32Array()

var _pieces: Array
var _cell: float
var _values: Dictionary[Vector3i, float] = {}
var _nets: Dictionary[Vector3i, int] = {}
var _near_pieces: Dictionary[Vector3i, Array] = {}


func _init(sculpture: Sculpture) -> void:
	_pieces = sculpture.pieces
	_cell = sculpture.cell
	_find_blocks()
	for block in _near_pieces:
		_fill_block(block)
	for cell_place: Vector3i in _get_cells():
		_add_net_point(cell_place)
	for cell_place in _nets:
		_add_quads(cell_place)


func get_distance(point: Vector3) -> float:
	return fold(_get_pieces_at(point), point)


func get_normal(point: Vector3) -> Vector3:
	var near := _get_pieces_at(point)
	var normal := Vector3.ZERO
	for axis in 3:
		var step := Vector3.ZERO
		step[axis] = GRADIENT_STEP
		normal[axis] = fold(near, point + step) - fold(near, point - step)
	return normal.normalized()


static func fold(pieces: Array, point: Vector3) -> float:
	var distance := FAR
	for piece: Sculpture.Piece in pieces:
		var other := Sculpture.measure(piece, point)
		if piece.is_carving:
			distance = -_blend(-distance, other, piece.blend)
		else:
			distance = _blend(distance, other, piece.blend)
	return distance


static func _blend(a: float, b: float, radius: float) -> float:
	if radius <= 0.0:
		return minf(a, b)
	var share := maxf(radius - absf(a - b), 0.0) / radius
	return minf(a, b) - share * share * radius * 0.25


func _get_pieces_at(point: Vector3) -> Array:
	var cell_place := Vector3i((point / _cell).floor())
	return _near_pieces.get(_to_block(cell_place), _pieces)


func _to_block(cell_place: Vector3i) -> Vector3i:
	return Vector3i((Vector3(cell_place) / BLOCK_CELLS).floor())


func _find_blocks() -> void:
	var bounds := AABB()
	for piece: Sculpture.Piece in _pieces:
		if piece.is_carving:
			continue
		var box := AABB(piece.center, Vector3.ZERO).grow(piece.get_reach())
		bounds = box if bounds.size == Vector3.ZERO else bounds.merge(box)
	var side := _cell * BLOCK_CELLS
	var first := Vector3i((bounds.position / side).floor()) - Vector3i.ONE
	var last := Vector3i((bounds.end / side).floor()) + Vector3i.ONE
	var half_diagonal := side * 0.5 * sqrt(3.0) + _cell * 2.0
	for x in range(first.x, last.x + 1):
		for y in range(first.y, last.y + 1):
			for z in range(first.z, last.z + 1):
				_sort_pieces(Vector3i(x, y, z), side, half_diagonal)


func _sort_pieces(block: Vector3i, side: float, half_diagonal: float) -> void:
	var center := (Vector3(block) + Vector3.ONE * 0.5) * side
	var near := []
	var is_solid := false
	for piece: Sculpture.Piece in _pieces:
		if center.distance_to(piece.center) > piece.get_reach() + half_diagonal + piece.blend:
			continue
		if Sculpture.measure(piece, center) * Sculpture.MAX_SHAPE_ERROR < half_diagonal + piece.blend:
			near.append(piece)
			is_solid = is_solid or not piece.is_carving
	if is_solid:
		_near_pieces[block] = near


func _fill_block(block: Vector3i) -> void:
	var near := _near_pieces[block]
	for x in BLOCK_CELLS + 1:
		for y in BLOCK_CELLS + 1:
			for z in BLOCK_CELLS + 1:
				var place := block * BLOCK_CELLS + Vector3i(x, y, z)
				if not _values.has(place):
					_values[place] = fold(near, Vector3(place) * _cell)


func _get_cells() -> Array[Vector3i]:
	var cells: Array[Vector3i] = []
	for block in _near_pieces:
		for x in BLOCK_CELLS:
			for y in BLOCK_CELLS:
				for z in BLOCK_CELLS:
					cells.append(block * BLOCK_CELLS + Vector3i(x, y, z))
	return cells


func _add_net_point(cell_place: Vector3i) -> void:
	var corner_values: Array[float] = []
	var inside := 0
	for corner in CORNERS:
		var value: float = _values[cell_place + corner]
		corner_values.append(value)
		inside += 1 if value < 0.0 else 0
	if inside == 0 or inside == CORNERS.size():
		return
	var sum := Vector3.ZERO
	var crossings := 0
	for edge in EDGES:
		var from := corner_values[edge.x]
		var to := corner_values[edge.y]
		if (from < 0.0) != (to < 0.0):
			sum += Vector3(CORNERS[edge.x]).lerp(Vector3(CORNERS[edge.y]), from / (from - to))
			crossings += 1
	_nets[cell_place] = points.size()
	points.append((Vector3(cell_place) + sum / crossings) * _cell)


func _add_quads(cell_place: Vector3i) -> void:
	var here: float = _values[cell_place]
	for axis in 3:
		var forward := Vector3i.ZERO
		forward[axis] = 1
		var there: float = _values[cell_place + forward]
		if (here < 0.0) == (there < 0.0):
			continue
		var side := Vector3i.ZERO
		side[(axis + 1) % 3] = 1
		var up := Vector3i.ZERO
		up[(axis + 2) % 3] = 1
		var ring: Array[int] = []
		for neighbour: Vector3i in [cell_place, cell_place - side, cell_place - side - up, cell_place - up]:
			ring.append(_nets.get(neighbour, -1))
		if -1 in ring:
			continue
		if here < 0.0:
			ring.reverse()
		indices.append_array([ring[0], ring[1], ring[2], ring[0], ring[2], ring[3]])
