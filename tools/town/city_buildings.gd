extends RefCounted

const TownKit := preload("res://tools/town/town_kit.gd")
const TownMasonry := preload("res://tools/town/town_masonry.gd")
const TownProps := preload("res://tools/town/town_props.gd")
const TownPlaces := preload("res://tools/town/town_places.gd")
const TownLand := preload("res://tools/town/town_land.gd")
const STONE := TownMasonry.STONE
const DARK_STONE := TownMasonry.DARK_STONE
const ROCK := Color(0.33, 0.325, 0.315)
const TIMBER := TownMasonry.TIMBER
const OLD_TIMBER := TownMasonry.OLD_TIMBER
const PALE_WOOD := Color(0.42, 0.33, 0.22)
const IRON := TownMasonry.IRON
const CANDLE := TownMasonry.CANDLE
const SLATE := TownMasonry.SLATE
const RUST_TILE := TownMasonry.RUST_TILE
const THATCH := Color(0.33, 0.27, 0.16)
const COAL := Color(0.06, 0.06, 0.065)
const EMBER := Color(1.0, 0.36, 0.08)
const BANNER := Color(0.4, 0.08, 0.07)
const ORE := Color(0.36, 0.2, 0.12)
const NO_ROOF := Color(0, 0, 0, 0)

var kit := TownKit.new()
var masonry := TownMasonry.new(kit)
var props := TownProps.new(kit)
var places := TownPlaces.new(kit, masonry, props)
var land := TownLand.new(kit, masonry, props)


func build_site() -> void:
	var half := Vector2(4.2, 3.2)
	for clod in 130:
		var spot := Vector2(kit.random.randf_range(-1.0, 1.0), kit.random.randf_range(-1.0, 1.0)) * half * 1.05
		var size := Vector3(1.0, 0.16, 0.8) * kit.random.randf_range(0.5, 1.5)
		kit.lump("earth", Vector3(spot.x, 0.02, spot.y), size, Color(0.3, 0.23, 0.16))
	for side: float in [-1.0, 1.0]:
		for end: float in [-1.0, 1.0]:
			var stake := Vector3(side * half.x, 0, end * half.y)
			kit.beam(stake, stake + Vector3(0, 1.3, 0), Vector2(0.2, 0.2), PALE_WOOD)
			kit.box("cloth", stake + Vector3(0, 1.25, 0), Vector3(0.3, 0.22, 0.3), BANNER)
		_rope(Vector3(-half.x, 0.9, side * half.y), Vector3(half.x, 0.9, side * half.y))
		_rope(Vector3(side * half.x, 0.9, -half.y), Vector3(side * half.x, 0.9, half.y))
	_planks(Vector3(-1.9, 0, 0.9), Vector3(3.0, 0.9, 1.1), 12.0)
	_cut_blocks(Vector3(1.9, 0, -0.8), 3, 2)
	props.barrel(Vector3(2.6, 0, 1.7), 0.9)
	kit.beam(Vector3(-0.2, 0, -1.9), Vector3(-0.2, 2.2, -1.9), Vector2(0.18, 0.18), TIMBER)
	kit.box("wood", Vector3(-0.2, 1.75, -1.78), Vector3(1.7, 0.85, 0.1), PALE_WOOD)


func build_castle(look: int) -> void:
	match look:
		1:
			_motte()
		2:
			_keep(Vector3(0, 0, -3.0), Vector3(6.2, 8.2, 5.8), false)
			_bailey(7.4, 4.6, false)
			_village([[-8.6, 7.2, 24.0, 4.4, 0], [8.8, 7.0, -20.0, 4.4, 1]])
		3:
			_keep(Vector3(0, 0, -3.4), Vector3(7.6, 12.4, 6.8), true)
			_bailey(9.2, 5.6, true)
			_village(
				[
					[-9.8, 8.2, 20.0, 4.6, 0], [-4.4, 9.6, 6.0, 4.2, 1],
					[4.6, 9.6, -6.0, 4.2, 0], [10.0, 8.0, -20.0, 4.6, 1]
				]
			)


func build_sawmill(look: int) -> void:
	match look:
		1:
			_open_shed(Vector3(5.4, 2.8, 4.2), THATCH)
			_saw_bench(Vector3(0, 0, 0.6))
			_logs(Vector3(-5.4, 0, 1.6), 3, 0.62, 3.6)
			_planks(Vector3(4.6, 0, 2.4), Vector3(2.6, 0.9, 1.2), -14.0)
			props.person(Vector3(1.9, 0, 3.4), 1.8, 210.0, 0)
		2:
			_plank_house(Vector3(6.2, 3.4, 5.4), 3.4, THATCH.darkened(0.1))
			kit.push(Vector3(5.4, 0, 0.6))
			_open_shed(Vector3(4.2, 2.6, 4.0), THATCH)
			_saw_bench(Vector3(0, 0, 0.4))
			kit.pop()
			_logs(Vector3(-5.6, 0, 1.8), 4, 0.68, 4.2)
			_planks(Vector3(1.6, 0, 4.8), Vector3(3.0, 1.3, 1.2), 4.0)
			_planks(Vector3(-2.2, 0, 4.7), Vector3(2.6, 0.8, 1.1), -8.0)
			props.person(Vector3(6.2, 0, 3.8), 1.8, 190.0, 1)
		3:
			_mill_house(Vector3(7.6, 3.0, 6.2))
			_water_wheel(Vector3(-4.7, 2.3, 0.4), 2.9)
			kit.push(Vector3(6.6, 0, 0.9))
			_open_shed(Vector3(4.8, 3.0, 4.8), SLATE)
			_saw_bench(Vector3(0, 0, 0.6))
			kit.pop()
			_logs(Vector3(9.4, 0, 5.6), 4, 0.72, 4.4)
			_planks(Vector3(1.4, 0, 5.4), Vector3(3.2, 1.7, 1.3), 3.0)
			_planks(Vector3(5.0, 0, 5.8), Vector3(3.0, 1.1, 1.2), -6.0)
			_crane(Vector3(-2.2, 0, 6.0), 4.2, 60.0)
			props.person(Vector3(3.4, 0, 6.9), 1.8, 190.0, 1)


