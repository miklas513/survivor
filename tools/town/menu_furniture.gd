extends RefCounted

const TownKit := preload("res://tools/town/town_kit.gd")
const TownMasonry := preload("res://tools/town/town_masonry.gd")
const TownProps := preload("res://tools/town/town_props.gd")
const TownPlaces := preload("res://tools/town/town_places.gd")
const TIMBER := TownMasonry.TIMBER
const OLD_TIMBER := TownMasonry.OLD_TIMBER
const IRON := TownMasonry.IRON
const BRASS := TownPlaces.BRASS
const GOLD := Color(0.72, 0.5, 0.16)
const WAX := Color(0.66, 0.6, 0.46)
const PAPER := Color(0.62, 0.54, 0.38)
const INK := Color(0.12, 0.08, 0.05)
const BONE := Color(0.55, 0.5, 0.4)
const HOLLOW := Color(0.015, 0.012, 0.01)
const BINDINGS: Array[Color] = [
	Color(0.24, 0.07, 0.05),
	Color(0.09, 0.14, 0.13),
	Color(0.2, 0.13, 0.07),
	Color(0.11, 0.1, 0.15),
	Color(0.25, 0.2, 0.13),
	Color(0.12, 0.14, 0.08),
]
const GLASS: Array[Color] = [
	Color(0.08, 0.2, 0.12),
	Color(0.22, 0.1, 0.05),
	Color(0.08, 0.14, 0.2),
	Color(0.18, 0.15, 0.07),
]

var kit: TownKit


func _init(town_kit: TownKit) -> void:
	kit = town_kit
	kit.define_shape(
		"flask",
		kit.meshes.create_lathe(
			[
				Vector2(0.0, 0.0), Vector2(0.36, 0.0), Vector2(0.4, 0.1), Vector2(0.4, 0.5), Vector2(0.3, 0.64),
				Vector2(0.13, 0.7), Vector2(0.12, 0.92), Vector2(0.17, 0.94), Vector2(0.17, 1.0), Vector2(0.0, 1.0)
			],
			14
		)
	)
	kit.define_shape(
		"coin", kit.meshes.create_lathe([Vector2(0, 0), Vector2(0.5, 0), Vector2(0.5, 1), Vector2(0, 1)], 10)
	)


func board(at: Vector3, width: float, depth := 0.36) -> void:
	kit.box("wood", at, Vector3(width, 0.07, depth), OLD_TIMBER)
	for side: float in [-1.0, 1.0]:
		var x := at.x + side * width * 0.42
		kit.beam(Vector3(x, at.y - 0.3, at.z - depth * 0.4), Vector3(x, at.y - 0.04, at.z + depth * 0.35), Vector2(0.07, 0.07), IRON, "metal")


func books(at: Vector3, width: float, height := 0.42) -> void:
	var x := at.x - width * 0.5
	while x < at.x + width * 0.5 - 0.05:
		var thickness := kit.random.randf_range(0.055, 0.13)
		if kit.random.randf() < 0.08:
			x += thickness * 2.0
			continue
		var tall := height * kit.random.randf_range(0.7, 1.0)
		var lean := kit.random.randf_range(0.08, 0.22) if kit.random.randf() < 0.12 else 0.0
		var binding: Color = BINDINGS[kit.random.randi() % BINDINGS.size()]
		var center := Vector3(x + thickness * 0.5, at.y + tall * 0.5, at.z + kit.random.randf_range(-0.03, 0.02))
		kit.box("cloth", center, Vector3(thickness - 0.008, tall, 0.24), binding, Vector3(0, 0, lean))
		for band: float in [-0.3, 0.32]:
			kit.box(
				"metal", center + Vector3(-lean * band * tall, band * tall, 0.121), Vector3(thickness - 0.006, 0.02, 0.012),
				BRASS.darkened(0.25), Vector3(0, 0, lean)
			)
		x += thickness + absf(lean) * tall * 0.6


