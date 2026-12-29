extends RefCounted

const TownKit := preload("res://tools/town/town_kit.gd")
const TownMasonry := preload("res://tools/town/town_masonry.gd")
const TownProps := preload("res://tools/town/town_props.gd")
const TownPlaces := preload("res://tools/town/town_places.gd")
const SKY := preload("res://tools/town/town_sky.gdshader")
const COBBLE := Color(0.2, 0.195, 0.19)
const SOIL := Color(0.15, 0.13, 0.1)
const ROCK := Color(0.17, 0.18, 0.2)
const FAR_ROCK := Color(0.2, 0.23, 0.28)
const PLACES := {
	"tavern": {"id": 1, "at": Vector2(-12.5, -37.0), "yaw": 13.0},
	"kennel": {"id": 2, "at": Vector2(-6.9, -47.0), "yaw": 6.0},
	"city_gate": {"id": 3, "at": Vector2(1.1, -56.0), "yaw": 0.0},
	"mage_tower": {"id": 4, "at": Vector2(9.9, -50.0), "yaw": -8.0},
	"forge": {"id": 5, "at": Vector2(11.6, -36.5), "yaw": -14.0},
	"notice_board": {"id": 6, "at": Vector2(-0.4, -32.0), "yaw": 5.0},
}

var kit := TownKit.new()
var masonry := TownMasonry.new(kit)
var props := TownProps.new(kit)
var places := TownPlaces.new(kit, masonry, props)

var _hills := FastNoiseLite.new()


func build() -> TownKit:
	_hills.frequency = 0.02
	_hills.fractal_octaves = 5
	_build_ground()
	_build_far_land()
	_build_town_wall()
	_build_castle()
	_build_houses()
	for place: String in PLACES:
		var spot: Dictionary = PLACES[place]
		var at: Vector2 = spot["at"]
		kit.place = spot["id"]
		kit.push(Vector3(at.x, ground(at.x, at.y), at.y), spot["yaw"])
		places.call("build_" + place)
		kit.pop()
	kit.place = 0
	_build_square()
	_build_sky()
	kit.finish()
	return kit


func ground(x: float, z: float) -> float:
	var depth := -z
	var side := smoothstep(16.0, 46.0, absf(x)) * smoothstep(30.0, 62.0, depth) * 9.0
	var behind := smoothstep(58.0, 80.0, depth) * smoothstep(5.0, 22.0, absf(x)) * 4.0
	return side + behind


func _build_ground() -> void:
	var shape := func(across: float, along: float) -> Vector3:
		var x := lerpf(-48.0, 48.0, across)
		var z := lerpf(-95.0, -17.0, along)
		return Vector3(x, ground(x, z) - 0.05 + _hills.get_noise_2d(x * 6.0, z * 6.0) * 0.12, z)
	kit.define_shape("ground", kit.meshes.create_grid(120, 100, shape))
	kit.put("ground", "soil", Transform3D.IDENTITY, SOIL)
	var row := 0
	var z := -20.0
	while z > -75.0:
		var x := -25.0 if z > -60.0 else -2.6
		while x < -(-25.0 if z > -60.0 else -2.6):
			_lay_cobble(Vector3(x + 0.25 * (row % 2), 0, z))
			x += kit.random.randf_range(0.4, 0.62)
		z -= 0.42
		row += 1


func _lay_cobble(at: Vector3) -> void:
	var wear := _hills.get_noise_2d(at.x * 5.0, at.z * 5.0)
	if wear < -0.22 or kit.random.randf() < 0.05:
		return
	var size := Vector3(kit.random.randf_range(0.4, 0.62), 0.16, kit.random.randf_range(0.34, 0.47))
	var spot := Vector3(at.x, ground(at.x, at.z) + kit.random.randf_range(-0.035, 0.005) + wear * 0.12, at.z)
	var basis := Basis(Vector3.UP, kit.random.randf_range(-0.2, 0.2)) * Basis.from_scale(size)
	kit.put("cobble", "cobble", Transform3D(basis, spot), kit.vary(COBBLE.darkened(clampf(0.25 - wear * 1.6, 0.0, 0.6)), 0.32))