func build_quarry(look: int) -> void:
	_cliff(1 + look, 8.0 + look * 2.4, 3.2 + look * 0.5)
	match look:
		1:
			_cut_blocks(Vector3(-2.6, 0, 3.0), 3, 2)
			props.cart(Vector3(2.9, 0, 3.4), 20.0)
			props.person(Vector3(0.4, 0, 2.2), 1.8, 170.0, 0)
		2:
			_crane(Vector3(3.4, 0, 2.6), 5.2, 150.0)
			_cut_blocks(Vector3(-4.2, 0, 3.6), 4, 3)
			_cut_blocks(Vector3(0.0, 0, 4.4), 3, 1)
			props.cart(Vector3(4.6, 0, 5.2), 12.0)
			props.person(Vector3(-0.9, 0, 2.6), 1.8, 170.0, 0)
			props.person(Vector3(1.6, 0, 5.6), 1.8, 20.0, 1)
		3:
			_crane(Vector3(4.6, 0, 2.6), 6.4, 150.0)
			_crane(Vector3(-4.9, 0, 2.4), 5.4, 30.0)
			_cut_blocks(Vector3(-1.2, 0, 3.4), 4, 3)
			_cut_blocks(Vector3(-4.8, 0, 6.0), 4, 2)
			kit.push(Vector3(7.4, 0, 6.2), -18.0)
			_stone_hut(Vector3(4.2, 2.5, 3.6), 2.3, SLATE)
			kit.pop()
			props.cart(Vector3(1.9, 0, 6.3), 6.0)
			for worker: Vector3 in [Vector3(1.8, 0, 3.6), Vector3(-2.6, 0, 6.2), Vector3(3.6, 0, 7.6)]:
				props.person(worker, 1.8, 170.0, 1)


func build_mine(look: int) -> void:
	_hill(7.4 + look * 2.2, 3.4 + look * 1.3)
	var front := 1.9 + look * 0.5
	match look:
		1:
			_portal(Vector3(0, 0, front), 1.0, false)
			_rails(Vector3(0, 0, front + 0.4), 3.2)
			_ore_cart(Vector3(0, 0, front + 2.6))
			_heap(Vector3(2.9, 0, front + 1.8), 1.0, 40, ORE)
		2:
			_portal(Vector3(-1.2, 0, front), 1.15, true)
			_rails(Vector3(-1.2, 0, front + 0.4), 4.0)
			_ore_cart(Vector3(-1.2, 0, front + 3.2))
			_head_frame(Vector3(3.4, 0, front + 1.4), 5.6, false)
			_heap(Vector3(-4.6, 0, front + 2.0), 1.3, 70, ORE)
			props.crate(Vector3(1.4, 0, front + 3.0), 0.95, 14.0)
			props.person(Vector3(0.5, 0, front + 4.0), 1.8, 190.0, 1)
		3:
			_portal(Vector3(-3.4, 0, front), 1.25, true)
			_rails(Vector3(-3.4, 0, front + 0.4), 4.6)
			_ore_cart(Vector3(-3.4, 0, front + 3.4))
			_head_frame(Vector3(2.0, 0, front + 1.6), 7.6, true)
			kit.push(Vector3(6.9, 0, front + 2.2))
			places.build_hearth(Vector3.ZERO)
			masonry.chimney(Vector3(0.0, 2.6, -1.1), Vector3(1.5, 4.2, 1.4), DARK_STONE)
			kit.pop()
			_heap(Vector3(-6.9, 0, front + 2.2), 1.6, 110, ORE)
			_heap(Vector3(0.4, 0, front + 4.4), 0.9, 36, COAL)
			props.crate(Vector3(4.4, 0, front + 4.2), 1.0, 14.0)
			props.person(Vector3(5.2, 0, front + 3.9), 1.85, 120.0, 1)
			props.person(Vector3(-1.5, 0, front + 4.2), 1.8, 190.0, 0)


func build_storehouse(look: int) -> void:
	match look:
		1:
			_plank_house(Vector3(4.6, 2.5, 4.0), 2.5, THATCH)
			_goods(Vector3(3.3, 0, 2.2), 1)
		2:
			_granary(Vector3(6.6, 2.8, 5.6), 2.5, RUST_TILE)
			_goods(Vector3(4.6, 0, 2.6), 2)
			_goods(Vector3(-4.7, 0, 3.0), 1)
		3:
			_warehouse()
			_goods(Vector3(7.2, 0, 3.2), 3)
			_goods(Vector3(-7.0, 0, 3.8), 2)
			props.cart(Vector3(-1.6, 0, 6.6), 8.0)
			props.person(Vector3(1.6, 0, 6.2), 1.8, 190.0, 1)
			props.person(Vector3(3.2, 0, 6.6), 1.8, 250.0, 0)


