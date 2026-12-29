extends RefCounted

const TownKit := preload("res://tools/town/town_kit.gd")
const STONE := Color(0.4, 0.39, 0.38)
const DARK_STONE := Color(0.27, 0.27, 0.29)
const TIMBER := Color(0.21, 0.15, 0.105)
const OLD_TIMBER := Color(0.3, 0.25, 0.2)
const PLASTER := Color(0.5, 0.45, 0.36)
const SLATE := Color(0.2, 0.22, 0.26)
const RUST_TILE := Color(0.26, 0.18, 0.115)
const IRON := Color(0.17, 0.17, 0.18)
const CANDLE := Color(1.0, 0.56, 0.2)

var kit: TownKit


func _init(town_kit: TownKit) -> void:
	kit = town_kit


func stone_wall(size: Vector2, color: Color, openings: Array[Rect2] = []) -> void:
	var half := size.x * 0.5
	var is_open := func(along: float, height: float) -> bool:
		return openings.any(
			func(hole: Rect2) -> bool: return hole.has_point(Vector2(along - half, height))
		)
	var corners := _plane(size, 0.0)
	kit.stones(corners, Vector3(0.52, 0.32, 0.3), color, is_open if openings else Callable())
	for level in range(0, int(size.y / 0.4)):
		for side: float in [-1.0, 1.0]:
			var width := 0.62 if level % 2 == 0 else 0.4
			kit.box(
				"stone",
				Vector3(side * (half - width * 0.5 + 0.06), level * 0.4 + 0.2, 0.05),
				Vector3(width, 0.38, 0.36),
				color.lightened(0.07)
			)


func timber_wall(size: Vector2, bays: int, plaster: Color, windows: Array[int] = []) -> void:
	kit.sheet(_plane(size, 0.0), "plaster", plaster)
	var half := size.x * 0.5
	var bay := size.x / bays
	for level: float in [0.0, 1.0]:
		var bow := kit.random.randf_range(-0.04, 0.04)
		kit.beam(
			Vector3(-half - 0.12, size.y * level + bow, 0.05),
			Vector3(half + 0.12, size.y * level - bow, 0.05),
			Vector2(0.24, 0.27),
			TIMBER
		)
	for index in bays + 1:
		var x := -half + bay * index
		var lean := kit.random.randf_range(-0.05, 0.05)
		kit.beam(
			Vector3(x + lean, 0.0, 0.04), Vector3(x - lean, size.y, 0.04), Vector2(0.21, 0.2), TIMBER
		)
	for index in bays:
		var x := -half + bay * (index + 0.5)
		if index in windows:
			window(Vector3(x, size.y * 0.54, 0.03), Vector2(bay * 0.58, size.y * 0.5), CANDLE, 1.6)
			_panel_below(x, bay, size.y)
		else:
			_brace(x, bay, size.y, index)


func _panel_below(x: float, bay: float, height: float) -> void:
	var top := height * 0.25
	kit.beam(
		Vector3(x - bay * 0.5, top, 0.03), Vector3(x + bay * 0.5, top, 0.03), Vector2(0.15, 0.17), TIMBER
	)
	for side: float in [-1.0, 1.0]:
		kit.beam(
			Vector3(x - bay * 0.42 * side, 0.05, 0.01),
			Vector3(x + bay * 0.42 * side, top, 0.01),
			Vector2(0.13, 0.13),
			TIMBER
		)


func _brace(x: float, bay: float, height: float, index: int) -> void:
	var side := -1.0 if index % 2 == 0 else 1.0
	kit.beam(
		Vector3(x + side * bay * 0.45, 0.1, 0.02),
		Vector3(x - side * bay * 0.42, height - 0.12, 0.02),
		Vector2(0.17, 0.16),
		TIMBER
	)
	var rail := height * 0.55
	kit.beam(
		Vector3(x - bay * 0.5, rail, 0.03),
		Vector3(x + bay * 0.5, rail, 0.03),
		Vector2(0.15, 0.15),
		TIMBER
	)