func _build_far_land() -> void:
	for layer: Array in [[105.0, 170.0, 4.0, 9.0, ROCK, "soil"], [230.0, 420.0, 6.0, 22.0, FAR_ROCK, "peak"], [520.0, 900.0, 16.0, 66.0, FAR_ROCK, "peak"]]:
		var near: float = layer[0]
		var far: float = layer[1]
		var shape := func(across: float, along: float) -> Vector3:
			var z := -lerpf(far, near, along)
			var x := lerpf(-1.0, 1.0, across) * far * 0.85
			var ridge := 1.0 - absf(_hills.get_noise_2d(x * 340.0 / far + far, z * 340.0 / far)) * 2.4
			var rise := sin(PI * minf(along * 1.0, 1.0))
			return Vector3(x, layer[2] * 0.2 + rise * (layer[2] + maxf(ridge, 0.0) * (layer[3] - layer[2])) - 4.0, z)
		var key := "land_%d" % int(near)
		kit.define_shape(key, kit.meshes.create_grid(170, 40, shape))
		kit.put(key, layer[5], Transform3D.IDENTITY, layer[4])
	for index in 260:
		var z := -kit.random.randf_range(92.0, 150.0)
		var x := kit.random.randf_range(-0.75, 0.75) * -z
		if absf(x) < 7.0:
			continue
		_pine(Vector3(x, 1.0 + _hills.get_noise_2d(x, z) * 4.0 + (-z - 90.0) * 0.08, z), kit.random.randf_range(6.0, 13.0))


func _pine(at: Vector3, height: float) -> void:
	kit.beam(at, at + Vector3.UP * height, Vector2(0.3, 0.3), Color(0.1, 0.08, 0.07))
	for tier in 11:
		var level := (tier + 1.5) / 12.5
		var reach := height * 0.2 * (1.05 - level)
		for branch in 7:
			var angle := TAU * (branch + kit.random.randf()) / 7.0
			var out := Vector3(sin(angle), -0.45, cos(angle)) * reach * kit.random.randf_range(0.7, 1.2)
			var from := at + Vector3.UP * height * level
			kit.beam(from, from + out, Vector2(reach * 0.45, 0.09), Color(0.07, 0.1, 0.085), "leaf")


func _build_town_wall() -> void:
	var stops: Array[Vector2] = [Vector2(6.3, -56.5), Vector2(16.0, -60.0), Vector2(29.0, -68.0), Vector2(48.0, -76.0)]
	for side: float in [-1.0, 1.0]:
		for index in stops.size() - 1:
			var from := Vector2(stops[index].x * side + 1.1, stops[index].y)
			var to := Vector2(stops[index + 1].x * side + 1.1, stops[index + 1].y)
			_wall_piece(from, to)
			if index > 0:
				_wall_tower(from, index == 1 and side > 0.0)


func _wall_piece(from: Vector2, to: Vector2) -> void:
	var left := from if from.x < to.x else to
	var right := to if from.x < to.x else from
	var pieces := ceili(left.distance_to(right) / 5.0)
	for index in pieces:
		var a := left.lerp(right, float(index) / pieces)
		var b := left.lerp(right, float(index + 1) / pieces)
		var middle := (a + b) * 0.5
		var length := a.distance_to(b)
		kit.push(Vector3(middle.x, ground(middle.x, middle.y) - 0.6, middle.y), rad_to_deg(-atan2(b.y - a.y, b.x - a.x)))
		var half := length * 0.5
		kit.stones([Vector3(-half, 0, 0), Vector3(half, 0, 0), Vector3(half, 7.4, 0), Vector3(-half, 7.4, 0)], Vector3(0.62, 0.4, 0.36), TownMasonry.STONE.darkened(0.1))
		kit.push(Vector3(0, 7.4, 0.1))
		masonry.battlements(Vector2(length, 0.6), TownMasonry.STONE.darkened(0.1))
		kit.pop()
		if index % 2 == 0:
			props.torch(Vector3(0, 4.7, 0.2), 1.6)
		kit.pop()


