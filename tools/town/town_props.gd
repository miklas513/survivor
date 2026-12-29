extends RefCounted

const TownKit := preload("res://tools/town/town_kit.gd")
const WOOD := Color(0.27, 0.2, 0.14)
const PALE_WOOD := Color(0.36, 0.29, 0.21)
const IRON := Color(0.17, 0.17, 0.18)
const RUST := Color(0.29, 0.18, 0.12)
const FLAME := Color(1.0, 0.56, 0.22)
const STRAW := Color(0.5, 0.4, 0.2)
const SACK := Color(0.42, 0.36, 0.26)
const CLOAKS: Array[Color] = [Color(0.19, 0.155, 0.13), Color(0.26, 0.09, 0.07), Color(0.13, 0.17, 0.17)]

var kit: TownKit


func _init(town_kit: TownKit) -> void:
	kit = town_kit
	var meshes := kit.meshes
	kit.define_shape(
		"keg",
		meshes.create_lathe(
			[
				Vector2(0.0, 0.0), Vector2(0.38, 0.0), Vector2(0.45, 0.2), Vector2(0.49, 0.5),
				Vector2(0.45, 0.8), Vector2(0.38, 1.0), Vector2(0.34, 1.0), Vector2(0.33, 0.95), Vector2(0.0, 0.95)
			],
			18
		)
	)
	kit.define_shape(
		"tube",
		meshes.create_lathe([Vector2(0.0, 0.0), Vector2(0.5, 0.0), Vector2(0.5, 1.0), Vector2(0.0, 1.0)], 14)
	)
	kit.define_shape(
		"pot",
		meshes.create_lathe(
			[Vector2(0.5, 0.0), Vector2(0.42, 0.8), Vector2(0.52, 0.86), Vector2(0.52, 1.0), Vector2(0.36, 1.0), Vector2(0.3, 0.6)],
			12
		)
	)
	kit.define_shape("cloak", _create_cloak())
	kit.define_shape("ring", _create_ring(0.1, 0.018))
	kit.define_shape("hoop", _create_ring(0.5, 0.05))
	kit.define_shape(
		"flame",
		meshes.create_lathe(
			[Vector2(0.0, 0.0), Vector2(0.4, 0.15), Vector2(0.5, 0.35), Vector2(0.28, 0.7), Vector2(0.0, 1.15)], 8
		)
	)
	kit.define_shape(
		"leaf",
		meshes.create_plate(
			[Vector2(0, -0.5), Vector2(0.4, -0.1), Vector2(0.3, 0.3), Vector2(0, 0.5), Vector2(-0.3, 0.3), Vector2(-0.4, -0.1)]
		)
	)


func barrel(at: Vector3, height := 1.0) -> void:
	var basis := Basis(Vector3.UP, kit.random.randf() * TAU) * Basis.from_scale(Vector3(height * 0.8, height, height * 0.8))
	kit.put("keg", "wood", Transform3D(basis, at), kit.vary(WOOD))
	for stave in 16:
		var angle := TAU * stave / 16.0
		var out := Vector3(sin(angle), 0.0, cos(angle)) * height * 0.8
		kit.beam(
			at + out * 0.45 + Vector3.UP * height * 0.12,
			at + out * 0.45 + Vector3.UP * height * 0.88,
			Vector2(0.02, 0.02),
			WOOD.darkened(0.6)
		)
	for hoop: Vector2 in [Vector2(0.1, 0.83), Vector2(0.3, 0.95), Vector2(0.7, 0.95), Vector2(0.9, 0.83)]:
		var turn := Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3.ONE * height * 0.8 * hoop.y)
		kit.put("hoop", "metal", Transform3D(turn, at + Vector3.UP * height * hoop.x), RUST)


