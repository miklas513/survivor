extends RefCounted

const TownKit := preload("res://tools/town/town_kit.gd")
const TownMasonry := preload("res://tools/town/town_masonry.gd")
const TownProps := preload("res://tools/town/town_props.gd")
const LAND := Rect2(-62.0, -46.0, 124.0, 84.0)

var kit: TownKit
var masonry: TownMasonry
var props: TownProps
var roads: Array[Dictionary] = []
var plazas: Array[Dictionary] = []
var trails: Array[Dictionary] = []
var occupied: Array[Vector3] = []
var river: PackedVector2Array
var river_width := 5.0
var soil_color := Color(0.29, 0.24, 0.18)
var grass_color := Color(0.2, 0.24, 0.12)
var road_color := Color(0.25, 0.22, 0.18)

var _noise := FastNoiseLite.new()


func _init(town_kit: TownKit, town_masonry: TownMasonry, town_props: TownProps) -> void:
	kit = town_kit
	masonry = town_masonry
	props = town_props
	_noise.frequency = 0.05
	_noise.fractal_octaves = 4


func add_road(stops: PackedVector2Array, width: float) -> void:
	roads.append({"stops": stops, "width": width})


func add_trail(stops: PackedVector2Array, width: float) -> void:
	trails.append({"stops": stops, "width": width})


func add_plaza(center: Vector2, radii: Vector2) -> void:
	plazas.append({"center": center, "radii": radii})


func get_road_share(at: Vector2) -> float:
	var ragged := _noise.get_noise_2dv(at * 6.0) * 1.3
	var share := _get_lane_share(roads, at, ragged, Vector2(1.0, 0.7))
	for plaza in plazas:
		var reach: float = ((at - plaza["center"]) / plaza["radii"]).length() + ragged * 0.12
		share = maxf(share, 1.0 - smoothstep(0.84, 1.08, reach))
	return share


func get_trail_share(at: Vector2) -> float:
	return _get_lane_share(trails, at, _noise.get_noise_2dv(at * 5.0) * 0.9, Vector2(0.6, 0.6))


func _get_lane_share(lanes: Array[Dictionary], at: Vector2, ragged: float, edge: Vector2) -> float:
	var share := 0.0
	for lane in lanes:
		var half: float = lane["width"] * 0.5
		var distance := get_distance(at, lane["stops"]) + ragged
		share = maxf(share, 1.0 - smoothstep(half - edge.x, half + edge.y, distance))
	return share


func get_distance(at: Vector2, stops: PackedVector2Array) -> float:
	var nearest := INF
	for index in stops.size() - 1:
		var point := Geometry2D.get_closest_point_to_segment(at, stops[index], stops[index + 1])
		nearest = minf(nearest, point.distance_to(at))
	return nearest


func is_free(at: Vector2, reach := 0.0) -> bool:
	for spot in occupied:
		if at.distance_to(Vector2(spot.x, spot.y)) < spot.z + reach:
			return false
	return river.is_empty() or get_distance(at, river) > river_width * 0.5 + 0.6 + reach


func build_ground(meadow_share: Callable) -> void:
	var shape := func(across: float, along: float) -> Vector3:
		var at := LAND.position + Vector2(across, along) * LAND.size
		var height := _noise.get_noise_2dv(at * 2.0) * 0.12
		if not river.is_empty():
			height -= smoothstep(river_width * 0.5 + 1.4, river_width * 0.5 - 1.2, get_distance(at, river)) * 1.6
		return Vector3(at.x, height - 0.05, at.y)
	var paint := func(point: Vector3) -> Color:
		var at := Vector2(point.x, point.z)
		var green: float = clampf(meadow_share.call(at) + _noise.get_noise_2dv(at * 3.0) * 0.9, 0.0, 1.0)
		var color := soil_color.lerp(grass_color, green)
		color = color * (1.0 + _noise.get_noise_2dv(at * 0.9 + Vector2(90, 0)) * 0.45)
		var mud := smoothstep(0.12, 0.34, _noise.get_noise_2dv(at * 1.6 + Vector2(40, 70)))
		color = color.lerp(soil_color.darkened(0.42), mud * 0.7)
		color = color.lerp(soil_color.lightened(0.06), get_trail_share(at) * 0.95)
		return color.lerp(road_color, get_road_share(at)).srgb_to_linear()
	kit.define_shape("overview_ground", kit.meshes.create_grid(300, 200, shape, paint))
	kit.put("overview_ground", "earth", Transform3D.IDENTITY, Color.WHITE)
	if not river.is_empty():
		_build_river()


