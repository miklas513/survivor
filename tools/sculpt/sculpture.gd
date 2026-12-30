extends RefCounted

enum Shape { EGG, LIMB, BLOCK, HOOP, BLADE, SKIRT, SPAR }
enum Surface { SKIN, METAL, CLOTH, LEATHER, FUR, BONE, BARK, GLOW, STONE, MAIL, MOSS, VOID, SCALES, CRYSTAL, FLAME, WING, CRAG, MINERAL, MEMBRANE, SNOW, FROSTED, FIRE }
enum Part { LEFT_FOREARM, RIGHT_FOREARM, LEFT_ARM, RIGHT_ARM, LEFT_WING, RIGHT_WING, JAW, UPPER }

const TEXELS_PER_PIECE := 7
const SIDES: Array[float] = [-1.0, 1.0]
const MAX_SHAPE_ERROR := 0.62
const HEADWEAR := 1
const CORNERS := 8
const SPAR_SIDES := 6


class Piece:
	var shape: Shape
	var surface: Surface
	var center: Vector3
	var turn: Quaternion
	var size: Vector3
	var form: float
	var folds := Vector2.ZERO
	var cuts: Array[Plane] = []
	var color: Color
	var blend: float
	var is_carving: bool
	var swing: Vector2
	var swing_end: float
	var pivot_depth := 0.0
	var knee: Vector2
	var drape := 0.0
	var bob: float
	var flap: Vector2
	var detail: float
	var relief: float
	var group := 0
	var parts: Array[Part] = []

	func get_reach() -> float:
		return size.length() * maxf(1.0, form if shape == Shape.BLOCK else 1.0)


var pieces: Array[Piece] = []
var cell := 0.015
var triangles := 1400
var texture_size := 256
var headwear_triangles := 0
var group := 0

var _surface := Surface.SKIN
var _color := Color.WHITE
var _blend := 0.0
var _is_carving := false
var _swing := Vector2.ZERO
var _knee := Vector2.ZERO
var _drape := 0.0
var _pivot_depth := 0.0
var _bob := 0.0
var _flap := Vector2.ZERO
var _parts: Array[Part] = []
var _detail := 1.0
var _relief := 1.0
var _frame := Transform3D.IDENTITY
var _size := 1.0


func paint(surface: Surface, color: Color, relief := 1.0) -> void:
	_surface = surface
	_color = color
	_relief = relief


func melt(radius: float) -> void:
	_blend = radius


func refine(share: float) -> void:
	_detail = share


func bob_with_steps() -> void:
	_bob = 1.0


func swing_from(pivot_height: float, amplitude: float, pivot_depth := 0.0) -> void:
	_pivot_depth = pivot_depth
	_swing = Vector2(amplitude, pivot_height)


func drape_from(pivot_height: float, amplitude: float) -> void:
	_swing = Vector2(0.0, pivot_height)
	_drape = amplitude


func bend_from(knee_height: float, amplitude: float) -> void:
	_knee = Vector2(amplitude, knee_height)


func flap_from(pivot_height: float, amplitude: float) -> void:
	_flap = Vector2(amplitude, pivot_height)


func strike_with(parts: Array[Part]) -> void:
	_parts = parts


func strike_with_arm(side: float) -> void:
	strike_with([Part.LEFT_ARM if side > 0.0 else Part.RIGHT_ARM])


func strike_with_forearm(side: float) -> void:
	strike_with_arm(side)
	_parts.append(Part.LEFT_FOREARM if side > 0.0 else Part.RIGHT_FOREARM)


func strike_with_wing(side: float) -> void:
	strike_with([Part.LEFT_WING if side > 0.0 else Part.RIGHT_WING])


func stop_moving() -> void:
	_parts = []
	_swing = Vector2.ZERO
	_knee = Vector2.ZERO
	_flap = Vector2.ZERO
	_drape = 0.0
	_pivot_depth = 0.0


func scale_everything(size: float) -> void:
	_size = size
	reset_place()


func place(frame: Transform3D) -> void:
	_frame = Transform3D(Basis.from_scale(Vector3.ONE * _size), Vector3.ZERO) * frame


func reset_place() -> void:
	place(Transform3D.IDENTITY)


func egg(center: Vector3, radii: Vector3, turn := Vector3.ZERO) -> Piece:
	return _add(Shape.EGG, center, _to_rotation(turn), radii, 1.0)


func limb(from: Vector3, to: Vector3, radius_from: float, radius_to: float, flatness := 1.0, facing := Vector3.BACK) -> Piece:
	var along := to - from
	var size := Vector3(radius_from, along.length() * 0.5, radius_to)
	return _add(Shape.LIMB, (from + to) * 0.5, _align(along, facing), size, flatness)


func path(points: Array[Vector3], radii: Array[float], flatness := 1.0, facing := Vector3.BACK) -> void:
	for index in points.size() - 1:
		limb(points[index], points[index + 1], radii[index], radii[index + 1], flatness, facing)