func window(center: Vector3, size: Vector2, color: Color, glow: float) -> void:
	kit.push(center)
	kit.pane(Vector3(0.0, 0.0, 0.02), size, color, glow)
	var half := size * 0.5
	for side: float in [-1.0, 1.0]:
		kit.beam(
			Vector3(side * half.x, -half.y - 0.06, 0.07),
			Vector3(side * half.x, half.y + 0.06, 0.07),
			Vector2(0.12, 0.15),
			OLD_TIMBER
		)
		kit.beam(
			Vector3(-half.x - 0.1, side * half.y, 0.08),
			Vector3(half.x + 0.1, side * half.y, 0.08),
			Vector2(0.17, 0.12),
			OLD_TIMBER
		)
	kit.beam(Vector3(0, -half.y, 0.05), Vector3(0, half.y, 0.05), Vector2(0.06, 0.07), TIMBER)
	kit.beam(
		Vector3(-half.x, half.y * 0.3, 0.05),
		Vector3(half.x, half.y * 0.3, 0.05),
		Vector2(0.06, 0.06),
		TIMBER
	)
	kit.box("wood", Vector3(0, -half.y - 0.1, 0.17), Vector3(size.x + 0.4, 0.08, 0.32), OLD_TIMBER)
	if glow > 0.5:
		kit.light(Vector3(0.0, -0.1, 0.7), color, 0.35 * glow, 4.5)
	kit.pop()


func shutters(center: Vector3, size: Vector2, color: Color) -> void:
	for side: float in [-1.0, 1.0]:
		var hinge := center + Vector3(side * (size.x * 0.5 + 0.09), 0.0, 0.12)
		var turn := Vector3(0.0, side * kit.random.randf_range(0.1, 0.6), kit.random.randf_range(-0.03, 0.03))
		for board in 3:
			var out := (board + 0.5) * size.x * 0.17
			var offset := Vector3(side * out * cos(turn.y), 0.0, out * absf(sin(turn.y)))
			kit.box("wood", hinge + offset, Vector3(size.x * 0.16, size.y, 0.05), color, -turn)
		for level: float in [-0.32, 0.32]:
			var rail := Vector3(side * size.x * 0.25 * cos(turn.y), size.y * level, size.x * 0.25 * absf(sin(turn.y)) + 0.04)
			kit.box("metal", hinge + rail, Vector3(size.x * 0.48, 0.06, 0.03), IRON, -turn)


func door(at: Vector3, size: Vector2, color: Color) -> void:
	kit.push(at)
	var boards := maxi(3, roundi(size.x / 0.24))
	for board in boards:
		var x := (float(board) + 0.5) / boards * size.x - size.x * 0.5
		kit.box("wood", Vector3(x, size.y * 0.5, 0.0), Vector3(size.x / boards - 0.012, size.y, 0.1), color)
	for level: float in [0.18, 0.5, 0.82]:
		kit.box("metal", Vector3(-0.04, size.y * level, 0.07), Vector3(size.x * 0.9, 0.09, 0.03), IRON)
		for rivet in 4:
			kit.lump(
				"metal",
				Vector3((rivet / 3.0 - 0.5) * size.x * 0.8, size.y * level, 0.09),
				Vector3.ONE * 0.06,
				IRON.lightened(0.15)
			)
	kit.put("ring", "metal", Transform3D(Basis.IDENTITY, Vector3(size.x * 0.33, size.y * 0.45, 0.12)), IRON.lightened(0.2))
	_frame_door(size)
	kit.pop()


func _frame_door(size: Vector2) -> void:
	for side: float in [-1.0, 1.0]:
		for level in int(size.y / 0.34) + 1:
			var width := kit.random.randf_range(0.26, 0.42)
			kit.box(
				"stone",
				Vector3(side * (size.x * 0.5 + width * 0.5), level * 0.34 + 0.16, 0.05),
				Vector3(width, 0.32, 0.42),
				STONE.lightened(0.05)
			)
	arch(Vector3(0.0, size.y, 0.06), size.x * 0.5 + 0.08, 0.45, 0.36, 0.44, STONE.lightened(0.05))


func arch(
	center: Vector3, radius: float, rise: float, thickness: float, depth: float, color: Color
) -> void:
	var count := maxi(5, roundi(PI * radius / 0.32)) | 1
	for index in count:
		var angle := PI * (index + 0.5) / count
		var direction := Vector3(cos(angle), sin(angle) * rise, 0.0)
		var point := center + direction * (radius + thickness * 0.5)
		var outward := Vector3(cos(angle) * rise, sin(angle), 0.0).normalized()
		var turn := atan2(outward.y, outward.x) - PI * 0.5
		var width := PI * radius / count * lerpf(1.0, 0.85, 1.0 - rise) + 0.03
		var tall := thickness * (1.25 if index == count / 2 else 1.0)
		kit.box("stone", point, Vector3(width, tall, depth), color, Vector3(0.0, 0.0, turn))