func crate(at: Vector3, size: float, yaw := 0.0) -> void:
	kit.push(at, yaw)
	kit.box("wood", Vector3(0, size * 0.5, 0), Vector3.ONE * size * 0.92, WOOD.darkened(0.45))
	for side in 4:
		kit.push(Vector3.ZERO, side * 90.0)
		for board in 4:
			kit.box(
				"wood",
				Vector3(0, (board + 0.5) * size / 4.0, size * 0.48),
				Vector3(size, size / 4.0 - 0.015, 0.05),
				PALE_WOOD
			)
		for edge: float in [-0.45, 0.45]:
			kit.box("wood", Vector3(edge * size, size * 0.5, size * 0.51), Vector3(0.1, size, 0.05), WOOD)
		kit.beam(
			Vector3(-size * 0.4, size * 0.1, size * 0.52),
			Vector3(size * 0.4, size * 0.9, size * 0.52),
			Vector2(0.09, 0.04),
			WOOD
		)
		kit.pop()
	for board in 4:
		kit.box(
			"wood", Vector3((board - 1.5) * size / 4.0, size, 0), Vector3(size / 4.0 - 0.015, 0.05, size), PALE_WOOD
		)
	kit.pop()


func sack(at: Vector3, height := 0.7) -> void:
	kit.lump("cloth", at + Vector3.UP * height * 0.42, Vector3(height * 0.8, height, height * 0.7), SACK)
	kit.lump("cloth", at + Vector3.UP * height * 0.92, Vector3(0.18, 0.2, 0.18), SACK.darkened(0.2))


func lantern(at: Vector3, energy := 1.6, reach := 9.0, has_shadow := false) -> void:
	kit.push(at)
	kit.put("flame", "flame", Transform3D(Basis.from_scale(Vector3(0.13, 0.22, 0.13)), Vector3(0, -0.12, 0)), FLAME, 5.0)
	for corner in 4:
		var angle := TAU * (corner + 0.5) / 4.0
		var out := Vector3(sin(angle), 0, cos(angle)) * 0.17
		kit.beam(out - Vector3(0, 0.2, 0), out * 0.85 + Vector3(0, 0.22, 0), Vector2(0.03, 0.03), IRON, "metal")
	kit.box("metal", Vector3(0, -0.22, 0), Vector3(0.32, 0.05, 0.32), IRON)
	kit.box("metal", Vector3(0, 0.25, 0), Vector3(0.36, 0.06, 0.36), IRON)
	kit.box("metal", Vector3(0, 0.33, 0), Vector3(0.18, 0.12, 0.18), IRON)
	kit.light(Vector3(0, 0, 0.3), FLAME, energy, reach, has_shadow)
	kit.pop()


func hanging_lantern(wall: Vector3, reach_out := 0.7, energy := 1.4) -> void:
	var end := wall + Vector3(0, 0, reach_out)
	kit.beam(wall, end + Vector3(0, 0, 0.08), Vector2(0.06, 0.06), IRON, "metal")
	kit.beam(wall - Vector3(0, 0.5, 0), end - Vector3(0, 0, 0.15), Vector2(0.04, 0.04), IRON, "metal")
	kit.beam(end, end - Vector3(0, 0.25, 0), Vector2(0.025, 0.025), IRON, "metal")
	lantern(end - Vector3(0, 0.58, 0), energy)


func lamp_post(at: Vector3, height: float, yaw: float, has_shadow := false) -> void:
	kit.push(at, yaw)
	kit.box("stone", Vector3(0, 0.2, 0), Vector3(0.6, 0.4, 0.6), Color(0.33, 0.33, 0.34))
	kit.beam(Vector3.ZERO, Vector3(0.05, height, 0), Vector2(0.17, 0.17), WOOD)
	kit.beam(Vector3(0.05, height - 0.15, 0), Vector3(0.95, height, 0), Vector2(0.11, 0.11), WOOD)
	kit.beam(Vector3(0.05, height - 0.9, 0), Vector3(0.65, height - 0.08, 0), Vector2(0.09, 0.09), WOOD)
	kit.beam(Vector3(0.85, height, 0), Vector3(0.85, height - 0.35, 0), Vector2(0.03, 0.03), IRON, "metal")
	lantern(Vector3(0.85, height - 0.68, 0), 2.2, 12.0, has_shadow)
	kit.pop()