func block(center: Vector3, size: Vector3, turn := Vector3.ZERO, taper := 1.0, roundness := 0.01) -> Piece:
	var piece := _add(Shape.BLOCK, center, _to_rotation(turn), size * 0.5, taper)
	piece.folds.x = roundness * _size
	return piece


func boulder(center: Vector3, size: Vector3, turn := Vector3.ZERO, taper := 1.0) -> Piece:
	var piece := block(center, size, turn, taper, 0.004)
	piece.folds.y = 1.0 + pieces.size() % 23
	piece.cuts = _get_corner_cuts(piece)
	return piece


func spar(from: Vector3, to: Vector3, width: float, thickness: float, tip := 0.3, is_broken := false) -> Piece:
	var along := to - from
	var size := Vector3(width * 0.5, along.length() * 0.5, thickness * 0.5)
	var piece := _add(Shape.SPAR, (from + to) * 0.5, _align(along, Vector3.BACK), size, tip)
	piece.folds = Vector2(1.0 + pieces.size() % 23, 1.0 if is_broken else 0.0)
	return piece


func hoop(center: Vector3, radii: Vector2, thickness: float, turn := Vector3.ZERO) -> Piece:
	return _add(Shape.HOOP, center, _to_rotation(turn), Vector3(radii.x, thickness, radii.y), 1.0)


func blade(from: Vector3, to: Vector3, width: float, thickness: float, facing := Vector3.BACK, tip := 0.2) -> Piece:
	var along := to - from
	var size := Vector3(width * 0.5, along.length() * 0.5, thickness * 0.5)
	return _add(Shape.BLADE, (from + to) * 0.5, _align(along, facing), size, tip)


func skirt(bottom: Vector3, top: Vector3, radius_bottom: float, radius_top: float, flatness: float, folds: Vector2) -> Piece:
	var along := top - bottom
	var size := Vector3(radius_bottom, along.length() * 0.5, radius_top)
	var piece := _add(Shape.SKIRT, (bottom + top) * 0.5, _align(along, Vector3.BACK), size, flatness)
	piece.folds = Vector2(folds.x, folds.y * _size)
	return piece


func carve(cut: Callable) -> void:
	_is_carving = true
	cut.call()
	_is_carving = false


func to_image() -> Image:
	var texels := PackedFloat32Array()
	for piece in pieces:
		var color := piece.color.srgb_to_linear()
		texels.append_array([piece.center.x, piece.center.y, piece.center.z, piece.shape])
		texels.append_array([piece.turn.x, piece.turn.y, piece.turn.z, piece.turn.w])
		texels.append_array([piece.size.x, piece.size.y, piece.size.z, piece.form])
		texels.append_array([color.r, color.g, color.b, piece.surface])
		texels.append_array([piece.blend, 1.0 if piece.is_carving else 0.0, piece.folds.x, piece.folds.y])
		texels.append_array([piece.relief, piece.get_reach(), piece.group, 0.0])
		texels.append_array([0.0, 0.0, 0.0, 0.0])
	return Image.create_from_data(
		TEXELS_PER_PIECE, pieces.size(), false, Image.FORMAT_RGBAF, texels.to_byte_array()
	)


static func measure(piece: Piece, point: Vector3) -> float:
	var q := piece.turn.inverse() * (point - piece.center)
	var size := piece.size
	match piece.shape:
		Shape.EGG:
			var near := (q / size).length()
			var far := (q / (size * size)).length()
			return near * (near - 1.0) / maxf(far, 0.0001)
		Shape.LIMB:
			q.z /= piece.form
			var along := clampf(q.y / (2.0 * size.y) + 0.5, 0.0, 1.0)
			q.y -= (along - 0.5) * 2.0 * size.y
			return (q.length() - lerpf(size.x, size.z, along)) * minf(1.0, piece.form)
		Shape.BLOCK:
			var share := lerpf(1.0, piece.form, clampf(q.y / size.y * 0.5 + 0.5, 0.0, 1.0))
			var wall := (Vector3(q.x / share, q.y, q.z / share)).abs() - size + Vector3.ONE * piece.folds.x
			var outside := wall.max(Vector3.ZERO).length()
			var inside := minf(maxf(wall.x, maxf(wall.y, wall.z)), 0.0)
			var walls := (outside + inside - piece.folds.x) * minf(1.0, share)
			for cut in piece.cuts:
				walls = maxf(walls, cut.distance_to(q))
			return walls
		Shape.HOOP:
			var stretch := size.z / size.x
			var ring := Vector2(Vector2(q.x, q.z / stretch).length() - size.x, q.y)
			return (ring.length() - size.y) * minf(1.0, stretch)
		Shape.BLADE:
			var up := clampf(q.y / size.y * 0.5 + 0.5, 0.0, 1.0)
			var width := size.x * smoothstep(1.0, 1.0 - piece.form, up) + 0.001
			var slope := Vector2(size.z, width).normalized()
			var side := Vector2(absf(q.x), absf(q.z)).dot(slope) - width * slope.x
			return maxf(side, absf(q.y) - size.y)
		Shape.SPAR:
			return _measure_spar(q, piece)
		_:
			q.z /= piece.form
			var height := clampf(q.y / size.y * 0.5 + 0.5, 0.0, 1.0)
			var angle := atan2(q.z, q.x)
			var radius := lerpf(size.x, size.z, height)
			radius += _get_fold(angle, height, piece.folds) * (1.0 - height * 0.85)
			var wall := Vector2(q.x, q.z).length() - radius
			return maxf(wall, absf(q.y) - size.y) * minf(1.0, piece.form) * 0.75