func build_kiln(look: int) -> void:
	match look:
		1:
			_charcoal_mound(Vector3(0.4, 0, 0), 2.5)
			_logs(Vector3(-4.3, 0, 1.4), 3, 0.5, 2.6)
			_heap(Vector3(3.7, 0, 2.2), 0.8, 30, COAL)
			props.person(Vector3(-1.5, 0, 2.9), 1.8, 150.0, 0)
		2:
			_charcoal_mound(Vector3(-4.0, 0, 0.8), 2.4)
			_oven(Vector3(1.6, 0, -0.4), 2.1)
			_logs(Vector3(5.2, 0, 0.6), 4, 0.5, 2.8)
			_heap(Vector3(-0.8, 0, 3.4), 1.0, 50, COAL)
			_open_wagon(Vector3(4.2, 0, 4.0))
			props.person(Vector3(1.0, 0, 3.6), 1.8, 190.0, 0)
		3:
			for oven: Vector2 in [Vector2(-5.0, 0.6), Vector2(0.0, -0.4), Vector2(5.0, 0.6)]:
				_oven(Vector3(oven.x, 0, oven.y), 2.2)
			masonry.chimney(Vector3(-2.5, 0, -2.0), Vector3(1.4, 7.4, 1.4), DARK_STONE)
			masonry.chimney(Vector3(2.5, 0, -2.0), Vector3(1.4, 7.4, 1.4), DARK_STONE)
			_logs(Vector3(-7.9, 0, 3.4), 4, 0.5, 2.8)
			_heap(Vector3(-2.6, 0, 4.4), 1.2, 70, COAL)
			_heap(Vector3(2.9, 0, 4.6), 1.0, 50, COAL)
			_open_wagon(Vector3(6.8, 0, 4.6))
			props.person(Vector3(0.1, 0, 4.0), 1.8, 190.0, 1)
			props.person(Vector3(4.4, 0, 3.9), 1.8, 210.0, 0)


func _rope(from: Vector3, to: Vector3) -> void:
	kit.beam(from, to, Vector2(0.06, 0.06), Color(0.5, 0.42, 0.28), "cloth")


func _planks(at: Vector3, size: Vector3, yaw: float) -> void:
	kit.push(at, yaw)
	var rows := maxi(2, roundi(size.y / 0.2))
	for row in rows:
		for board in 4:
			var z := ((board + 0.5) / 4.0 - 0.5) * size.z
			var shift := kit.random.randf_range(-0.12, 0.12)
			kit.box("wood", Vector3(shift, (row + 0.5) * 0.2, z), Vector3(size.x, 0.15, size.z / 4.3), PALE_WOOD)
	kit.pop()


func _cut_blocks(at: Vector3, columns: int, rows: int) -> void:
	kit.push(at, kit.random.randf_range(-14.0, 14.0))
	for row in rows:
		for column in columns - row:
			var x := (column - (columns - row - 1) * 0.5) * 1.15
			for deep in 2:
				kit.box("stone", Vector3(x, row * 0.72 + 0.35, deep * 0.95), Vector3(1.05, 0.68, 0.86), STONE.lightened(0.12))
	kit.pop()


func _logs(at: Vector3, count: int, thickness: float, length: float) -> void:
	for row in count:
		for column in count - row:
			var x := (column - (count - row - 1) * 0.5) * thickness
			var basis := Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3(thickness, length, thickness))
			var from := at + Vector3(x, (row * 0.86 + 0.5) * thickness, -length * 0.5 + kit.random.randf_range(-0.2, 0.2))
			kit.put("tube", "wood", Transform3D(basis, from), kit.vary(OLD_TIMBER, 0.25))
			var end := Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3(thickness * 0.84, 0.04, thickness * 0.84))
			kit.put("tube", "wood", Transform3D(end, from + Vector3(0, 0, length)), kit.vary(PALE_WOOD.lightened(0.15)))


func _heap(at: Vector3, radius: float, count: int, color: Color) -> void:
	for piece in count:
		var way := Vector2.from_angle(kit.random.randf() * TAU) * sqrt(kit.random.randf()) * radius
		var height := (radius - way.length()) * 0.75 * kit.random.randf()
		var size := Vector3.ONE * kit.random.randf_range(0.3, 0.55)
		kit.lump("stone", at + Vector3(way.x, height + 0.1, way.y), size, kit.vary(color, 0.3))


func _goods(at: Vector3, amount: int) -> void:
	for pile in amount:
		var spot := at + Vector3(kit.random.randf_range(-0.5, 0.5), 0, pile * 1.5 - amount * 0.5)
		props.crate(spot, 1.0, kit.random.randf_range(-20.0, 20.0))
		props.crate(spot + Vector3(0.1, 1.0, 0), 0.7, kit.random.randf_range(-20.0, 20.0))
		props.barrel(spot + Vector3(1.15, 0, 0.1), 1.05)
		props.sack(spot + Vector3(0.5, 0, 0.9), 0.8)


