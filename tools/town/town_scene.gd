extends RefCounted

const TownKit := preload("res://tools/town/town_kit.gd")
const TownMasonry := preload("res://tools/town/town_masonry.gd")
const TownProps := preload("res://tools/town/town_props.gd")
const TownPlaces := preload("res://tools/town/town_places.gd")
const TownLand := preload("res://tools/town/town_land.gd")
const NO_ROOF := Color(0, 0, 0, 0)
const COBBLE := Color(0.37, 0.355, 0.34)
const WALL_HEIGHT := 5.2
const PLACES := {
	"tavern": {"id": 1, "at": Vector3(-22.0, 0, 0.5), "yaw": 14.0},
	"kennel": {"id": 2, "at": Vector3(-14.6, 0, 14.6), "yaw": 12.0},
	"city_gate": {"id": 3, "at": Vector3(0, 0, -8.5), "yaw": 0.0},
	"mage_tower": {"id": 4, "at": Vector3(20.5, 0, -3.5), "yaw": -6.0},
	"forge": {"id": 5, "at": Vector3(17.5, 0, 14.0), "yaw": -10.0},
	"notice_board": {"id": 6, "at": Vector3(0, 0, 9.0), "yaw": 0.0, "size": 1.5},
}
const MARKED_HOUSES := {"town_hall": {"id": 7, "house": 4}, "market": {"id": 8, "house": 1}}
const STALL_SIZE := 1.05
const MARKET_STALLS := [
	[Vector3(-14.7, 0, -0.1), 5.0, TownPlaces.MARKET_RED], [Vector3(-10.7, 0, 0.0), -5.0, TownPlaces.MARKET_GREEN],
]
const HOUSES := [
	[-31.5, -6.5, 22.0, 5.2, 0], [-12.5, -5.5, 6.0, 4.8, 1], [-32.0, 9.5, 34.0, 5.4, 1], [-27.5, 18.5, 18.0, 5.4, 0],
	[11.5, -6.5, -8.0, 4.8, 0], [30.5, -5.5, -20.0, 5.4, 1], [32.0, 5.0, -28.0, 5.2, 0], [28.8, 16.5, -20.0, 5.6, 1],
]

var kit := TownKit.new()
var masonry := TownMasonry.new(kit)
var props := TownProps.new(kit)
var places := TownPlaces.new(kit, masonry, props)
var land := TownLand.new(kit, masonry, props)


func build() -> TownKit:
	_plan()
	land.build_ground(_get_meadow_share)
	land.pave(Rect2(-37, -14, 74, 52), Vector2(0.35, 0.3), COBBLE)
	_build_walls()
	for place: String in PLACES:
		var spot: Dictionary = PLACES[place]
		kit.place = spot["id"]
		kit.push(spot["at"], spot["yaw"])
		kit.enlarge(spot.get("size", 1.0))
		places.call("build_" + place)
		if place == "city_gate":
			_close_gatehouse()
		kit.pop()
	kit.place = 0
	for house: Array in HOUSES:
		kit.place = _get_mark(house)
		kit.push(Vector3(house[0], -0.2, house[1]), house[2])
		_build_house(house[3], house[4] == 1)
		kit.pop()
	kit.place = 0
	_dress_streets()
	_plant()
	_set_up_market()
	kit.finish()
	return kit


func _set_up_market() -> void:
	kit.place = MARKED_HOUSES["market"]["id"]
	for stall: Array in MARKET_STALLS:
		kit.push(stall[0], stall[1])
		kit.enlarge(STALL_SIZE)
		places.build_stall(stall[2])
		kit.pop()
	kit.place = 0


func _get_mark(house: Array) -> int:
	for mark: Dictionary in MARKED_HOUSES.values():
		if HOUSES[mark["house"]] == house:
			return mark["id"]
	return 0