static func _get_corner_cuts(piece: Piece) -> Array[Plane]:
	var cuts: Array[Plane] = []
	var seed_value := piece.folds.y
	for corner in CORNERS:
		var way := Vector3(1.0 if corner % 2 == 0 else -1.0, 1.0 if (corner >> 1) % 2 == 0 else -1.0, 1.0 if corner < 4 else -1.0)
		way *= Vector3(0.3 + _get_chance(corner, seed_value), 0.3 + _get_chance(corner + 8, seed_value), 0.3 + _get_chance(corner + 16, seed_value))
		way = way.normalized()
		cuts.append(Plane(way, piece.size.dot(way.abs()) * lerpf(0.58, 0.96, _get_chance(corner + 24, seed_value))))
	return cuts


static func _measure_spar(q: Vector3, piece: Piece) -> float:
	var size := piece.size
	var stretch := size.z / size.x
	q.z /= stretch
	var seed_value := piece.folds.x
	var height := 2.0 * size.y * piece.form
	var apex := Vector3((_get_chance(30, seed_value) - 0.5) * size.x, size.y, (_get_chance(31, seed_value) - 0.5) * size.x)
	var narrowing := lerpf(1.0, 0.80, clampf(q.y / size.y * 0.5 + 0.5, 0.0, 1.0))
	var wall := absf(q.y) - size.y
	for side in SPAR_SIDES:
		var angle := (side + 0.5 * _get_chance(side, seed_value)) * TAU / SPAR_SIDES
		var way := Vector3(cos(angle), 0.0, sin(angle))
		wall = maxf(wall, q.dot(way) - size.x * lerpf(0.68, 0.98, _get_chance(side + 6, seed_value)) * narrowing)
		wall = maxf(wall, (q - apex).dot(Vector3(way.x * height, size.x, way.z * height).normalized()))
	if piece.folds.y > 0.0:
		var lean := Vector3(_get_chance(20, seed_value) - 0.5, 1.0, _get_chance(21, seed_value) - 0.5).normalized()
		wall = maxf(wall, (q - Vector3(0.0, size.y - height * 0.9, 0.0)).dot(lean))
	return wall * minf(1.0, stretch)


static func _get_chance(index: int, seed_value: float) -> float:
	return fposmod(sin(index * 4.137 + seed_value * 1.713) * 17.3, 1.0)


static func _get_fold(angle: float, height: float, folds: Vector2) -> float:
	return (
		(sin(angle * folds.x + sin(angle * 2.0) * 0.9 + height * 0.8) * 0.65 + sin(angle * (folds.x * 0.5 + 1.5) + 1.3) * 0.35)
		* folds.y
	)


func _add(shape: Shape, center: Vector3, turn: Quaternion, size: Vector3, form: float) -> Piece:
	var piece := Piece.new()
	piece.shape = shape
	piece.surface = _surface
	piece.color = _color
	piece.center = _frame * center
	piece.turn = (_frame.basis.get_rotation_quaternion() * turn).normalized()
	piece.size = size * _frame.basis.get_scale().x
	piece.form = form
	piece.blend = _blend * _size
	piece.is_carving = _is_carving
	piece.swing = Vector2(_swing.x, _swing.y * _size)
	piece.swing_end = _swing.x
	piece.knee = Vector2(_knee.x, _knee.y * _size)
	piece.drape = _drape
	piece.pivot_depth = _pivot_depth * _size
	piece.bob = _bob
	piece.flap = Vector2(_flap.x, _flap.y * _size)
	piece.detail = _detail
	piece.relief = _relief
	piece.group = group
	piece.parts = _parts.duplicate()
	pieces.append(piece)
	return piece


func _to_rotation(turn_degrees: Vector3) -> Quaternion:
	return Quaternion.from_euler(turn_degrees * PI / 180.0)


func _align(along: Vector3, facing: Vector3) -> Quaternion:
	var up := along.normalized()
	var front := facing - up * facing.dot(up)
	if front.length_squared() < 0.0001:
		front = Vector3.RIGHT - up * up.x
	front = front.normalized()
	return Basis(up.cross(front), up, front).get_rotation_quaternion()