func bookcase(at: Vector3, size: Vector2, levels: int) -> void:
	kit.push(at)
	kit.box("wood", Vector3(0, size.y * 0.5, -0.12), Vector3(size.x, size.y, 0.06), TIMBER.darkened(0.45))
	for side: float in [-1.0, 1.0]:
		kit.beam(Vector3(side * size.x * 0.5, 0, 0.08), Vector3(side * size.x * 0.5, size.y, 0.08), Vector2(0.1, 0.42), TIMBER)
	var step := size.y / levels
	for level in levels + 1:
		kit.box("wood", Vector3(0, level * step, 0.08), Vector3(size.x, 0.07, 0.42), OLD_TIMBER)
		if level == levels:
			continue
		match kit.random.randi() % 4:
			0:
				flasks(Vector3(size.x * 0.18, level * step + 0.03, 0.08), size.x * 0.5, 4)
				books(Vector3(-size.x * 0.28, level * step + 0.03, 0.08), size.x * 0.4, step * 0.78)
			1:
				skull(Vector3(size.x * 0.3, level * step + 0.03, 0.12), 0.24)
				books(Vector3(-size.x * 0.14, level * step + 0.03, 0.08), size.x * 0.66, step * 0.78)
			_:
				books(Vector3(0, level * step + 0.03, 0.08), size.x * 0.92, step * 0.8)
	kit.pop()


func flasks(at: Vector3, width: float, count: int) -> void:
	for index in count:
		var tall := kit.random.randf_range(0.2, 0.38)
		var place := at + Vector3((index + 0.5) / count * width - width * 0.5, 0, kit.random.randf_range(-0.04, 0.06))
		var glass: Color = GLASS[kit.random.randi() % GLASS.size()]
		kit.put("flask", "water", Transform3D(Basis.from_scale(Vector3(tall * 0.62, tall, tall * 0.62)), place), glass)
		kit.box("wood", place + Vector3(0, tall * 1.02, 0), Vector3(0.045, 0.05, 0.045), OLD_TIMBER)


func candle(at: Vector3, height: float, energy := 0.0) -> void:
	kit.put("tube", "plaster", Transform3D(Basis.from_scale(Vector3(0.09, height, 0.09)), at), WAX)
	kit.lump("plaster", at + Vector3(0, 0.015, 0), Vector3(0.18, 0.05, 0.18), WAX.darkened(0.15))
	for drip in 4:
		var angle := kit.random.randf() * TAU
		var out := Vector3(sin(angle), 0, cos(angle)) * 0.045
		kit.beam(at + out + Vector3(0, height, 0), at + out + Vector3(0, height * kit.random.randf_range(0.3, 0.75), 0), Vector2(0.022, 0.022), WAX, "plaster")
	kit.put("flame", "flame", Transform3D(Basis.from_scale(Vector3(0.055, 0.14, 0.055)), at + Vector3(0, height + 0.015, 0)), TownProps.FLAME, 5.0)
	if energy > 0.0:
		kit.light(at + Vector3(0, height + 0.2, 0.18), TownProps.FLAME, energy, 6.0)


func skull(at: Vector3, size: float) -> void:
	kit.lump("plaster", at + Vector3(0, size * 0.58, 0), Vector3(size * 0.9, size * 0.85, size), BONE)
	kit.box("plaster", at + Vector3(0, size * 0.18, size * 0.24), Vector3(size * 0.5, size * 0.34, size * 0.4), BONE)
	for side: float in [-1.0, 1.0]:
		kit.lump("plaster", at + Vector3(side * size * 0.19, size * 0.5, size * 0.42), Vector3.ONE * size * 0.25, HOLLOW)
	for tooth in 5:
		kit.box("plaster", at + Vector3((tooth - 2) * size * 0.09, size * 0.12, size * 0.45), Vector3(0.012, size * 0.16, 0.01), HOLLOW)


func scroll(at: Vector3, length: float, yaw := 0.0) -> void:
	kit.push(at, yaw)
	var turn := Basis(Vector3.BACK, PI * 0.5)
	kit.put("tube", "plaster", Transform3D(turn * Basis.from_scale(Vector3(0.11, length, 0.11)), Vector3(length * 0.5, 0.055, 0)), PAPER)
	kit.box("cloth", Vector3(0, 0.055, 0), Vector3(0.05, 0.125, 0.125), TownPlaces.OXBLOOD)
	kit.pop()