func _post(at: Vector3, height: float) -> void:
	kit.beam(at, at + Vector3.UP * height, Vector2(0.28, 0.28), TIMBER)
	kit.box("stone", at + Vector3(0, 0.12, 0), Vector3(0.5, 0.3, 0.5), STONE)


func _open_shed(size: Vector3, roof: Color) -> void:
	for side: float in [-1.0, 1.0]:
		for end: float in [-1.0, 1.0]:
			_post(Vector3(side * size.x * 0.46, 0, end * size.z * 0.46), size.y)
		kit.beam(
			Vector3(-size.x * 0.5, size.y, side * size.z * 0.46),
			Vector3(size.x * 0.5, size.y, side * size.z * 0.46),
			Vector2(0.26, 0.26),
			TIMBER
		)
	kit.push(Vector3(0, size.y, 0))
	masonry.gable_roof(Vector3(size.x, size.z * 0.42, size.z), 0.0, roof, 0.3)
	kit.pop()


func _plank_wall(size: Vector2, door: float) -> void:
	var boards := roundi(size.x / 0.26)
	for board in boards:
		var x := (board + 0.5) * size.x / boards - size.x * 0.5
		var foot := 2.3 if absf(x) < door * 0.5 else 0.0
		if size.y > foot:
			kit.box(
				"wood", Vector3(x, (foot + size.y) * 0.5, 0), Vector3(0.25, size.y - foot, 0.1), OLD_TIMBER.darkened(0.08)
			)
	for side: float in [-1.0, 1.0]:
		kit.beam(Vector3(side * size.x * 0.5, 0, 0.05), Vector3(side * size.x * 0.5, size.y, 0.05), Vector2(0.27, 0.27), TIMBER)


func _plank_gable(width: float, height: float) -> void:
	var boards := roundi(width / 0.26)
	for board in boards:
		var x := (board + 0.5) * width / boards - width * 0.5
		var tall := height * (1.0 - absf(x) / (width * 0.5))
		kit.box("wood", Vector3(x, tall * 0.5, 0), Vector3(0.25, tall, 0.1), OLD_TIMBER.darkened(0.08))


func _plank_house(size: Vector3, roof_height: float, roof: Color) -> void:
	for side in 4:
		var width := size.x if side % 2 == 0 else size.z
		var deep := size.z if side % 2 == 0 else size.x
		kit.push(Vector3.ZERO, side * 90.0)
		kit.push(Vector3(0, 0, deep * 0.5))
		_plank_wall(Vector2(width, size.y), 1.7 if side == 0 else 0.0)
		kit.pop()
		kit.pop()
	kit.box("plaster", Vector3(0, 1.1, size.z * 0.5 - 0.5), Vector3(2.0, 2.2, 0.1), Color(0.07, 0.05, 0.04))
	kit.light(Vector3(0, 1.5, size.z * 0.5), CANDLE, 2.0, 5.0)
	kit.push(Vector3(0, size.y, 0), 90.0)
	masonry.gable_roof(Vector3(size.z, roof_height, size.x), 0.0, roof, 0.3)
	kit.pop()
	kit.push(Vector3(0, size.y, size.z * 0.5))
	_plank_gable(size.x, roof_height)
	kit.pop()
	props.hanging_lantern(Vector3(1.25, size.y - 0.1, size.z * 0.5 + 0.05), 0.7, 1.8)


func _stone_hut(size: Vector3, roof_height: float, roof: Color) -> void:
	var door: Array[Rect2] = [Rect2(-0.65, 0, 1.3, 2.2)]
	kit.push(Vector3(0, 0, size.z * 0.5))
	masonry.stone_wall(Vector2(size.x, size.y), STONE, door)
	masonry.door(Vector3(0, 0.05, -0.05), Vector2(1.1, 1.8), OLD_TIMBER.darkened(0.2))
	masonry.window(Vector3(size.x * 0.33, 1.45, 0.2), Vector2(0.7, 0.8), CANDLE, 1.6)
	kit.pop()
	_stone_sides(size)
	kit.push(Vector3(0, size.y, 0))
	masonry.gable_roof(Vector3(size.x, roof_height, size.z), 0.0, roof, 0.22)
	kit.pop()
	masonry.chimney(Vector3(-size.x * 0.3, size.y, -0.5), Vector3(0.7, roof_height + 0.9, 0.7), STONE)


func _stone_sides(size: Vector3) -> void:
	for side: float in [-1.0, 1.0]:
		kit.push(Vector3(side * size.x * 0.5, 0, 0), side * 90.0)
		masonry.stone_wall(Vector2(size.z, size.y), STONE)
		kit.pop()


func _timber_storey(size: Vector3, base: float, plaster: Color) -> void:
	for side in 3:
		var angle := side * 90.0 - 90.0
		var width := size.x if side == 1 else size.z
		var deep := size.z if side == 1 else size.x
		kit.push(Vector3(0, base, 0), angle)
		kit.push(Vector3(0, 0, deep * 0.5))
		masonry.timber_wall(Vector2(width, size.y), roundi(width / 1.4), plaster, [0, 2])
		kit.pop()
		kit.pop()