func gable_roof(size: Vector3, eave: float, color: Color, sag := 0.18) -> void:
	var half := size.x * 0.5 + 0.45
	var deep := size.z * 0.5
	var drop := 0.55 * size.y / deep
	var tile := Vector2(0.36, 0.34)
	var ridge := eave + size.y
	for side: float in [1.0, -1.0]:
		var edge := side * (deep + 0.55)
		var corners: Array[Vector3] = [
			Vector3(-half * side, eave - drop, edge),
			Vector3(half * side, eave - drop, edge),
			Vector3(half * side, ridge, 0.0),
			Vector3(-half * side, ridge, 0.0),
		]
		kit.shingles(corners, tile, color, sag)
		for end: float in [-1.0, 1.0]:
			kit.beam(
				Vector3(half * end, eave - drop - 0.05, edge),
				Vector3(half * end, ridge + 0.02, 0.0),
				Vector2(0.09, 0.28),
				TIMBER
			)
		for rafter in int(size.x / 0.6):
			var x := (rafter + 0.5) * 0.6 - size.x * 0.5
			kit.beam(
				Vector3(x, eave - drop + 0.02, edge * 0.985),
				Vector3(x, eave - 0.1, edge * 0.8),
				Vector2(0.1, 0.13),
				TIMBER
			)
	for cap in int(half * 2.0 / 0.34):
		var share := (cap + 0.5) / int(half * 2.0 / 0.34)
		kit.box(
			"slate",
			Vector3(lerpf(-half, half, share), ridge + 0.06 - sag * sin(PI * share), 0.0),
			Vector3(0.38, 0.13, 0.3),
			color,
			Vector3(0.0, 0.0, kit.random.randf_range(-0.05, 0.05))
		)


func gable_end(size: Vector2, plaster: Color, glow: float) -> void:
	var half := size.x * 0.5
	var corners: Array[Vector3] = [
		Vector3(-half, 0.0, 0.0), Vector3(half, 0.0, 0.0), Vector3(0.0, size.y, 0.0), Vector3(0.0, size.y, 0.0)
	]
	kit.sheet(corners, "plaster", plaster)
	for level: float in [0.0, 0.42, 0.74]:
		var width := half * (1.0 - level)
		kit.beam(
			Vector3(-width, size.y * level, 0.05), Vector3(width, size.y * level, 0.05), Vector2(0.2, 0.2), TIMBER
		)
	for side: float in [-1.0, 1.0]:
		kit.beam(Vector3(side * half, 0.0, 0.06), Vector3(0.0, size.y, 0.06), Vector2(0.18, 0.24), TIMBER)
		kit.beam(
			Vector3(side * half * 0.66, 0.0, 0.03),
			Vector3(side * half * 0.3, size.y * 0.42, 0.03),
			Vector2(0.15, 0.15),
			TIMBER
		)
		kit.beam(
			Vector3(side * half * 0.26, 0.0, 0.04),
			Vector3(side * half * 0.26, size.y * 0.74, 0.04),
			Vector2(0.17, 0.17),
			TIMBER
		)
	window(Vector3(0.0, size.y * 0.24, 0.05), Vector2(half * 0.38, size.y * 0.27), CANDLE, glow)


func chimney(at: Vector3, size: Vector3, color: Color) -> void:
	kit.push(at)
	four_walls(size, Vector3(0.36, 0.24, 0.2), color)
	for level: float in [0.82, 1.0]:
		var wide := 0.34 if level == 1.0 else 0.2
		for index in 8:
			var angle := TAU * index / 8.0
			var edge := Vector3(
				clampf(cos(angle) * 1.5, -1.0, 1.0) * size.x * 0.5,
				size.y * level,
				clampf(sin(angle) * 1.5, -1.0, 1.0) * size.z * 0.5
			)
			kit.box("stone", edge, Vector3(size.x * 0.42 + wide * 0.4, 0.16, size.z * 0.42 + wide * 0.4), color)
	kit.put(
		"pot", "stone",
		Transform3D(Basis.from_scale(Vector3(size.x * 0.32, 0.6, size.z * 0.32)), Vector3(0, size.y, 0)),
		RUST_TILE
	)
	kit.chimneys.append(kit.to_world(Vector3(0.0, size.y + 0.6, 0.0)))
	kit.pop()


func four_walls(size: Vector3, stone: Vector3, color: Color) -> void:
	for side in 4:
		var angle := side * 90.0
		var width := size.x if side % 2 == 0 else size.z
		var deep := size.z if side % 2 == 0 else size.x
		kit.push(Vector3.ZERO, angle)
		kit.push(Vector3(0.0, 0.0, deep * 0.5))
		kit.stones(_plane(Vector2(width, size.y), 0.0), stone, color)
		kit.pop()
		kit.pop()


