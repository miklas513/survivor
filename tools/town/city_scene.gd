extends RefCounted

const TownKit := preload("res://tools/town/town_kit.gd")
const CityBuildings := preload("res://tools/town/city_buildings.gd")
const COBBLE := Color(0.35, 0.33, 0.3)
const SITE := 0
const LAST_LOOK := 3
const PLOTS := {
	"castle": {"at": Vector3(0, 0, -6.5), "yaw": 0.0, "size": 1.0, "reach": 11.5},
	"sawmill": {"at": Vector3(-22.0, 0, 10.0), "yaw": 8.0, "size": 1.0, "reach": 8.0},
	"quarry": {"at": Vector3(21.0, 0, 11.5), "yaw": -6.0, "size": 1.0, "reach": 8.5},
	"mine": {"at": Vector3(21.5, 0, -10.5), "yaw": -6.0, "size": 1.0, "reach": 8.5},
	"kiln": {"at": Vector3(-21.0, 0, -9.0), "yaw": 6.0, "size": 1.0, "reach": 8.5},
	"storehouse": {"at": Vector3(0, 0, 16.0), "yaw": 0.0, "size": 1.0, "reach": 8.0},
}


func build_land() -> TownKit:
	var builder := CityBuildings.new()
	var land := builder.land
	var kit := builder.kit
	land.river = PackedVector2Array(
		[Vector2(-62, -30), Vector2(-42, -24), Vector2(-33, -8), Vector2(-32, 8), Vector2(-36, 22), Vector2(-34, 44)]
	)
	_lay_roads(builder)
	for plot: Dictionary in PLOTS.values():
		land.occupied.append(Vector3(plot["at"].x, plot["at"].z, plot["reach"]))
	land.build_ground(func(_at: Vector2) -> float: return 0.86)
	land.pave(Rect2(-37, -14, 74, 52), Vector2(0.35, 0.3), COBBLE)
	_plant(builder)
	kit.finish()
	return kit


func build_plot(id: String, look: int) -> TownKit:
	var builder := CityBuildings.new()
	var plot: Dictionary = PLOTS[id]
	var kit := builder.kit
	kit.random.seed = hash(id) + look
	kit.place = 1
	kit.push(plot["at"], plot["yaw"])
	kit.enlarge(plot["size"])
	if look == SITE:
		builder.build_site()
	else:
		builder.call("build_" + id, look)
	kit.pop()
	kit.finish()
	return kit


func _lay_roads(builder: CityBuildings) -> void:
	var land := builder.land
	land.add_plaza(Vector2(0, 5.5), Vector2(7.0, 3.6))
	land.add_road([Vector2(0, -2), Vector2(0, 6), Vector2(0.6, 12)], 3.6)
	land.add_road([Vector2(-5, 5.5), Vector2(-12, 4.4), Vector2(-20, 15.5), Vector2(-24, 24), Vector2(-24, 42)], 3.0)
	land.add_road([Vector2(5, 5.5), Vector2(12, 4.4), Vector2(20, 15.5), Vector2(25, 24), Vector2(26, 42)], 3.0)
	land.add_road([Vector2(-11, 4.4), Vector2(-17, -1.5), Vector2(-21, -4)], 2.6)
	land.add_road([Vector2(11, 4.4), Vector2(17, -1.5), Vector2(21, -5)], 2.6)
	land.add_road([Vector2(0, 18), Vector2(-0.6, 42)], 3.0)


func _plant(builder: CityBuildings) -> void:
	var land := builder.land
	var kit := builder.kit
	var meadow := Rect2(-46, -24, 92, 62)
	land.scatter(meadow, 4200, -1.0, land.grass_patch)
	land.scatter(meadow, 520, -0.6, land.debris)
	land.scatter(
		meadow, 30, 1.2,
		func(at: Vector3) -> void:
			land.leaf_tree(at, kit.random.randf_range(3.0, 4.6), Color(0.15, 0.2, 0.1))
	)
	for field: Array in [[-10.5, 27.0, 9.0, 6.0, 5.0], [11.5, 27.5, 9.0, 6.0, -6.0]]:
		land.field(Vector2(field[0], field[1]), Vector2(field[2], field[3]), field[4], Color(0.25, 0.25, 0.11))
		land.occupied.append(Vector3(field[0], field[1], 6.5))
	for area: Rect2 in [Rect2(-62, -46, 124, 26), Rect2(-62, -20, 24, 64), Rect2(36, -20, 26, 64)]:
		land.scatter(area, 190, 1.2, func(at: Vector3) -> void: land.pine(at, kit.random.randf_range(4.5, 8.0)))
		land.scatter(area, 700, 0.0, land.grass_patch)