func brazier(at: Vector3, height := 1.2, energy := 3.0) -> void:
	kit.push(at)
	for leg in 3:
		var angle := TAU * leg / 3.0
		var out := Vector3(sin(angle), 0, cos(angle))
		kit.beam(out * 0.42, out * 0.2 + Vector3.UP * height, Vector2(0.06, 0.06), IRON, "metal")
	kit.put("pot", "metal", Transform3D(Basis.from_scale(Vector3(0.75, 0.4, 0.75)), Vector3(0, height - 0.1, 0)), IRON)
	for tongue in 7:
		var angle := TAU * tongue / 7.0
		var size := kit.random.randf_range(0.3, 0.75)
		kit.put(
			"flame",
			"flame",
			Transform3D(
				Basis.from_scale(Vector3(0.2, size, 0.2)), Vector3(sin(angle) * 0.16, height + 0.22, cos(angle) * 0.16)
			),
			Color(1.0, 0.34 + size * 0.3, 0.08),
			4.0
		)
	kit.light(Vector3(0, height + 0.7, 0.35), Color(1.0, 0.52, 0.22), energy, 13.0, true)
	kit.pop()


func torch(at: Vector3, energy := 1.7) -> void:
	kit.push(at)
	kit.beam(Vector3(0, -0.4, 0.05), Vector3(0, 0.15, 0.32), Vector2(0.08, 0.08), WOOD)
	kit.box("metal", Vector3(0, -0.1, 0.14), Vector3(0.18, 0.06, 0.22), IRON)
	kit.put("flame", "flame", Transform3D(Basis.from_scale(Vector3(0.2, 0.5, 0.2)), Vector3(0, 0.12, 0.33)), FLAME, 5.0)
	kit.light(Vector3(0, 0.4, 0.6), Color(1.0, 0.54, 0.24), energy, 9.0)
	kit.pop()


func fence(from: Vector3, to: Vector3, height := 1.1) -> void:
	var length := from.distance_to(to)
	var count := maxi(1, roundi(length / 1.5))
	for index in count + 1:
		var foot := from.lerp(to, float(index) / count)
		var lean := Vector3(kit.random.randf_range(-0.07, 0.07), 0, kit.random.randf_range(-0.07, 0.07))
		kit.beam(foot, foot + Vector3.UP * height * kit.random.randf_range(1.0, 1.2) + lean, Vector2(0.15, 0.15), WOOD)
	for index in count:
		for level: float in [0.4, 0.78]:
			var start := from.lerp(to, float(index) / count) + Vector3.UP * height * (level + kit.random.randf_range(-0.05, 0.05))
			var end := from.lerp(to, float(index + 1) / count) + Vector3.UP * height * (level + kit.random.randf_range(-0.05, 0.05))
			kit.beam(start, end, Vector2(0.07, 0.13), PALE_WOOD)


func wheel(at: Vector3, radius: float, yaw := 0.0, lean := 0.0) -> void:
	var turn := Basis.from_euler(Vector3(lean, deg_to_rad(yaw), 0))
	kit.put("hoop", "wood", Transform3D(turn * Basis.from_scale(Vector3.ONE * radius * 2.0), at), WOOD)
	for spoke in 8:
		var angle := TAU * spoke / 8.0
		kit.beam(at, at + turn * (Vector3(cos(angle), sin(angle), 0) * radius * 0.96), Vector2(0.07, 0.07), PALE_WOOD)
	kit.lump("wood", at, Vector3.ONE * 0.26, WOOD)


func cart(at: Vector3, yaw: float) -> void:
	kit.push(at, yaw)
	for board in 6:
		kit.box("wood", Vector3(0, 0.85, (board - 2.5) * 0.24), Vector3(2.8, 0.07, 0.23), PALE_WOOD)
	for side: float in [-1.0, 1.0]:
		for level in 2:
			kit.box("wood", Vector3(0, 1.05 + level * 0.24, side * 0.74), Vector3(2.8, 0.21, 0.05), WOOD)
		for post in 4:
			kit.beam(Vector3((post - 1.5) * 0.85, 0.8, side * 0.79), Vector3((post - 1.5) * 0.85, 1.45, side * 0.82), Vector2(0.08, 0.08), WOOD)
		kit.beam(Vector3(1.3, 0.85, side * 0.35), Vector3(3.1, 0.35, side * 0.3), Vector2(0.09, 0.09), WOOD)
		wheel(Vector3(-0.35, 0.62, side * 0.95), 0.62)
	kit.pop()