func _gabled_front(size: Vector3, base: float, roof_height: float, roof: Color, plaster: Color) -> void:
	kit.push(Vector3(0, base, 0), 90.0)
	masonry.gable_roof(Vector3(size.z, roof_height, size.x), 0.0, roof, 0.25)
	kit.pop()
	kit.push(Vector3(0, base, size.z * 0.5))
	masonry.gable_end(Vector2(size.x, roof_height), plaster, 1.6)
	kit.pop()


func _stone_ground_floor(size: Vector3) -> void:
	var gate: Array[Rect2] = [Rect2(-1.3, 0, 2.6, size.y - 0.5)]
	kit.push(Vector3(0, 0, size.z * 0.5))
	masonry.stone_wall(Vector2(size.x, size.y), STONE, gate)
	masonry.door(Vector3(0, 0.05, -0.1), Vector2(2.2, size.y - 0.9), OLD_TIMBER)
	props.hanging_lantern(Vector3(-1.9, size.y - 0.3, 0.1), 0.7, 2.0)
	kit.pop()
	_stone_sides(size)


func _granary(size: Vector3, storey: float, roof: Color) -> void:
	var upper := Vector3(size.x + 0.4, storey, size.z + 0.4)
	var plaster := TownMasonry.PLASTER
	_stone_ground_floor(size)
	_timber_storey(upper, size.y, plaster)
	_gabled_front(upper, size.y + storey, size.x * 0.58, roof, plaster)
	kit.beam(
		Vector3(0, size.y + storey + 2.6, size.z * 0.5), Vector3(0, size.y + storey + 2.6, size.z * 0.5 + 1.7),
		Vector2(0.2, 0.2), TIMBER
	)
	_rope(
		Vector3(0, size.y + storey + 2.5, size.z * 0.5 + 1.5), Vector3(0, size.y + 0.6, size.z * 0.5 + 1.5)
	)
	props.sack(Vector3(0, size.y - 0.2, size.z * 0.5 + 1.5), 0.9)


func _warehouse() -> void:
	kit.push(Vector3(-3.0, 0, 0))
	_granary(Vector3(6.4, 3.2, 6.6), 2.8, SLATE)
	kit.pop()
	kit.push(Vector3(3.6, 0, -0.6))
	_granary(Vector3(6.2, 3.0, 6.0), 2.4, RUST_TILE)
	kit.pop()
	masonry.chimney(Vector3(0.3, 5.6, -1.6), Vector3(0.9, 4.2, 0.9), STONE)


func _mill_house(size: Vector3) -> void:
	var upper := Vector3(size.x + 0.3, 2.7, size.z + 0.3)
	_stone_ground_floor(size)
	_timber_storey(upper, size.y, TownMasonry.PLASTER.darkened(0.1))
	_gabled_front(upper, size.y + upper.y, 4.2, SLATE, TownMasonry.PLASTER.darkened(0.1))
	masonry.chimney(Vector3(2.4, 5.4, -1.6), Vector3(0.9, 4.4, 0.9), STONE)


func _water_wheel(at: Vector3, radius: float) -> void:
	kit.push(at, 90.0)
	for side: float in [-0.5, 0.5]:
		props.wheel(Vector3(0, 0, side), radius)
	for paddle in 14:
		var out := Vector2.from_angle(TAU * paddle / 14.0) * radius
		kit.beam(Vector3(out.x, out.y, -0.7), Vector3(out.x, out.y, 0.7), Vector2(0.5, 0.1), PALE_WOOD)
	kit.beam(Vector3(0, 0, -1.2), Vector3(0, 0, 1.4), Vector2(0.35, 0.35), TIMBER)
	kit.pop()
	kit.box("water", Vector3(at.x, -0.1, at.z), Vector3(1.9, 0.3, radius * 2.7), Color(0.05, 0.09, 0.11))
	for side: float in [-1.0, 1.0]:
		kit.box("stone", Vector3(at.x + side * 1.05, 0.1, at.z), Vector3(0.4, 0.6, radius * 2.7), STONE)


func _saw_bench(at: Vector3) -> void:
	kit.push(at)
	kit.box("wood", Vector3(0, 0.95, 0), Vector3(3.2, 0.14, 1.0), PALE_WOOD)
	for side: float in [-1.3, 1.3]:
		for end: float in [-0.35, 0.35]:
			kit.beam(Vector3(side, 0, end), Vector3(side, 0.9, end), Vector2(0.16, 0.16), TIMBER)
	var disc := Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3(1.5, 0.06, 1.5))
	kit.put("tube", "metal", Transform3D(disc, Vector3(0.3, 1.1, 0.05)), Color(0.45, 0.46, 0.48))
	var trunk := Basis(Vector3.BACK, PI * 0.5) * Basis.from_scale(Vector3(0.5, 2.6, 0.5))
	kit.put("tube", "wood", Transform3D(trunk, Vector3(0.0, 1.25, 0.3)), OLD_TIMBER)
	props.straw(Vector3(0.4, 0, 0.8), Vector2(1.0, 0.5), 60)
	kit.pop()