func _build_river() -> void:
	for index in river.size() - 1:
		var from := river[index]
		var to := river[index + 1]
		var along_river := (to - from).normalized()
		var side := along_river.orthogonal() * (river_width * 0.5 + 0.9)
		var overlap := along_river * 0.8
		var corners: Array[Vector3] = []
		for corner: Vector2 in [from - side - overlap, to - side + overlap, to + side + overlap, from + side - overlap]:
			corners.append(Vector3(corner.x, -0.75, corner.y))
		if (corners[1] - corners[0]).cross(corners[3] - corners[0]).y < 0.0:
			corners.reverse()
		kit.sheet(corners, "river", Color(0.09, 0.13, 0.14))
		for stone in int(from.distance_to(to) * 1.6):
			var along := from.lerp(to, kit.random.randf())
			var bank := along + side.normalized() * (river_width * 0.5 + kit.random.randf_range(-0.2, 0.7)) * (1.0 if stone % 2 else -1.0)
			kit.lump("stone", Vector3(bank.x, -0.35, bank.y), Vector3.ONE * kit.random.randf_range(0.3, 1.0), Color(0.33, 0.33, 0.32))


func pave(area: Rect2, stone: Vector2, color: Color) -> void:
	var y := area.position.y
	while y < area.end.y:
		var x := area.position.x + kit.random.randf() * stone.x
		while x < area.end.x:
			var share := get_road_share(Vector2(x, y))
			var worn := smoothstep(0.1, 0.36, _noise.get_noise_2d(x * 3.0 + 200.0, y * 3.0))
			if kit.random.randf() < smoothstep(0.25, 0.85, share) * (0.985 - worn * 0.7) and is_free(Vector2(x, y), -0.5):
				var size := Vector3(stone.x * kit.random.randf_range(0.8, 1.15), 0.13, stone.y * kit.random.randf_range(0.85, 1.05))
				var basis := Basis(Vector3.UP, kit.random.randf_range(-0.14, 0.14)) * Basis.from_scale(size)
				var height := _noise.get_noise_2d(x * 2.0, y * 2.0) * 0.12 - 0.05 - (1.0 - share) * 0.05
				kit.put("cobble", "cobble", Transform3D(basis, Vector3(x, height + kit.random.randf_range(-0.03, 0.02), y)), kit.vary(color, 0.28))
			x += stone.x * kit.random.randf_range(1.0, 1.25)
		y += stone.y * 1.04


func scatter(area: Rect2, count: int, reach: float, place: Callable) -> void:
	for index in count:
		var at := area.position + Vector2(kit.random.randf(), kit.random.randf()) * area.size
		if is_free(at, reach) and get_road_share(at) < 0.1 and get_trail_share(at) < 0.3:
			place.call(Vector3(at.x, 0.0, at.y))


func leaf_tree(at: Vector3, height: float, color: Color) -> void:
	var lean := Vector3(kit.random.randf_range(-0.3, 0.3), 0, kit.random.randf_range(-0.3, 0.3))
	kit.beam(at, at + Vector3.UP * height * 0.6 + lean, Vector2(0.28, 0.28), Color(0.17, 0.13, 0.1))
	for clump in 34:
		var way := Vector3(kit.random.randfn(), kit.random.randfn() * 0.75, kit.random.randfn()).limit_length(1.7)
		var center := at + lean + Vector3.UP * height * 0.72 + way * height * 0.17
		var shade := lerpf(0.65, 1.3, clampf(way.y * 0.4 + 0.5, 0.0, 1.0))
		kit.lump("leaf", center, Vector3.ONE * height * kit.random.randf_range(0.1, 0.22), Color(color.r * shade, color.g * shade, color.b * shade))
	for leaf in 120:
		var way := Vector3(kit.random.randfn(), kit.random.randfn() * 0.75, kit.random.randfn()).normalized() * kit.random.randf_range(0.9, 2.0)
		var basis := Basis.from_euler(Vector3(kit.random.randf() * TAU, kit.random.randf() * TAU, 0)) * Basis.from_scale(Vector3.ONE * kit.random.randf_range(0.2, 0.42))
		kit.put("leaf", "leaf", Transform3D(basis, at + lean + Vector3.UP * height * 0.72 + way * height * 0.17), kit.vary(color.lightened(0.08), 0.35))