func hay_bale(at: Vector3, yaw := 0.0) -> void:
	kit.push(at, yaw)
	kit.box("cloth", Vector3(0, 0.3, 0), Vector3(1.1, 0.58, 0.65), STRAW)
	for straw in 90:
		var from := Vector3(kit.random.randf_range(-0.57, 0.57), kit.random.randf_range(0.02, 0.62), kit.random.randf_range(0.28, 0.35))
		var way := Vector3(kit.random.randf_range(-0.22, 0.22), kit.random.randf_range(-0.09, 0.09), 0.05)
		kit.beam(from, from + way, Vector2(0.018, 0.018), STRAW.lightened(0.2))
	kit.pop()


func straw(at: Vector3, spread: Vector2, count: int) -> void:
	for index in count:
		var from := at + Vector3(kit.random.randf_range(-1, 1) * spread.x, 0.04, kit.random.randf_range(-1, 1) * spread.y)
		var angle := kit.random.randf() * TAU
		kit.beam(from, from + Vector3(cos(angle), 0.08, sin(angle)) * 0.35, Vector2(0.022, 0.022), STRAW)


func wood_pile(at: Vector3, columns: int, rows: int, yaw := 0.0) -> void:
	kit.push(at, yaw)
	for row in rows:
		for column in columns - row % 2:
			var size := kit.random.randf_range(0.2, 0.27)
			var x := (column + 0.5 * (row % 2)) * 0.25
			var basis := Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3(size, 1.0, size))
			var from := Vector3(x, row * 0.22 + 0.12, kit.random.randf_range(-0.55, -0.45))
			kit.put("tube", "wood", Transform3D(basis, from), kit.vary(PALE_WOOD, 0.3))
	kit.pop()


func well(at: Vector3) -> void:
	kit.push(at)
	for row in 4:
		for index in 14:
			var angle := TAU * (index + 0.5 * (row % 2)) / 14.0
			kit.box(
				"stone",
				Vector3(sin(angle) * 1.05, row * 0.26 + 0.13, cos(angle) * 1.05),
				Vector3(0.47, 0.25, 0.34),
				Color(0.36, 0.36, 0.37),
				Vector3(0, angle, 0)
			)
	kit.put("tube", "water", Transform3D(Basis.from_scale(Vector3(1.9, 0.1, 1.9)), Vector3(0, 0.6, 0)), Color(0.02, 0.03, 0.04))
	for side: float in [-1.0, 1.0]:
		kit.beam(Vector3(side * 1.1, 0.6, 0), Vector3(side * 1.02, 2.75, 0), Vector2(0.17, 0.17), WOOD)
		kit.beam(Vector3(side * 1.05, 2.1, 0), Vector3(side * 1.05, 2.8, side * 0.0 + 0.6), Vector2(0.09, 0.09), WOOD)
	kit.beam(Vector3(-1.2, 1.9, 0), Vector3(1.35, 1.9, 0), Vector2(0.16, 0.16), PALE_WOOD)
	kit.beam(Vector3(0.1, 1.9, 0), Vector3(0.1, 1.05, 0), Vector2(0.035, 0.035), SACK)
	kit.put("pot", "wood", Transform3D(Basis.from_scale(Vector3(0.42, 0.42, 0.42)), Vector3(0.1, 0.75, 0)), WOOD)
	kit.pop()