func _crane(at: Vector3, height: float, yaw: float) -> void:
	kit.push(at, yaw)
	for side: float in [-1.0, 1.0]:
		for end: float in [-1.0, 1.0]:
			kit.beam(Vector3(side * 0.9, 0, end * 0.9), Vector3(side * 0.15, height, end * 0.15), Vector2(0.2, 0.2), TIMBER)
	var tip := Vector3(0, height + 1.5, height * 0.75)
	kit.beam(Vector3(0, height * 0.75, -1.0), tip, Vector2(0.26, 0.26), OLD_TIMBER)
	kit.beam(Vector3(0, height, 0), tip, Vector2(0.08, 0.08), IRON, "metal")
	_rope(tip, tip - Vector3(0, height * 0.9, 0))
	kit.box("stone", tip - Vector3(0, height * 0.9 + 0.3, 0), Vector3(0.95, 0.7, 0.9), STONE.lightened(0.12))
	props.wheel(Vector3(1.0, 1.2, 0), 1.0, 90.0)
	kit.pop()


func _cliff(levels: int, width: float, deep: float) -> void:
	for level in levels:
		var share := 1.0 - level * 0.16
		var wide := width * share
		var back := -deep * 0.5 - level * 1.15
		var count := maxi(4, roundi(wide / 1.5))
		for block in count:
			var along := (block + 0.5) / count * 2.0 - 1.0
			var z := back + along * along * deep * 0.95
			var size := Vector3(wide / count * 1.25, 1.9, 2.6) * kit.random.randf_range(0.88, 1.14)
			var turn := Vector3(0, along * -0.7 + kit.random.randf_range(-0.14, 0.14), 0)
			kit.box("stone", Vector3(along * wide * 0.5, level * 1.6 + 0.6, z), size, ROCK, turn)
			if kit.random.randf() < 0.6:
				kit.lump("stone", Vector3(along * wide * 0.52, level * 1.6 + 0.2, z + 1.5), Vector3.ONE * 0.9, ROCK)
	for stone in 46:
		var spot := Vector3(kit.random.randf_range(-0.5, 0.5) * width, 0.05, kit.random.randf_range(0.0, deep * 1.3))
		kit.lump("stone", spot, Vector3.ONE * kit.random.randf_range(0.15, 0.5), ROCK.lightened(0.06))


func _hill(width: float, height: float) -> void:
	for stone in 90:
		var angle := kit.random.randf() * TAU
		var reach := sqrt(kit.random.randf())
		var rise := height * (1.0 - reach * reach) * 0.85
		var at := Vector3(cos(angle) * reach * width * 0.5, rise * 0.55, sin(angle) * reach * width * 0.3 - 1.0)
		var size := Vector3(2.6, 1.0 + rise, 2.4) * kit.random.randf_range(0.8, 1.15)
		kit.lump("stone", at, size, ROCK.lerp(Color(0.16, 0.19, 0.11), 0.55 * kit.random.randf()))
	for bush in 26:
		var angle := kit.random.randf() * TAU
		var reach := kit.random.randf() * 0.75
		var rise := height * (1.0 - reach * reach)
		var at := Vector3(cos(angle) * reach * width * 0.5, rise, sin(angle) * reach * width * 0.3 - 1.2)
		kit.lump("leaf", at, Vector3.ONE * kit.random.randf_range(0.5, 1.0), Color(0.14, 0.19, 0.09))


func _portal(at: Vector3, size: float, is_stone: bool) -> void:
	kit.push(at)
	kit.enlarge(size)
	kit.box("plaster", Vector3(0, 1.3, 0.05), Vector3(2.5, 2.6, 0.2), Color(0.03, 0.025, 0.02))
	if is_stone:
		masonry.door(Vector3(0, -3.0, 0.0), Vector2(0.4, 0.4), IRON)
		for side: float in [-1.0, 1.0]:
			for level in 6:
				kit.box("stone", Vector3(side * 1.5, level * 0.36 + 0.18, 0.3), Vector3(0.62, 0.34, 0.8), STONE.lightened(0.1))
		masonry.arch(Vector3(0, 2.1, 0.3), 1.25, 0.6, 0.5, 0.85, STONE.lightened(0.1))
	else:
		for side: float in [-1.0, 1.0]:
			kit.beam(Vector3(side * 1.45, 0, 0.35), Vector3(side * 1.2, 2.7, 0.35), Vector2(0.36, 0.36), OLD_TIMBER)
		kit.beam(Vector3(-1.8, 2.75, 0.35), Vector3(1.8, 2.75, 0.35), Vector2(0.4, 0.4), OLD_TIMBER)
	kit.light(Vector3(0, 1.5, 0.5), CANDLE, 2.4, 4.0)
	props.torch(Vector3(2.0, 2.2, 0.5), 2.2)
	kit.pop()


func _rails(from: Vector3, length: float) -> void:
	for tie in roundi(length / 0.5):
		kit.box("wood", from + Vector3(0, 0.05, tie * 0.5), Vector3(1.5, 0.1, 0.22), OLD_TIMBER)
	for side: float in [-0.5, 0.5]:
		kit.beam(from + Vector3(side, 0.15, -0.2), from + Vector3(side, 0.15, length), Vector2(0.09, 0.1), IRON, "metal")