func table(at: Vector3, size: Vector3) -> void:
	kit.push(at)
	var boards := maxi(3, roundi(size.z / 0.22))
	for plank in boards:
		var z := ((plank + 0.5) / boards - 0.5) * size.z
		kit.box("wood", Vector3(0, size.y, z), Vector3(size.x + kit.random.randf_range(-0.04, 0.04), 0.09, size.z / boards - 0.012), OLD_TIMBER)
	kit.box("wood", Vector3(0, size.y - 0.14, size.z * 0.42), Vector3(size.x * 0.92, 0.17, 0.07), TIMBER)
	for side: float in [-1.0, 1.0]:
		for front: float in [-1.0, 1.0]:
			var foot := Vector3(side * size.x * 0.44, 0, front * size.z * 0.38)
			kit.beam(foot, foot + Vector3(0, size.y - 0.05, 0), Vector2(0.15, 0.15), TIMBER)
	kit.pop()


func sheet_of_paper(at: Vector3, size: Vector2, yaw: float, lines: int) -> void:
	kit.push(at, yaw)
	var wave := func(across: float, down: float) -> Vector3:
		var lift := pow(absf(across - 0.5) * 2.0, 4.0) * 0.06 + sin(down * 7.0) * 0.006
		return Vector3((across - 0.5) * size.x, lift, (down - 0.5) * size.y)
	var shape := "paper_%d" % kit.random.randi()
	kit.define_shape(shape, kit.meshes.create_grid(12, 6, wave))
	kit.put(shape, "plaster", Transform3D.IDENTITY, kit.vary(PAPER, 0.1))
	for line in lines:
		var width := size.x * kit.random.randf_range(0.4, 0.75)
		var z := ((line + 0.5) / lines - 0.5) * size.y * 0.8
		kit.box("cloth", Vector3((width - size.x * 0.75) * 0.5, 0.012, z), Vector3(width, 0.006, 0.018), INK)
	kit.pop()


func open_book(at: Vector3, size: Vector2, yaw := 0.0) -> void:
	kit.push(at, yaw)
	kit.box("cloth", Vector3(0, 0.02, 0), Vector3(size.x + 0.08, 0.04, size.y + 0.08), BINDINGS[0])
	for side: float in [-1.0, 1.0]:
		var page := func(across: float, down: float) -> Vector3:
			var x := across * size.x * 0.5
			var lift := 0.05 + 0.11 * sin(minf(across * 1.25 + 0.05, 1.0) * PI) * (1.0 - across * 0.4)
			return Vector3(side * x, lift, (down - 0.5) * size.y * (side if side > 0.0 else -side))
		var points := page
		if side < 0.0:
			points = func(across: float, down: float) -> Vector3: return page.call(1.0 - across, down)
		var shape := "page_%d" % kit.random.randi()
		kit.define_shape(shape, kit.meshes.create_grid(14, 4, points))
		kit.put(shape, "plaster", Transform3D.IDENTITY, PAPER.lightened(0.12))
		for line in 11:
			var width := size.x * 0.34 * kit.random.randf_range(0.75, 1.0)
			var z := ((line + 0.5) / 11.0 - 0.5) * size.y * 0.8
			kit.box("cloth", Vector3(side * size.x * 0.25, 0.15, z), Vector3(width, 0.008, 0.016), INK)
	kit.pop()


func mug(at: Vector3, size: float) -> void:
	kit.put("keg", "wood", Transform3D(Basis.from_scale(Vector3(size * 0.8, size, size * 0.8)), at), OLD_TIMBER)
	for level: float in [0.18, 0.82]:
		var ring := Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3.ONE * size * 0.72)
		kit.put("hoop", "metal", Transform3D(ring, at + Vector3(0, size * level, 0)), IRON)
	kit.put("hoop", "metal", Transform3D(Basis.from_scale(Vector3(0.42, 0.5, 1.0) * size), at + Vector3(size * 0.45, size * 0.5, 0)), IRON)


func chain(from: Vector3, length: float) -> void:
	var count := roundi(length / 0.12)
	for link in count:
		var turn := Basis(Vector3.UP, PI * 0.5 * (link % 2)) * Basis.from_scale(Vector3(0.1, 0.17, 0.16))
		kit.put("hoop", "metal", Transform3D(turn, from - Vector3(0, link * 0.12, 0)), IRON.lightened(0.12))