func pillory(at: Vector3, yaw: float) -> void:
	kit.push(at, yaw)
	for step in 2:
		for board in 6:
			kit.box("wood", Vector3((board - 2.5) * (0.42 - step * 0.05), 0.12 + step * 0.2, 0), Vector3(0.4 - step * 0.05, 0.2, 1.6 - step * 0.35), PALE_WOOD)
	for side: float in [-1.0, 1.0]:
		kit.beam(Vector3(side * 0.85, 0.3, 0), Vector3(side * 0.85, 2.35, 0), Vector2(0.2, 0.2), WOOD)
		kit.beam(Vector3(side * 0.85, 0.9, 0), Vector3(side * 0.45, 0.4, 0), Vector2(0.11, 0.11), WOOD)
		kit.lump("plaster", Vector3(side * 0.46, 1.78, 0.09), Vector3(0.16, 0.16, 0.05), Color(0.01, 0.01, 0.01))
		kit.box("metal", Vector3(side * 0.7, 1.78, 0.09), Vector3(0.09, 0.5, 0.04), RUST)
	for level: float in [1.63, 1.93]:
		kit.box("wood", Vector3(0, level, 0), Vector3(1.75, 0.28, 0.13), PALE_WOOD)
	kit.lump("plaster", Vector3(0, 1.78, 0.09), Vector3(0.3, 0.3, 0.05), Color(0.01, 0.01, 0.01))
	kit.pop()


func person(at: Vector3, height: float, yaw: float, cloak := 0) -> void:
	kit.push(at, yaw)
	var size := height / 1.8
	var color := CLOAKS[cloak]
	kit.put("cloak", "cloth", Transform3D(Basis(Vector3.UP, kit.random.randf()) * Basis.from_scale(Vector3.ONE * size), Vector3.ZERO), color)
	kit.lump("cloth", Vector3(0, 1.38, 0.0) * size, Vector3(0.6, 0.28, 0.36) * size, color.lightened(0.06))
	kit.lump("cloth", Vector3(0, 1.64, -0.02) * size, Vector3(0.33, 0.42, 0.37) * size, color.darkened(0.12))
	kit.lump("plaster", Vector3(0, 1.6, 0.13) * size, Vector3(0.15, 0.2, 0.12) * size, Color(0.46, 0.33, 0.25))
	for side: float in [-1.0, 1.0]:
		var elbow := Vector3(side * 0.36, 1.08, 0.08) * size
		kit.beam(Vector3(side * 0.26, 1.4, 0) * size, elbow, Vector2(0.15, 0.15), color.lightened(0.08), "cloth")
		kit.beam(elbow, Vector3(side * 0.22, 1.0, 0.34) * size, Vector2(0.12, 0.12), color.lightened(0.08), "cloth")
		kit.beam(Vector3(side * 0.12, 0, 0.12) * size, Vector3(side * 0.12, 0.12, 0.06) * size, Vector2(0.13, 0.26), WOOD)
	kit.box("wood", Vector3(0, 0.98, 0.02) * size, Vector3(0.46, 0.07, 0.4) * size, WOOD.darkened(0.3))
	kit.pop()


func guard(at: Vector3, yaw: float) -> void:
	person(at, 1.9, yaw, 1)
	kit.push(at, yaw)
	kit.lump("metal", Vector3(0, 1.74, 0.02), Vector3(0.32, 0.34, 0.34), Color(0.3, 0.31, 0.33))
	kit.lump("metal", Vector3(0, 1.2, 0.1), Vector3(0.5, 0.55, 0.36), Color(0.26, 0.27, 0.29))
	kit.beam(Vector3(0.45, 0, 0.2), Vector3(0.42, 2.7, 0.15), Vector2(0.05, 0.05), PALE_WOOD)
	kit.put("flame", "metal", Transform3D(Basis.from_scale(Vector3(0.16, 0.45, 0.05)), Vector3(0.42, 2.65, 0.15)), Color(0.45, 0.46, 0.48))
	kit.box("wood", Vector3(-0.38, 1.0, 0.28), Vector3(0.62, 0.85, 0.07), Color(0.26, 0.08, 0.07), Vector3(0, -0.3, 0))
	kit.lump("metal", Vector3(-0.39, 1.0, 0.34), Vector3(0.2, 0.2, 0.12), Color(0.4, 0.4, 0.42))
	kit.pop()


func bare_tree(at: Vector3, height: float, seed_value: int) -> void:
	var twig_random := RandomNumberGenerator.new()
	twig_random.seed = seed_value
	_grow(at, Vector3(0.08, 1, 0).normalized(), height * 0.34, height * 0.045, 6, twig_random)