func _ore_cart(at: Vector3) -> void:
	kit.push(at)
	kit.box("wood", Vector3(0, 0.75, 0), Vector3(1.3, 0.8, 1.7), OLD_TIMBER.darkened(0.1))
	for level: float in [0.45, 1.1]:
		kit.box("metal", Vector3(0, level, 0), Vector3(1.38, 0.1, 1.78), IRON)
	for side: float in [-0.55, 0.55]:
		for end: float in [-0.5, 0.5]:
			props.wheel(Vector3(side, 0.3, end), 0.28, 90.0)
	_heap(Vector3(0, 1.05, 0), 0.6, 26, ORE)
	kit.pop()


func _head_frame(at: Vector3, height: float, has_roof: bool) -> void:
	kit.push(at)
	for side: float in [-1.0, 1.0]:
		for end: float in [-1.0, 1.0]:
			kit.beam(Vector3(side * 1.5, 0, end * 1.3), Vector3(side * 0.8, height, end * 0.7), Vector2(0.28, 0.28), OLD_TIMBER)
		for level: float in [0.3, 0.62]:
			var wide := lerpf(1.5, 0.8, level)
			kit.beam(Vector3(-wide, height * level, side * lerpf(1.3, 0.7, level)), Vector3(wide, height * level, side * lerpf(1.3, 0.7, level)), Vector2(0.18, 0.18), TIMBER)
		kit.beam(Vector3(side * -1.5, 0, 1.3), Vector3(side * 1.05, height * 0.62, 0.95), Vector2(0.16, 0.16), TIMBER)
	props.wheel(Vector3(0, height + 0.2, 0.9), 1.1)
	_rope(Vector3(1.05, height + 0.2, 0.9), Vector3(1.05, 0.3, 0.9))
	kit.box("plaster", Vector3(0, 0.05, 0), Vector3(1.9, 0.1, 1.7), Color(0.03, 0.03, 0.03))
	if has_roof:
		kit.push(Vector3(0, height + 1.3, 0))
		masonry.gable_roof(Vector3(2.4, 1.5, 2.2), 0.0, SLATE, 0.1)
		kit.pop()
	kit.pop()


func _charcoal_mound(at: Vector3, radius: float) -> void:
	for piece in 150:
		var angle := kit.random.randf() * TAU
		var level := kit.random.randf()
		var out := radius * sqrt(1.0 - level * level)
		var spot := at + Vector3(cos(angle) * out, level * radius * 0.85, sin(angle) * out)
		kit.lump("earth", spot, Vector3.ONE * kit.random.randf_range(0.7, 1.05), Color(0.13, 0.11, 0.09))
	for crack in 20:
		var angle := kit.random.randf_range(0.1, PI - 0.1)
		var out := Vector3(cos(angle), 0.0, sin(angle)) * (radius + 0.28)
		var size := Vector3(0.28, 0.2, 0.24)
		kit.put("lump", "flame", Transform3D(Basis.from_scale(size), at + out + Vector3(0, kit.random.randf() * 0.5 + 0.15, 0)), EMBER, 2.2)
	kit.light(at + Vector3(0, 0.6, radius + 0.9), EMBER, 4.0, 6.0)
	kit.put("pot", "stone", Transform3D(Basis.from_scale(Vector3(0.7, 0.7, 0.7)), at + Vector3(0, radius * 0.95, 0)), COAL)
	kit.chimneys.append(kit.to_world(at + Vector3(0, radius + 0.7, 0)))


func _oven(at: Vector3, radius: float) -> void:
	kit.push(at)
	var bricks := Color(0.33, 0.24, 0.19)
	var is_open := func(angle: float, level := 0.0) -> bool:
		return (angle < 0.42 or angle > TAU - 0.42) and level < 1.7
	masonry.round_wall(Vector2(radius, radius * 0.94), 2.0, Vector3(0.45, 0.28, 0.3), bricks, is_open)
	kit.push(Vector3(0, 2.0, 0))
	masonry.round_wall(Vector2(radius * 0.94, radius * 0.6), 1.3, Vector3(0.42, 0.26, 0.3), bricks)
	kit.push(Vector3(0, 1.3, 0))
	masonry.round_wall(Vector2(radius * 0.6, radius * 0.24), 0.6, Vector3(0.36, 0.24, 0.3), bricks)
	kit.pop()
	kit.pop()
	kit.put("pot", "stone", Transform3D(Basis.from_scale(Vector3(1.1, 0.8, 1.1)), Vector3(0, 3.8, 0)), DARK_STONE)
	kit.box("plaster", Vector3(0, 0.9, radius - 0.9), Vector3(1.9, 1.8, 0.1), Color(0.1, 0.03, 0.01))
	for tongue in 9:
		var foot := Vector3(kit.random.randf_range(-0.6, 0.6), 0.1, radius - 0.6)
		var tall := kit.random.randf_range(0.6, 1.3)
		kit.put("flame", "flame", Transform3D(Basis.from_scale(Vector3(0.34, tall, 0.3)), foot), EMBER, 2.4)
	kit.light(Vector3(0, 1.0, radius + 0.7), EMBER, 6.0, 8.0)
	kit.chimneys.append(kit.to_world(Vector3(0, 4.6, 0)))
	kit.pop()


func _open_wagon(at: Vector3) -> void:
	props.cart(at, 10.0)
	_heap(at + Vector3(0, 0.95, 0), 0.65, 34, COAL)