func _wall_tower(at: Vector2, has_roof: bool) -> void:
	kit.push(Vector3(at.x, ground(at.x, at.y) - 0.5, at.y))
	masonry.round_wall(Vector2(2.2, 2.0), 10.2, Vector3(0.6, 0.4, 0.36), TownMasonry.STONE.darkened(0.08))
	masonry.round_battlements(Vector3(0, 10.2, 0), 2.2, TownMasonry.STONE)
	if has_roof:
		masonry.cone_roof(Vector3(0, 11.0, 0), 2.1, 4.4, TownMasonry.SLATE)
	kit.pane(Vector3(0.2, 7.4, 2.12), Vector2(0.4, 1.0), TownMasonry.CANDLE, 1.6)
	kit.pop()


func _build_castle() -> void:
	var at := Vector3(-22.0, 8.0, -150.0)
	for boulder in 160:
		var level := kit.random.randf()
		var angle := kit.random.randf_range(-PI, PI)
		var reach := lerpf(20.0, 9.0, level)
		kit.lump("soil", at + Vector3(sin(angle) * reach, (level - 1.0) * 15.0, cos(angle) * reach * 0.6), Vector3.ONE * kit.random.randf_range(4.0, 9.0), ROCK)
	kit.push(at)
	var towers := [[-8.0, 0.0, 1.9, 12.0], [-3.4, -1.5, 2.6, 19.0], [2.4, 0.5, 1.7, 14.0], [6.6, -0.5, 2.1, 10.0], [0.0, 2.0, 1.2, 11.0]]
	for tower: Array in towers:
		kit.push(Vector3(tower[0], 0, tower[1]))
		masonry.round_wall(Vector2(tower[2], tower[2] * 0.9), tower[3], Vector3(0.9, 0.6, 0.4), TownMasonry.DARK_STONE)
		masonry.cone_roof(Vector3(0, tower[3], 0), tower[2] * 1.2, tower[2] * 3.0, TownMasonry.SLATE.darkened(0.2))
		for slit in 3:
			if kit.random.randf() < 0.75:
				var height: float = tower[3] * (0.35 + slit * 0.24)
				kit.pane(Vector3(kit.random.randf_range(-0.5, 0.5), height, tower[2] + 0.35), Vector2(0.42, 0.95), TownMasonry.CANDLE, 3.0)
		kit.pop()
	kit.push(Vector3(-0.8, 0, 1.0))
	kit.stones([Vector3(-8, -1, 0), Vector3(8, -1, 0), Vector3(8, 7.5, 0), Vector3(-8, 7.5, 0)], Vector3(0.9, 0.6, 0.4), TownMasonry.DARK_STONE)
	kit.push(Vector3(0, 7.5, 0))
	masonry.battlements(Vector2(16.0, 0.6), TownMasonry.DARK_STONE)
	kit.pop()
	for index in 6:
		kit.pane(Vector3(index * 2.3 - 6.0, 4.4, 0.35), Vector2(0.55, 1.3), TownMasonry.CANDLE, 2.6)
	kit.pop()
	kit.pop()


func _build_houses() -> void:
	var houses := [
		[-19.5, -50.0, 34.0, 6.2, 0], [-26.5, -47.0, 40.0, 7.0, 1], [-15.8, -54.0, 8.0, 5.4, 1], [-31.0, -56.0, 30.0, 6.5, 0],
		[-22.5, -58.5, 14.0, 6.0, 1], [-24.5, -35.0, 58.0, 7.5, 0],
		[16.6, -52.5, -12.0, 5.6, 1], [21.5, -48.5, -34.0, 6.6, 0], [27.5, -45.0, -42.0, 7.0, 1], [23.5, -58.0, -18.0, 6.0, 0],
		[31.5, -55.0, -30.0, 6.4, 1], [24.0, -34.0, -58.0, 7.5, 1], [37.0, -64.0, -30.0, 6.4, 0], [-37.5, -65.0, 30.0, 6.4, 1],
	]
	for house: Array in houses:
		kit.push(Vector3(house[0], ground(house[0], house[1]) - 0.3, house[1]), house[2])
		_house(house[3], house[4] == 1)
		kit.pop()