func bars(at: Vector3, size: Vector2, count: int) -> void:
	kit.push(at)
	for index in count:
		var x := ((index + 0.5) / count - 0.5) * size.x
		kit.beam(Vector3(x, 0, 0), Vector3(x, size.y, 0), Vector2(0.06, 0.06), IRON.lightened(0.06), "metal")
	for level: float in [0.08, 0.5, 0.92]:
		kit.beam(Vector3(-size.x * 0.5, size.y * level, 0.02), Vector3(size.x * 0.5, size.y * level, 0.02), Vector2(0.09, 0.07), IRON, "metal")
	kit.pop()


func chest(at: Vector3, width: float, yaw: float, is_open: bool) -> void:
	kit.push(at, yaw)
	var size := Vector3(width, width * 0.5, width * 0.62)
	kit.box("wood", Vector3(0, size.y * 0.5, 0), size * 0.97, TIMBER.darkened(0.3))
	for plank in 3:
		kit.box("wood", Vector3(0, (plank + 0.5) * size.y / 3.0, size.z * 0.5), Vector3(size.x, size.y / 3.0 - 0.012, 0.05), OLD_TIMBER)
	for strap: float in [-0.42, 0.0, 0.42]:
		kit.box("metal", Vector3(strap * size.x, size.y * 0.5, size.z * 0.53), Vector3(0.09, size.y + 0.04, 0.04), BRASS.darkened(0.3))
	var hinge := Vector3(0, size.y, -size.z * 0.5)
	var lift := -1.15 if is_open else 0.0
	for plank in 5:
		var angle := PI * (plank + 0.5) / 5.0
		var spot := Vector3(0, sin(angle) * size.z * 0.3, size.z * 0.5 - cos(angle) * size.z * 0.5)
		var turn := Basis(Vector3.RIGHT, lift)
		var tilt := (turn * Basis(Vector3.RIGHT, angle - PI * 0.5)).get_euler()
		kit.box("wood", hinge + turn * spot, Vector3(size.x, 0.05, size.z * 0.34), OLD_TIMBER, tilt)
		for strap: float in [-0.42, 0.42]:
			kit.box("metal", hinge + turn * (spot * 1.03 + Vector3(strap * size.x, 0.0, 0)), Vector3(0.09, 0.07, size.z * 0.35), BRASS.darkened(0.3), tilt)
	kit.box("metal", Vector3(0, size.y * 0.86, size.z * 0.57), Vector3(0.18, 0.2, 0.06), BRASS)
	if is_open:
		coins(Vector3(0, size.y * 0.78, 0), Vector3(size.x * 0.42, 0.2, size.z * 0.36), 260)
	kit.pop()


func coins(at: Vector3, spread: Vector3, count: int) -> void:
	kit.lump("metal", at, Vector3(spread.x * 1.8, spread.y * 1.5, spread.z * 1.8), GOLD.darkened(0.45))
	for index in count:
		var angle := kit.random.randf() * TAU
		var out := sqrt(kit.random.randf())
		var spot := Vector3(cos(angle) * out * spread.x, spread.y * (1.0 - out * out) + 0.02, sin(angle) * out * spread.z)
		var turn := Vector3(kit.random.randf_range(-0.7, 0.7), kit.random.randf() * TAU, kit.random.randf_range(-0.7, 0.7))
		var basis := Basis.from_euler(turn) * Basis.from_scale(Vector3(0.085, 0.014, 0.085))
		kit.put("coin", "metal", Transform3D(basis, at + spot), kit.vary(GOLD, 0.25))


func chandelier(at: Vector3, radius: float, drop: float) -> void:
	chain(at, drop)
	var hub := at - Vector3(0, drop, 0)
	kit.put("hoop", "wood", Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3(radius * 2.0, radius * 2.0, 1.6)), hub), OLD_TIMBER)
	for arm in 8:
		var angle := TAU * arm / 8.0
		var out := Vector3(sin(angle), 0, cos(angle)) * radius
		if arm % 2 == 0:
			kit.beam(hub + Vector3(0, 0.35, 0), hub + out, Vector2(0.03, 0.03), IRON, "metal")
		candle(hub + out + Vector3(0, 0.05, 0), 0.16)
	kit.light(hub + Vector3(0, 0.25, 0.5), TownProps.FLAME, 1.7, 7.5)