func _motte() -> void:
	kit.lump("earth", Vector3(0, -0.2, -2.6), Vector3(12.0, 3.4, 9.6), Color(0.17, 0.18, 0.1))
	kit.push(Vector3(0, 1.3, -2.6))
	_stone_hut(Vector3(5.2, 3.0, 4.6), 0.4, OLD_TIMBER)
	_timber_storey(Vector3(5.8, 2.7, 5.2), 3.0, TownMasonry.PLASTER)
	_gabled_front(Vector3(5.8, 2.7, 5.2), 5.7, 3.3, THATCH, TownMasonry.PLASTER)
	kit.pop()
	for stake in 44:
		var angle := TAU * (stake + 0.5) / 44.0
		var at := Vector3(sin(angle) * 7.6, 0, cos(angle) * 6.0 - 1.8)
		if absf(at.x) < 1.5 and at.z > 0.0:
			continue
		var top := at + Vector3(0, kit.random.randf_range(2.1, 2.6), 0)
		kit.beam(at, top, Vector2(0.55, 0.5), OLD_TIMBER)
		kit.beam(top - Vector3(0, 0.1, 0), top + Vector3(0, 0.45, 0), Vector2(0.28, 0.26), PALE_WOOD)
	for side: float in [-1.0, 1.0]:
		props.torch(Vector3(side * 1.7, 2.3, 4.3), 2.4)
	props.guard(Vector3(1.9, 0, 5.3), 0.0)


func _keep(at: Vector3, size: Vector3, has_spires: bool) -> void:
	kit.push(at)
	masonry.four_walls(size, Vector3(0.62, 0.4, 0.34), STONE)
	for level in int(size.y / 3.4):
		for column: float in [-0.27, 0.0, 0.27]:
			var height := level * 3.2 + 3.4
			if height < size.y - 0.9:
				masonry.window(Vector3(column * size.x, height, size.z * 0.5 + 0.12), Vector2(0.75, 1.25), CANDLE, 2.0)
	_lid(size)
	for side: float in [-1.0, 1.0]:
		for end: float in [-1.0, 1.0]:
			var corner := Vector2(side * size.x * 0.5, end * size.z * 0.5)
			land.round_tower(corner, 1.25, size.y + 1.4, STONE, SLATE if has_spires else NO_ROOF)
	if has_spires:
		kit.push(Vector3(0, size.y, 0))
		_stone_hut(Vector3(4.4, 2.6, 3.8), 3.4, SLATE)
		kit.pop()
	props.banner(Vector3(0, size.y - 0.4, size.z * 0.5 + 0.35), Vector2(1.5, 3.2), BANNER)
	kit.pop()


func _lid(size: Vector3) -> void:
	var half := Vector2(size.x, size.z) * 0.5
	kit.stones(
		[
			Vector3(-half.x, size.y, half.y), Vector3(half.x, size.y, half.y),
			Vector3(half.x, size.y, -half.y), Vector3(-half.x, size.y, -half.y)
		],
		Vector3(0.6, 0.5, 0.2), STONE.lightened(0.06)
	)
	for side in 4:
		var width := size.x if side % 2 == 0 else size.z
		var deep := size.z if side % 2 == 0 else size.x
		kit.push(Vector3(0, size.y, 0), side * 90.0)
		kit.push(Vector3(0, 0, deep * 0.5 - 0.2))
		masonry.battlements(Vector2(width, 0.45), STONE)
		kit.pop()
		kit.pop()


func _bailey(half: float, front: float, has_spires: bool) -> void:
	var wall := Vector2(3.4, 1.3) if has_spires else Vector2(2.8, 1.1)
	var roof := SLATE if has_spires else NO_ROOF
	for side: float in [-1.0, 1.0]:
		var gate := Vector2(side * 1.9, front)
		var corner := Vector2(side * half, front - 0.6)
		var back := Vector2(side * half, -7.4)
		var spans: Array[Array] = [[gate, corner], [corner, back]]
		for span in spans:
			if side > 0.0:
				land.rampart(span[0], span[1], wall, STONE)
			else:
				land.rampart(span[1], span[0], wall, STONE)
		land.round_tower(corner, 1.7, wall.x + 1.9, STONE, roof)
		land.round_tower(back, 1.6, wall.x + 1.9, STONE, roof)
		land.round_tower(gate, 1.25, wall.x + 2.4, STONE, roof)
	masonry.arch(Vector3(0, 1.9, front), 1.1, 0.7, 0.7, 1.3, STONE.lightened(0.08))
	kit.box("stone", Vector3(0, wall.x + 0.3, front), Vector3(2.8, 1.0, 1.2), STONE)
	kit.light(Vector3(0, 1.6, front + 0.8), CANDLE, 3.4, 6.0)
	for side: float in [-1.0, 1.0]:
		props.torch(Vector3(side * 1.7, 2.2, front + 1.15), 2.2)
		props.guard(Vector3(side * 1.5, 0, front + 2.1), 0.0)
	_lit_yard()


func _lit_yard() -> void:
	for side: float in [-1.0, 1.0]:
		props.brazier(Vector3(side * 4.4, 0, 2.2), 1.2, 3.4)


func _village(houses: Array) -> void:
	for house: Array in houses:
		kit.push(Vector3(house[0], -0.2, house[1]), house[2])
		kit.enlarge(0.82)
		places.build_house(house[3], house[4] == 1)
		kit.pop()