func _house(width: float, is_front_gabled: bool) -> void:
	var plaster := kit.vary(TownMasonry.PLASTER.darkened(0.12), 0.3)
	var tile := TownMasonry.SLATE if kit.random.randf() < 0.55 else TownMasonry.RUST_TILE
	var deep := width * 0.95
	var lit: Array[int] = [kit.random.randi() % 2, 2 + kit.random.randi() % 2]
	kit.push(Vector3(0, 0, deep * 0.5))
	masonry.stone_wall(Vector2(width, 2.7), TownMasonry.STONE.darkened(0.1), [Rect2(-0.6, 0, 1.2, 2.5)])
	masonry.door(Vector3(0, 0.1, -0.05), Vector2(1.05, 1.9), TownMasonry.OLD_TIMBER.darkened(0.2))
	masonry.window(Vector3(-width * 0.3, 1.5, 0.2), Vector2(0.8, 0.9), TownMasonry.CANDLE, 1.5 * float(kit.random.randf() < 0.5))
	masonry.window(Vector3(width * 0.3, 1.5, 0.2), Vector2(0.8, 0.9), TownMasonry.CANDLE, 1.5 * float(kit.random.randf() < 0.5))
	kit.push(Vector3(0, 2.8, 0.3))
	masonry.timber_wall(Vector2(width + 0.3, 2.5), 4, plaster, lit)
	kit.pop()
	kit.pop()
	for side: float in [-1.0, 1.0]:
		kit.push(Vector3(side * (width * 0.5 + 0.15), 0, 0.1), side * 90.0)
		kit.stones([Vector3(-deep * 0.5, 0, -0.1), Vector3(deep * 0.5, 0, -0.1), Vector3(deep * 0.5, 2.8, -0.1), Vector3(-deep * 0.5, 2.8, -0.1)], Vector3(0.55, 0.34, 0.3), TownMasonry.STONE.darkened(0.1))
		kit.push(Vector3(0, 2.8, 0))
		masonry.timber_wall(Vector2(deep + 0.3, 2.5), 4, plaster, [kit.random.randi() % 4])
		kit.pop()
		kit.pop()
	kit.push(Vector3(0, 5.3, 0.1), 90.0 if is_front_gabled else 0.0)
	masonry.gable_roof(Vector3(width, width * 0.55, deep), 0.0, tile, 0.28)
	for side: float in [-1.0, 1.0]:
		kit.push(Vector3(side * width * 0.5, 0, 0), side * 90.0)
		masonry.gable_end(Vector2(deep, width * 0.54), plaster, 1.2 * float(kit.random.randf() < 0.5))
		kit.pop()
	kit.pop()
	masonry.chimney(Vector3(width * 0.25, 5.4, -0.8), Vector3(0.75, width * 0.6 + 1.0, 0.75), TownMasonry.STONE)