func ivy(at: Vector3, spread: Vector2, count: int, color := Color(0.13, 0.17, 0.08)) -> void:
	for index in count:
		var x := kit.random.randfn(0.0, 0.42) * spread.x
		var y := kit.random.randf() * kit.random.randf() * spread.y
		var turn := Vector3(kit.random.randf_range(-0.9, 0.3), kit.random.randf_range(-0.8, 0.8), kit.random.randf() * TAU)
		var basis := Basis.from_euler(turn) * Basis.from_scale(Vector3.ONE * kit.random.randf_range(0.14, 0.3))
		kit.put("leaf", "leaf", Transform3D(basis, at + Vector3(x, y, kit.random.randf_range(0.05, 0.24))), kit.vary(color, 0.4))


func grass(at: Vector3, spread: float, count: int) -> void:
	for index in count:
		var foot := at + Vector3(kit.random.randfn(0.0, 0.5) * spread, 0, kit.random.randfn(0.0, 0.5) * spread)
		var tip := foot + Vector3(kit.random.randf_range(-0.14, 0.14), kit.random.randf_range(0.15, 0.42), kit.random.randf_range(-0.1, 0.1))
		kit.beam(foot, tip, Vector2(0.035, 0.012), Color(0.17, 0.2, 0.1), "leaf")


func banner(at: Vector3, size: Vector2, color: Color) -> void:
	var folds := func(across: float, down: float) -> Vector3:
		var fold := sin(across * 11.0 + down * 2.0) * 0.07 * (0.4 + down)
		var point := 0.16 * (1.0 - absf(across - 0.5) * 2.0) if down > 0.99 else 0.0
		return Vector3((across - 0.5) * size.x, -down * size.y - point * size.y, fold)
	var shape := "banner_%d" % kit.random.randi()
	kit.define_shape(shape, kit.meshes.create_grid(14, 20, folds))
	kit.put(shape, "banner", Transform3D(Basis.IDENTITY, at), color)
	kit.beam(at + Vector3(-size.x * 0.6, 0.02, 0), at + Vector3(size.x * 0.6, 0.02, 0), Vector2(0.08, 0.08), WOOD)


func emblem(at: Vector3, outline: PackedVector2Array, size: float, color: Color, surface := "banner") -> void:
	var shape := "emblem_%d" % kit.random.randi()
	kit.define_shape(shape, kit.meshes.create_plate(outline))
	kit.put(shape, surface, Transform3D(Basis.from_scale(Vector3(size, size, 1)), at), color)


func _grow(from: Vector3, way: Vector3, length: float, thickness: float, steps: int, twig_random: RandomNumberGenerator) -> void:
	var to := from + way * length
	kit.beam(from, to + way * thickness * 0.4, Vector2(thickness, thickness), Color(0.15, 0.13, 0.12))
	if steps == 0:
		return
	for twig in 2 + int(steps > 3 and twig_random.randf() < 0.5):
		var bend := Vector3(twig_random.randf_range(-1, 1), twig_random.randf_range(-0.25, 0.6), twig_random.randf_range(-1, 1))
		_grow(to, (way + bend * 0.75).normalized(), length * twig_random.randf_range(0.62, 0.88), thickness * 0.64, steps - 1, twig_random)


func _create_cloak() -> ArrayMesh:
	var drape := func(around: float, up: float) -> Vector3:
		var angle := -around * TAU
		var width := lerpf(0.36, 0.2, pow(up, 0.7))
		var fold := 1.0 + sin(angle * 9.0) * 0.1 * (1.0 - up) + sin(angle * 4.0 + 1.0) * 0.09 * (1.0 - up)
		return Vector3(cos(angle) * width * fold, up * 1.4 + 0.07 + sin(angle * 5.0) * 0.03 * (1.0 - up), sin(angle) * width * fold * 0.82)
	return kit.meshes.create_grid(40, 10, drape)


func _create_ring(radius: float, thickness: float) -> ArrayMesh:
	var bend := func(around: float, across: float) -> Vector3:
		var ring := around * TAU
		var tube := -across * TAU
		var out := radius + cos(tube) * thickness
		return Vector3(cos(ring) * out, sin(ring) * out, sin(tube) * thickness)
	return kit.meshes.create_grid(24, 6, bend)