func round_wall(radius: Vector2, height: float, stone: Vector3, color: Color, is_open := Callable()) -> void:
	var sides := maxi(10, roundi(TAU * radius.x / 0.9))
	for side in sides:
		var from := TAU * side / sides
		var to := TAU * (side + 1) / sides
		var middle := (from + to) * 0.5
		if cos(middle) < -0.35:
			continue
		var corners: Array[Vector3] = [
			Vector3(sin(from) * radius.x, 0.0, cos(from) * radius.x),
			Vector3(sin(to) * radius.x, 0.0, cos(to) * radius.x),
			Vector3(sin(to) * radius.y, height, cos(to) * radius.y),
			Vector3(sin(from) * radius.y, height, cos(from) * radius.y),
		]
		var hole := Callable()
		if not is_open.is_null() and is_open.call(middle):
			hole = func(_along: float, level: float) -> bool: return is_open.call(middle, level)
		kit.stones(corners, stone, color, hole)


func cone_roof(at: Vector3, radius: float, height: float, color: Color, lean := Vector2.ZERO) -> void:
	kit.push(at)
	var sides := 14
	var bend := Vector3(lean.x, 0.0, lean.y)
	var rings: Array[Vector2] = [Vector2(1.0, 0.0), Vector2(0.62, 0.3), Vector2(0.3, 0.64), Vector2(0.03, 1.0)]
	for side in sides:
		var from := TAU * side / sides
		var to := TAU * (side + 1) / sides
		if cos((from + to) * 0.5) < -0.4:
			continue
		for ring in rings.size() - 1:
			var low := rings[ring]
			var high := rings[ring + 1]
			var corners: Array[Vector3] = [
				_on_ring(from, low, radius, height, bend),
				_on_ring(to, low, radius, height, bend),
				_on_ring(to, high, radius, height, bend),
				_on_ring(from, high, radius, height, bend),
			]
			kit.shingles(corners, Vector2(0.27, 0.27), color)
	var tip := Vector3(0.0, height, 0.0) + bend
	kit.beam(tip - Vector3(0, 0.3, 0), tip + Vector3(0.03, 1.1, 0), Vector2(0.07, 0.07), IRON, "metal")
	kit.lump("metal", tip + Vector3(0, 0.25, 0), Vector3.ONE * 0.24, Color(0.4, 0.32, 0.17))
	kit.pop()


func battlements(size: Vector2, color: Color) -> void:
	var count := maxi(2, roundi(size.x / 1.15))
	var pitch := size.x / count
	for index in count:
		var x := (index + 0.5) * pitch - size.x * 0.5
		for row in 3:
			for half: float in [-0.25, 0.25]:
				kit.box(
					"stone",
					Vector3(x + half * pitch * 0.62, row * 0.3 + 0.15, 0.0),
					Vector3(pitch * 0.3, 0.29, size.y),
					color
				)
		kit.box("stone", Vector3(x, 0.97, 0.0), Vector3(pitch * 0.72, 0.12, size.y + 0.14), color.lightened(0.08))


func round_battlements(at: Vector3, radius: float, color: Color) -> void:
	kit.push(at)
	var count := roundi(TAU * radius / 1.0)
	for index in count:
		var angle := 360.0 * index / count
		if cos(deg_to_rad(angle)) < -0.5:
			continue
		kit.push(Vector3.ZERO, angle)
		for row in 3:
			kit.box("stone", Vector3(0.0, row * 0.29 + 0.14, radius), Vector3(0.62, 0.28, 0.4), color)
		kit.box("stone", Vector3(0.0, 0.92, radius), Vector3(0.7, 0.12, 0.5), color.lightened(0.08))
		kit.box("stone", Vector3(0.0, -0.5, radius - 0.1), Vector3(0.24, 0.7, 0.55), color)
		kit.pop()
	kit.pop()


func _on_ring(angle: float, ring: Vector2, radius: float, height: float, bend: Vector3) -> Vector3:
	return Vector3(sin(angle) * radius * ring.x, height * ring.y, cos(angle) * radius * ring.x) + bend * ring.y


func _plane(size: Vector2, z: float) -> Array[Vector3]:
	var half := size.x * 0.5
	return [Vector3(-half, 0, z), Vector3(half, 0, z), Vector3(half, size.y, z), Vector3(-half, size.y, z)]