func _build_square() -> void:
	props.well(Vector3(4.5, 0, -34.5))
	_build_puddles()
	kit.light(Vector3(1.1, 3.0, -66.0), Color(0.55, 0.72, 0.85), 5.0, 20.0)
	props.lamp_post(Vector3(-5.2, 0, -39.0), 3.9, 0.0, true)
	props.lamp_post(Vector3(4.9, 0, -44.5), 3.9, 180.0, true)
	props.lamp_post(Vector3(-5.6, 0, -28.4), 3.9, 15.0)
	props.cart(Vector3(-13.2, 0, -28.2), 18.0)
	props.barrel(Vector3(-13.6, 0.9, -28.1), 0.8)
	props.sack(Vector3(-12.5, 0.9, -28.3), 0.6)
	props.crate(Vector3(12.0, 0, -28.0), 0.95, 24.0)
	props.crate(Vector3(13.2, 0, -28.4), 0.8, -8.0)
	props.crate(Vector3(12.3, 0.95, -28.1), 0.6, 50.0)
	props.barrel(Vector3(10.9, 0, -28.6), 1.0)
	props.bare_tree(Vector3(18.2, 0, -30.5), 9.5, 5)
	props.bare_tree(Vector3(-19.0, 0, -31.0), 9.0, 9)
	props.bare_tree(Vector3(-3.6, 0, -53.0), 5.5, 12)
	props.fence(Vector3(14.5, 0, -27.0), Vector3(22.0, 0, -28.0))
	props.fence(Vector3(-22.0, 0, -27.5), Vector3(-16.0, 0, -27.0))
	for spot: Vector3 in [Vector3(-17.5, 0, -29.0), Vector3(17.0, 0, -29.0), Vector3(5.4, 0, -51.0), Vector3(-6.4, 0, -36.0), Vector3(6.8, 0, -36.0), Vector3(15.5, 0, -26.5), Vector3(-15.0, 0, -26.5)]:
		props.grass(spot, 1.6, 170)
	for spot: Vector3 in [Vector3(-1.0, 0, -27.5), Vector3(5.0, 0, -28.5), Vector3(-7.0, 0, -29.5), Vector3(9.5, 0, -32.0)]:
		props.straw(spot, Vector2(2.2, 0.9), 120)
	_build_ruts()
	props.pillory(Vector3(5.7, 0, -30.6), -16.0)
	props.person(Vector3(2.4, 0, -46.0), 1.8, 170.0, 0)
	props.person(Vector3(3.2, 0, -46.4), 1.7, 190.0, 2)
	props.person(Vector3(-3.6, 0, -34.5), 1.8, 60.0, 2)


func _build_ruts() -> void:
	for pebble in 420:
		var spot := Vector3(kit.random.randf_range(-20.0, 20.0), 0.03, -kit.random.randf_range(22.0, 44.0))
		kit.lump("stone", spot, Vector3.ONE * kit.random.randf_range(0.06, 0.2), TownMasonry.DARK_STONE)
	for plank in 16:
		var from := Vector3(kit.random.randf_range(-18.0, 18.0), 0.09, -kit.random.randf_range(24.0, 36.0))
		var angle := kit.random.randf() * TAU
		kit.beam(from, from + Vector3(cos(angle), 0.0, sin(angle)) * kit.random.randf_range(0.5, 1.4), Vector2(0.16, 0.05), TownMasonry.OLD_TIMBER)


func _build_puddles() -> void:
	for spot: Vector4 in [Vector4(2.6, -30.0, 2.6, 1.0), Vector4(-6.6, -31.6, 2.2, 0.9), Vector4(7.2, -30.2, 2.4, 0.9), Vector4(1.6, -42.0, 2.0, 1.2), Vector4(-3.0, -26.0, 2.8, 0.8), Vector4(8.6, -25.6, 2.4, 0.7), Vector4(-9.5, -26.8, 2.0, 0.7), Vector4(0.6, -48.0, 1.5, 1.3)]:
		var basis := Basis(Vector3.UP, kit.random.randf() * TAU) * Basis.from_scale(Vector3(spot.z, 0.05, spot.w * 1.6))
		kit.put("lump", "water", Transform3D(basis, Vector3(spot.x, 0.045, spot.y)), Color(0.03, 0.035, 0.04))


func _build_sky() -> void:
	var dome := SphereMesh.new()
	dome.radius = 1500.0
	dome.height = 3000.0
	var node := MeshInstance3D.new()
	node.mesh = dome
	var material := ShaderMaterial.new()
	material.shader = SKY
	node.material_override = material
	node.position = Vector3(0, 11, 0)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kit.materials["sky"] = material
	kit.add_child(node)