func field(center: Vector2, size: Vector2, yaw: float, color: Color) -> void:
	kit.push(Vector3(center.x, 0, center.y), yaw)
	var rows := int(size.y / 0.75)
	for row in rows:
		var z := (row + 0.5) * size.y / rows - size.y * 0.5
		kit.box("earth", Vector3(0, 0.02, z), Vector3(size.x, 0.22, 0.42), soil_color.darkened(0.2))
		for plant in int(size.x / 0.5):
			var x := (plant + kit.random.randf()) * 0.5 - size.x * 0.5
			kit.lump("leaf", Vector3(x, 0.22, z), Vector3(0.45, 0.42, 0.42) * kit.random.randf_range(0.6, 1.2), color)
	for side: float in [-1.0, 1.0]:
		props.fence(Vector3(-size.x * 0.5 - 0.5, 0, side * (size.y * 0.5 + 0.5)), Vector3(size.x * 0.5 + 0.5, 0, side * (size.y * 0.5 + 0.5)), 0.9)
		props.fence(Vector3(side * (size.x * 0.5 + 0.5), 0, -size.y * 0.5 - 0.5), Vector3(side * (size.x * 0.5 + 0.5), 0, size.y * 0.5 + 0.5), 0.9)
	kit.pop()


func rampart(from: Vector2, to: Vector2, size: Vector2, color: Color) -> void:
	var middle := (from + to) * 0.5
	var length := from.distance_to(to)
	var half := Vector2(length, size.y) * 0.5
	kit.push(Vector3(middle.x, 0, middle.y), rad_to_deg(-(to - from).angle()))
	masonry.four_walls(Vector3(length, size.x, size.y), Vector3(0.62, 0.4, 0.34), color)
	kit.stones([Vector3(-half.x, size.x, half.y), Vector3(half.x, size.x, half.y), Vector3(half.x, size.x, -half.y), Vector3(-half.x, size.x, -half.y)], Vector3(0.6, 0.5, 0.2), color.lightened(0.08))
	kit.push(Vector3(0, size.x, -half.y + 0.25))
	masonry.battlements(Vector2(length, 0.5), color)
	kit.pop()
	kit.pop()


func round_tower(at: Vector2, radius: float, height: float, color: Color, roof: Color) -> void:
	kit.push(Vector3(at.x, 0, at.y))
	masonry.round_wall(Vector2(radius * 1.06, radius), height, Vector3(0.6, 0.4, 0.36), color)
	deck(Vector3(0, height, 0), radius)
	masonry.round_battlements(Vector3(0, height, 0), radius, color)
	if roof.a > 0.0:
		masonry.cone_roof(Vector3(0, height + 1.0, 0), radius * 1.05, radius * 1.9, roof)
	kit.pop()


func deck(at: Vector3, radius: float) -> void:
	for board in int(radius * 2.0 / 0.3):
		var x := (board + 0.5) * 0.3 - radius
		var length := sqrt(maxf(radius * radius - x * x, 0.0)) * 2.0
		kit.box("wood", at + Vector3(x, 0.05, 0), Vector3(0.28, 0.12, length), Color(0.3, 0.25, 0.2))


func crowd(center: Vector2, spread: Vector2, count: int) -> void:
	for index in count:
		var at := center + Vector2(kit.random.randf_range(-1, 1), kit.random.randf_range(-1, 1)) * spread
		if is_free(at, 0.3):
			props.person(Vector3(at.x, 0, at.y), kit.random.randf_range(1.6, 1.85), kit.random.randf() * 360.0, kit.random.randi() % 3)


func grass_patch(at: Vector3) -> void:
	var tone := kit.vary(grass_color.lightened(0.05), 0.25)
	for blade in 22:
		var spot := at + Vector3(kit.random.randfn() * 0.45, 0.05, kit.random.randfn() * 0.45)
		var euler := Vector3(kit.random.randf_range(-1.35, -0.7), kit.random.randf() * TAU, 0)
		var basis := Basis.from_euler(euler) * Basis.from_scale(Vector3(0.09, kit.random.randf_range(0.22, 0.42), 1))
		kit.put("leaf", "leaf", Transform3D(basis, spot), kit.vary(tone, 0.2))


func pine(at: Vector3, height: float) -> void:
	kit.beam(at, at + Vector3.UP * height, Vector2(0.3, 0.3), Color(0.1, 0.08, 0.07))
	for tier in 11:
		var level := (tier + 1.5) / 12.5
		var reach := height * 0.2 * (1.05 - level)
		for branch in 7:
			var angle := TAU * (branch + kit.random.randf()) / 7.0
			var out := Vector3(sin(angle), -0.45, cos(angle)) * reach * kit.random.randf_range(0.7, 1.2)
			var from := at + Vector3.UP * height * level
			kit.beam(from, from + out, Vector2(reach * 0.45, 0.09), Color(0.11, 0.155, 0.12), "leaf")


func debris(at: Vector3) -> void:
	for piece in 5:
		var spot := at + Vector3(kit.random.randfn() * 0.5, 0.03, kit.random.randfn() * 0.5)
		kit.lump("stone", spot, Vector3.ONE * kit.random.randf_range(0.08, 0.3), Color(0.32, 0.31, 0.29))