func _plan() -> void:
	land.river = PackedVector2Array([Vector2(-62, -21), Vector2(-40, -19.5), Vector2(-20, -23), Vector2(0, -21.5), Vector2(22, -24), Vector2(62, -20)])
	land.add_plaza(Vector2(0, 7.0), Vector2(9.0, 6.6))
	land.add_road([Vector2(0, 6), Vector2(0.4, -6), Vector2(0, -20), Vector2(3, -46)], 4.4)
	land.add_road([Vector2(-4, 6), Vector2(-13, 7.2), Vector2(-22, 8.4), Vector2(-28, 6.6), Vector2(-36, 3)], 3.4)
	land.add_road([Vector2(4, 6), Vector2(13, 5.2), Vector2(24, 5.6), Vector2(29, 9), Vector2(36, 11)], 3.4)
	land.add_road([Vector2(-5, 10), Vector2(-7, 18), Vector2(-13.5, 22.4), Vector2(-24, 24), Vector2(-36, 25)], 3.2)
	land.add_road([Vector2(5, 10), Vector2(8, 18), Vector2(16, 21.6), Vector2(26, 23), Vector2(36, 24)], 3.2)
	land.add_road([Vector2(0, 11), Vector2(0.6, 22), Vector2(-0.6, 40)], 3.4)
	land.add_trail([Vector2(-31, -3), Vector2(-28.6, 2), Vector2(-28, 6)], 1.8)
	land.add_trail([Vector2(-12.4, -2.6), Vector2(-11.4, 2), Vector2(-10, 6)], 1.7)
	land.add_trail([Vector2(11, -3.4), Vector2(10.6, 1), Vector2(9, 4.6)], 1.7)
	land.add_trail([Vector2(20, 1.2), Vector2(20.2, 5)], 2.2)
	land.add_trail([Vector2(29, -2), Vector2(26.8, 2), Vector2(25, 5)], 1.7)
	land.add_trail([Vector2(-26, 21.6), Vector2(-25, 24)], 1.8)
	land.add_trail([Vector2(-28.6, 11.8), Vector2(-20, 13), Vector2(-17, 9)], 1.4)
	land.add_trail([Vector2(27, 19.6), Vector2(26, 23)], 1.8)
	for spot: Vector3 in [Vector3(0, -8.5, 6), Vector3(-22, 0.5, 5.6), Vector3(20.5, -3.5, 4.2), Vector3(-14.6, 14.6, 5.4), Vector3(17.5, 14, 6.4), Vector3(0, 9.0, 3.2)]:
		land.occupied.append(spot)
	for house: Array in HOUSES:
		land.occupied.append(Vector3(house[0], house[1], 4.0))


func _get_meadow_share(at: Vector2) -> float:
	var is_inside := at.y > -10.5 and absf(at.x) < 36.0
	return 0.5 if is_inside else 0.85


func _build_walls() -> void:
	var color := TownMasonry.STONE
	for side: float in [-1.0, 1.0]:
		var stops: Array[Vector2] = [Vector2(6.0, -10.0), Vector2(20.0, -12.0), Vector2(33.0, -11.0), Vector2(38.5, -1.0), Vector2(39.0, 12.0), Vector2(36.0, 26.0), Vector2(34.0, 40.0)]
		for index in stops.size() - 1:
			var from := Vector2(stops[index].x * side, stops[index].y)
			var to := Vector2(stops[index + 1].x * side, stops[index + 1].y)
			if side > 0.0:
				land.rampart(from, to, Vector2(WALL_HEIGHT, 1.9), color)
			else:
				land.rampart(to, from, Vector2(WALL_HEIGHT, 1.9), color)
			var has_roof := (index + int(side > 0.0)) % 2 == 0
			land.round_tower(to, 2.2, 7.0, color, TownMasonry.SLATE if has_roof else NO_ROOF)
			land.occupied.append(Vector3(to.x, to.y, 3.0))
			land.occupied.append(Vector3((from.x + to.x) * 0.5, (from.y + to.y) * 0.5, 3.0))
			_light_wall(from, to, side)


func _light_wall(from: Vector2, to: Vector2, side: float) -> void:
	var middle := (from + to) * 0.5
	var inward := (to - from).orthogonal().normalized() * side
	var inner := middle - inward * 1.05
	kit.push(Vector3(inner.x, 0, inner.y), rad_to_deg(atan2(-inward.x, -inward.y)))
	props.torch(Vector3(0, 3.0, 0.1), 1.8)
	kit.pop()


func _close_gatehouse() -> void:
	land.deck(Vector3(-4.35, 10.7, 0), 2.5)
	kit.stones([Vector3(-2.6, 9.1, 1.0), Vector3(2.6, 9.1, 1.0), Vector3(2.6, 9.1, -2.4), Vector3(-2.6, 9.1, -2.4)], Vector3(0.6, 0.5, 0.2), TownMasonry.STONE)
	kit.push(Vector3(0, 9.2, -2.3))
	masonry.battlements(Vector2(5.2, 0.5), TownMasonry.STONE)
	kit.pop()


func _build_house(width: float, is_front_gabled: bool) -> void:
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


func _dress_streets() -> void:
	props.well(Vector3(-5.8, 0, 5.0))
	props.pillory(Vector3(6.2, 0, 5.2), -12.0)
	props.cart(Vector3(-11.0, 0, 3.8), 24.0)
	props.cart(Vector3(25.5, 0, 8.6), -160.0)
	for lamp: Vector4 in [Vector4(-7.6, 0, 9.6, 20), Vector4(7.8, 0, 9.4, 160), Vector4(-3.6, 0, 0.0, 0), Vector4(4.0, 0, 0.0, 180), Vector4(12.5, 0, 7.6, 180), Vector4(-27.0, 0, 10.4, 0), Vector4(28.2, 0, 6.8, 180), Vector4(-8.4, 0, 21.4, 180), Vector4(9.4, 0, 21.0, 0)]:
		props.lamp_post(Vector3(lamp.x, lamp.y, lamp.z), 3.7, lamp.w, absf(lamp.x) < 8.0)
	for spot: Vector3 in [Vector3(-9.4, 0, 1.0), Vector3(8.4, 0, 1.4), Vector3(25.5, 0, 0.8), Vector3(-29.0, 0, 13.4), Vector3(25.0, 0, 11.4)]:
		props.barrel(spot, 1.0)
		props.crate(spot + Vector3(1.1, 0, 0.2), 0.9, 20.0)
		props.sack(spot + Vector3(0.4, 0, 1.0))
	props.wood_pile(Vector3(-28.0, 0, -1.6), 7, 6, 10.0)
	land.crowd(Vector2(0, 5), Vector2(7, 5), 11)
	land.crowd(Vector2(-18, 8), Vector2(8, 1.0), 3)
	land.crowd(Vector2(18, 6), Vector2(9, 1.0), 3)
	for garden: Array in [[-7.6, -5.0, 3.4, 3.4], [6.5, 14.8, 3.0, 3.0], [33.0, 11.8, 4.0, 3.0], [-34.0, 1.5, 3.6, 4.0]]:
		land.field(Vector2(garden[0], garden[1]), Vector2(garden[2], garden[3]), 4.0, Color(0.2, 0.26, 0.12))
		land.occupied.append(Vector3(garden[0], garden[1], 2.6))
	_build_bridge()


func _build_bridge() -> void:
	for side: float in [-1.0, 1.0]:
		land.rampart(Vector2(side * 2.6 - 0.1, -25.0), Vector2(side * 2.6 + 0.1, -17.8), Vector2(0.9, 0.5), TownMasonry.STONE)
	kit.stones([Vector3(-2.4, 0.12, -17.6), Vector3(2.8, 0.12, -17.6), Vector3(2.8, 0.12, -25.2), Vector3(-2.4, 0.12, -25.2)], Vector3(0.6, 0.45, 0.3), TownMasonry.STONE)


func _plant() -> void:
	var inside := Rect2(-37, -9, 74, 49)
	land.scatter(inside, 2600, -0.6, land.grass_patch)
	land.scatter(inside, 460, -0.6, land.debris)
	land.scatter(inside, 26, 1.4, func(at: Vector3) -> void: land.leaf_tree(at, kit.random.randf_range(3.0, 4.4), Color(0.16, 0.2, 0.1)))
	land.scatter(inside, 7, 1.6, func(at: Vector3) -> void: props.bare_tree(at, kit.random.randf_range(4.0, 6.0), kit.random.randi()))
	for field: Array in [[-26.0, -29.0, 11.0, 7.0, 6.0], [-11.0, -30.0, 9.0, 7.0, -4.0], [14.0, -30.5, 11.0, 6.5, 5.0]]:
		land.field(Vector2(field[0], field[1]), Vector2(field[2], field[3]), field[4], Color(0.25, 0.25, 0.11))
		land.occupied.append(Vector3(field[0], field[1], 6.5))
	for area: Rect2 in [Rect2(-62, -45, 124, 30), Rect2(-62, -15, 20, 55), Rect2(42, -15, 20, 55)]:
		land.scatter(area, 170, 1.4, func(at: Vector3) -> void: land.pine(at, kit.random.randf_range(4.5, 8.0)))
		land.scatter(area, 900, 0.0, land.grass_patch)
