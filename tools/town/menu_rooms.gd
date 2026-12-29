extends RefCounted

const TownKit := preload("res://tools/town/town_kit.gd")
const TownMasonry := preload("res://tools/town/town_masonry.gd")
const TownProps := preload("res://tools/town/town_props.gd")
const TownPlaces := preload("res://tools/town/town_places.gd")
const MenuFurniture := preload("res://tools/town/menu_furniture.gd")
const STONE := TownMasonry.STONE
const DARK_STONE := TownMasonry.DARK_STONE
const TIMBER := TownMasonry.TIMBER
const OLD_TIMBER := TownMasonry.OLD_TIMBER
const IRON := TownMasonry.IRON
const STEEL := Color(0.4, 0.42, 0.45)
const BRASS := TownPlaces.BRASS
const OXBLOOD := TownPlaces.OXBLOOD
const EMBER := Color(1.0, 0.45, 0.15)
const COBBLE := Color(0.3, 0.29, 0.28)
const FIRE := preload("res://tools/town/room_fire.gdshader")
const CLOSE_UP := {
	"stone": {"noise_scale": 8.0, "contrast": 0.85, "bump": 0.55, "moss": 0.25, "wetness": 0.25},
	"wood": {"noise_scale": 15.0, "bump": 0.6, "cracks": 0.4},
	"plaster": {"noise_scale": 6.0, "bump": 0.35},
	"metal": {"noise_scale": 16.0, "base_metallic": 0.55, "base_roughness": 0.5},
	"cobble": {"noise_scale": 10.0},
}
const ROOMS := {
	"quests": {"moon": 0.55, "ambient": Color(0.4, 0.5, 0.66), "ambient_energy": 0.5},
	"equipment": {"moon": 0.0, "ambient": Color(0.5, 0.48, 0.5), "ambient_energy": 0.38},
	"boss_treasures": {"moon": 0.3, "ambient": Color(0.36, 0.48, 0.56), "ambient_energy": 0.5},
	"map_select": {"moon": 0.75, "ambient": Color(0.34, 0.47, 0.62), "ambient_energy": 0.42},
	"heroes": {"moon": 0.0, "ambient": Color(0.5, 0.46, 0.44), "ambient_energy": 0.38},
	"pets": {"moon": 0.6, "ambient": Color(0.42, 0.47, 0.54), "ambient_energy": 0.55},
	"haven": {"moon": 0.2, "ambient": Color(0.38, 0.5, 0.58), "ambient_energy": 0.42},
	"settings": {"moon": 0.35, "ambient": Color(0.42, 0.46, 0.55), "ambient_energy": 0.42},
}

var kit := TownKit.new()
var masonry := TownMasonry.new(kit)
var props := TownProps.new(kit)
var places := TownPlaces.new(kit, masonry, props)
var furniture := MenuFurniture.new(kit)


func build(room: String) -> TownKit:
	kit.random.seed = hash(room)
	_look_closer()
	call("build_" + room)
	kit.finish()
	return kit


func _look_closer() -> void:
	for surface: String in CLOSE_UP:
		for key: String in CLOSE_UP[surface]:
			kit.materials[surface].set_shader_parameter(key, CLOSE_UP[surface][key])
	kit.set_shader_value("has_exact_normals", true)


func build_quests() -> void:
	_pave(4.0)
	_wall(Vector2(14.0, 2.7), STONE.darkened(0.15), 0.0)
	for joist in 19:
		var x := (joist - 9) * 0.74
		kit.beam(Vector3(x, 2.78, -0.3), Vector3(x, 2.76, 0.62), Vector2(0.17, 0.19), TIMBER)
	kit.push(Vector3(0, 2.95, 0.42))
	masonry.timber_wall(Vector2(14.0, 2.75), 9, TownMasonry.PLASTER.darkened(0.3), [6])
	kit.pop()
	for side: float in [-1.0, 1.0]:
		props.hanging_lantern(Vector3(side * 4.6, 2.75, 0.1), 0.9, 2.4)
		kit.light(Vector3(side * 4.7, 1.6, 1.9), TownProps.FLAME, 0.8, 5.0)
	props.ivy(Vector3(-5.7, 0.0, 0.18), Vector2(0.9, 5.4), 900, Color(0.1, 0.14, 0.08))
	props.ivy(Vector3(5.9, 0.0, 0.18), Vector2(0.6, 3.0), 400, Color(0.1, 0.14, 0.08))
	props.barrel(Vector3(5.0, 0, 0.9), 1.05)
	props.barrel(Vector3(5.8, 0, 1.25), 0.95)
	props.crate(Vector3(-5.0, 0, 0.9), 0.85, 14.0)
	props.sack(Vector3(-4.2, 0, 1.1), 0.75)
	props.grass(Vector3(-5.6, 0, 1.4), 0.8, 120)
	for sheet in 5:
		var spot := Vector3([-5.5, -5.1, 5.35, 5.8, -5.75][sheet], [1.5, 0.95, 1.6, 1.95, 2.05][sheet], 0.24)
		places.pin_notice(spot, Basis.IDENTITY)


func build_equipment() -> void:
	_flagstones(4.5)
	_wall(Vector2(14.0, 6.2), DARK_STONE.lightened(0.04), 0.0)
	_ceiling(5.15)
	kit.push(Vector3(-1.72, 0, 0.35))
	_hearth()
	kit.pop()
	_tool_rack(Vector3(-0.7, 4.5, 0.3), 5.2)
	_tool_rack(Vector3(-5.6, 4.55, 0.3), 2.2)
	_shield(Vector3(5.35, 3.3, 0.3), OXBLOOD)
	_shield(Vector3(-5.6, 2.9, 0.3), Color(0.1, 0.13, 0.17))
	_blades(Vector3(5.0, 1.0, 0.45), 5)
	_anvil(Vector3(4.3, 0, 1.6))
	props.barrel(Vector3(-5.3, 0, 1.2), 1.1)
	props.crate(Vector3(5.7, 0, 1.0), 0.9, -10.0)
	for piece in 70:
		var spot := Vector3(-4.2 + kit.random.randfn(0.0, 0.35), kit.random.randf() * 0.4, 0.8 + kit.random.randfn(0.0, 0.25))
		kit.lump("stone", spot, Vector3.ONE * kit.random.randf_range(0.12, 0.26), Color(0.06, 0.06, 0.065))
	props.hanging_lantern(Vector3(0.1, 5.1, 0.2), 1.0, 2.6)
	props.hanging_lantern(Vector3(5.3, 5.1, 0.2), 0.9, 1.8)
	props.hanging_lantern(Vector3(-4.6, 5.1, 0.2), 0.8, 1.8)


func build_map_select() -> void:
	_pave(9.0)
	var is_gate := func(along: float, height: float) -> bool:
		var x := along - 7.0
		return absf(x) < 2.3 and (height < 2.6 or Vector2(x, height - 2.6).length() < 2.3)
	kit.stones(
		[Vector3(-7, 0, 0), Vector3(7, 0, 0), Vector3(7, 7, 0), Vector3(-7, 7, 0)], Vector3(0.58, 0.36, 0.4), STONE.darkened(0.34), is_gate
	)
	masonry.arch(Vector3(0, 2.6, 0.12), 2.25, 1.0, 0.5, 0.6, STONE.darkened(0.2))
	kit.box("plaster", Vector3(0, 3.0, -14.0), Vector3(30, 12, 0.1), Color(0.05, 0.07, 0.1))
	kit.sheet([Vector3(-9, -0.05, 0), Vector3(9, -0.05, 0), Vector3(9, 1.0, -14), Vector3(-9, 1.0, -14)], "earth", Color(0.11, 0.12, 0.1))
	for tree in 9:
		props.bare_tree(Vector3((tree - 4) * 0.95 + kit.random.randf_range(-0.3, 0.3), 0.3, -5.0 - (tree % 3) * 1.8), 4.2, tree * 7)
	kit.light(Vector3(0.6, 4.2, -7.0), Color(0.45, 0.6, 0.85), 6.0, 13.0)
	for bar in 11:
		var x := (bar - 5) * 0.45
		kit.beam(Vector3(x, 3.3, -0.25), Vector3(x, 5.2, -0.25), Vector2(0.1, 0.1), IRON, "metal")
		kit.put("flame", "metal", Transform3D(Basis.from_scale(Vector3(0.13, -0.3, 0.13)), Vector3(x, 3.32, -0.25)), IRON)
	for rail in 4:
		kit.beam(Vector3(-2.4, 3.6 + rail * 0.45, -0.2), Vector3(2.4, 3.6 + rail * 0.45, -0.2), Vector2(0.09, 0.09), IRON, "metal")
	for side: float in [-1.0, 1.0]:
		props.banner(Vector3(side * 5.25, 4.75, 0.35), Vector2(1.0, 2.3), OXBLOOD.darkened(0.45))
		_torch(Vector3(side * 4.35, 2.9, 0.25), 1.5)
		_torch(Vector3(side * 3.1, 4.0, 0.25), 0.9)
	_brazier(Vector3(4.6, 0, 1.6), 1.05)
	props.crate(Vector3(-4.95, 0, 0.9), 0.85, 12.0)
	props.crate(Vector3(-4.95, 0.85, 0.9), 0.6, -18.0)
	props.barrel(Vector3(-4.1, 0, 1.4), 0.95)
	furniture.table(Vector3(0, -0.4, 4.4), Vector3(7.6, 0.75, 1.5))
	kit.push(Vector3(0, 0.41, 4.4))
	furniture.sheet_of_paper(Vector3(0.3, 0, 0.1), Vector2(2.6, 1.2), 4.0, 0)
	furniture.sheet_of_paper(Vector3(-2.1, 0, 0.15), Vector2(1.3, 0.9), -14.0, 7)
	furniture.scroll(Vector3(2.4, 0, 0.1), 0.9, 20.0)
	furniture.scroll(Vector3(2.3, 0, 0.4), 0.8, -8.0)
	furniture.candle(Vector3(-2.95, 0, -0.2), 0.3, 1.2)
	furniture.candle(Vector3(1.9, 0, -0.3), 0.22, 0.8)
	kit.pop()


func build_heroes() -> void:
	_flagstones(6.0)
	_wall(Vector2(14.0, 1.7), DARK_STONE.lightened(0.06), 0.1)
	kit.push(Vector3(0, 1.7, 0.0))
	masonry.timber_wall(Vector2(14.0, 3.5), 8, TownMasonry.PLASTER.darkened(0.42), [])
	kit.pop()
	_ceiling(5.1)
	for side: float in [-1.0, 1.0]:
		kit.push(Vector3(side * 5.25, 0, 0.35))
		for level in 4:
			furniture.board(Vector3(0, 1.75 + level * 0.72, 0), 1.35)
		furniture.flasks(Vector3(-0.1, 1.79, 0), 1.1, 5)
		for mug in 3:
			furniture.mug(Vector3((mug - 1) * 0.4, 2.51, 0), 0.3)
		furniture.flasks(Vector3(0.1, 3.23, 0), 1.0, 4)
		for mug in 3:
			furniture.mug(Vector3((mug - 1) * 0.38, 3.95, 0), 0.26)
		furniture.candle(Vector3(-side * 0.55, 3.23, 0.1), 0.2, 0.9)
		kit.pop()
		furniture.chandelier(Vector3(side * 2.9, 5.0, 1.3), 0.6, 0.55)
		_tavern_table(side)
	for keg in 3:
		var turn := Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3(1.15, 0.9, 1.15))
		kit.put("keg", "wood", Transform3D(turn, Vector3(-1.4 + keg * 1.4, 2.6, 0.1)), OLD_TIMBER)
		kit.put("hoop", "metal", Transform3D(Basis.from_scale(Vector3.ONE * 1.0), Vector3(-1.4 + keg * 1.4, 2.6, 0.98)), IRON)
	_shield(Vector3(0, 4.35, 0.25), OXBLOOD)
	for tilt: float in [-1.0, 1.0]:
		kit.beam(Vector3(-0.95 * tilt, 3.75, 0.2), Vector3(0.95 * tilt, 4.95, 0.2), Vector2(0.09, 0.03), STEEL, "metal")
	kit.light(Vector3(0, 3.0, 2.4), TownProps.FLAME, 1.2, 7.0)


func _tavern_table(side: float) -> void:
	kit.push(Vector3(side * 3.5, -0.2, 3.0))
	furniture.table(Vector3.ZERO, Vector3(2.6, 0.95, 1.0))
	furniture.mug(Vector3(side * 0.3, 1.0, 0.1), 0.26)
	furniture.mug(Vector3(side * 0.95, 1.0, -0.1), 0.26)
	furniture.candle(Vector3(side * 0.62, 1.0, 0.0), 0.24, 1.3)
	furniture.flasks(Vector3(-side * 0.4, 1.0, 0), 0.4, 2)
	kit.pop()


func build_pets() -> void:
	kit.box("earth", Vector3(0, -0.12, 3.0), Vector3(15, 0.2, 6), Color(0.13, 0.1, 0.07))
	_wall(Vector2(14.0, 0.95), DARK_STONE, 0.0)
	for plank in 46:
		var x := (plank - 22.5) * 0.3
		kit.box("wood", Vector3(x, 3.1, 0), Vector3(0.285, 4.4, 0.09), OLD_TIMBER.darkened(0.28))
	for post: float in [-6.3, -4.2, -1.4, 1.4, 4.2, 6.3]:
		kit.beam(Vector3(post, 0, 0.25), Vector3(post, 5.2, 0.25), Vector2(0.27, 0.27), TIMBER)
		for side: float in [-1.0, 1.0]:
			kit.beam(Vector3(post, 4.2, 0.25), Vector3(post + side * 0.75, 4.95, 0.25), Vector2(0.15, 0.15), TIMBER)
	kit.beam(Vector3(-7, 3.75, 0.2), Vector3(7, 3.75, 0.2), Vector2(0.2, 0.2), TIMBER)
	_ceiling(5.15)
	for side: float in [-1.0, 1.0]:
		kit.box("plaster", Vector3(side * 5.25, 1.75, 0.12), Vector3(1.75, 2.9, 0.1), Color(0.02, 0.017, 0.015))
		furniture.bars(Vector3(side * 5.25, 0.3, 0.32), Vector2(1.8, 2.9), 8)
		for beast in 3:
			_eyes(Vector3(side * 5.25 + (beast - 1) * 0.5, [0.9, 1.9, 1.3][beast], 0.24), 0.05 + beast * 0.008)
		for hook in 3:
			furniture.chain(Vector3(side * (3.0 + hook * 0.35), 3.65, 0.42), 0.7 + hook * 0.4)
		props.hanging_lantern(Vector3(side * 4.2, 4.6, 0.35), 0.8, 2.6)
	_owl(Vector3(-0.15, 3.86, 0.3))
	_owl(Vector3(-1.05, 3.86, 0.3))
	props.hay_bale(Vector3(-4.3, 0, 1.9), 8.0)
	props.hay_bale(Vector3(-4.45, 0.58, 1.85), -6.0)
	props.hay_bale(Vector3(4.45, 0, 1.9), -12.0)
	props.sack(Vector3(3.6, 0, 2.2), 0.7)
	props.straw(Vector3(0, 0, 2.8), Vector2(6.0, 1.7), 900)
	kit.light(Vector3(0, 2.6, 2.4), TownProps.FLAME, 1.4, 7.0)


func _eyes(at: Vector3, size: float) -> void:
	for side: float in [-1.0, 1.0]:
		kit.put("lump", "flame", Transform3D(Basis.from_scale(Vector3(size * 1.3, size * 0.8, size)), at + Vector3(side * size * 1.6, 0, 0)), Color(1.0, 0.58, 0.12), 1.8)


func _owl(at: Vector3) -> void:
	var feathers := Color(0.2, 0.16, 0.12)
	kit.lump("leaf", at + Vector3(0, 0.24, 0), Vector3(0.3, 0.5, 0.28), feathers)
	kit.lump("leaf", at + Vector3(0, 0.53, 0.03), Vector3(0.28, 0.25, 0.25), feathers.lightened(0.05))
	for side: float in [-1.0, 1.0]:
		kit.beam(at + Vector3(side * 0.08, 0.6, 0), at + Vector3(side * 0.13, 0.73, 0), Vector2(0.05, 0.04), feathers, "leaf")
	_eyes(at + Vector3(0, 0.55, 0.15), 0.034)


func build_haven() -> void:
	_flagstones(6.0)
	_wall(Vector2(14.0, 6.2), DARK_STONE.lightened(0.05), 0.0)
	_ceiling(5.3)
	for side: float in [-1.0, 1.0]:
		furniture.bookcase(Vector3(side * 5.2, 0.2, 0.3), Vector2(1.5, 4.5), 7)
		furniture.bookcase(Vector3(side * 3.65, 0.2, 0.3), Vector2(1.45, 4.5), 7)
	places.build_pointed_window(Vector3(0, 3.6, 0.2), Vector2(1.5, 2.6), 1.7)
	for side: float in [-1.0, 1.0]:
		places.build_pointed_window(Vector3(side * 1.95, 3.5, 0.2), Vector2(0.75, 1.9), 1.2)
	_orrery(Vector3(0, 4.35, 1.2))
	for side: float in [-1.0, 1.0]:
		kit.push(Vector3(side * 3.55, -0.2, 3.0))
		furniture.table(Vector3.ZERO, Vector3(2.2, 0.95, 0.9))
		furniture.candle(Vector3(side * 0.35, 1.0, 0.0), 0.34, 1.6)
		furniture.candle(Vector3(side * 0.52, 1.0, 0.12), 0.2)
		furniture.skull(Vector3(side * 0.85, 1.0, 0.05), 0.28)
		furniture.flasks(Vector3(-side * 0.3, 1.0, -0.1), 0.7, 3)
		kit.pop()
	furniture.open_book(Vector3(2.75, 0.82, 3.2), Vector2(0.7, 0.45), 8.0)


func build_settings() -> void:
	_flagstones(5.0)
	_wall(Vector2(14.0, 6.2), STONE.darkened(0.32), 0.0)
	_ceiling(5.2)
	masonry.window(Vector3(-5.1, 3.2, 0.25), Vector2(1.3, 1.9), Color(0.3, 0.42, 0.6), 0.45)
	for level in 3:
		furniture.board(Vector3(5.15, 1.9 + level * 0.85, 0.35), 1.5)
	furniture.books(Vector3(5.1, 1.94, 0.35), 1.3)
	furniture.books(Vector3(5.3, 2.79, 0.35), 0.9)
	furniture.skull(Vector3(4.65, 2.79, 0.4), 0.26)
	for index in 4:
		furniture.scroll(Vector3(4.8 + index * 0.13, 3.64 + (index % 2) * 0.1, 0.35), 0.5, 80.0)
	furniture.flasks(Vector3(5.6, 3.64, 0.35), 0.4, 2)
	props.hanging_lantern(Vector3(3.6, 4.85, 0.2), 0.9, 1.8)
	kit.push(Vector3(0, -0.25, 3.4))
	furniture.table(Vector3.ZERO, Vector3(10.4, 0.95, 1.5))
	furniture.open_book(Vector3(0, 1.0, 0.25), Vector2(1.7, 0.9))
	furniture.candle(Vector3(-3.6, 1.0, 0.0), 0.42, 2.4)
	furniture.candle(Vector3(-3.4, 1.0, 0.16), 0.22)
	furniture.candle(Vector3(3.5, 1.0, -0.1), 0.3, 1.6)
	furniture.sheet_of_paper(Vector3(-2.2, 1.0, 0.2), Vector2(0.9, 0.65), 12.0, 7)
	furniture.sheet_of_paper(Vector3(2.3, 1.0, 0.25), Vector2(0.9, 0.65), -9.0, 6)
	furniture.flasks(Vector3(1.5, 1.0, -0.2), 0.3, 1)
	kit.pop()


func build_boss_treasures() -> void:
	_flagstones(6.0)
	_wall(Vector2(14.0, 6.2), DARK_STONE.darkened(0.05), 0.0)
	_ceiling(5.3)
	for bay in 4:
		var x := (bay - 1.5) * 3.5
		kit.box("plaster", Vector3(x, 1.95, 0.2), Vector3(1.95, 3.9, 0.12), Color(0.02, 0.02, 0.022))
		masonry.arch(Vector3(x, 3.1, 0.2), 0.95, 0.9, 0.34, 0.5, STONE.darkened(0.2))
		for level in 9:
			for side: float in [-1.0, 1.0]:
				kit.box("stone", Vector3(x + side * 1.12, level * 0.35 + 0.17, 0.2), Vector3(0.34, 0.33, 0.5), STONE.darkened(0.2))
		furniture.bars(Vector3(x, 0.05, 0.36), Vector2(1.9, 3.9), 8)
		furniture.chain(Vector3(x + 1.75, 4.9, 0.5), 1.1)
	for side: float in [-1.0, 1.0]:
		_torch(Vector3(side * 5.75, 3.0, 0.3), 1.6)
		_torch(Vector3(side * 1.75, 3.9, 0.3), 1.4)
		furniture.chest(Vector3(side * 4.2, 0, 1.9), 1.25, -side * 16.0, true)
		furniture.coins(Vector3(side * 3.6, 0.0, 2.7), Vector3(0.75, 0.26, 0.45), 420)
		kit.light(Vector3(side * 4.0, 1.5, 3.1), TownProps.FLAME, 1.6, 4.5)
	furniture.coins(Vector3(0, 0, 3.0), Vector3(2.2, 0.16, 0.5), 700)
	for side: float in [-1.0, 1.0]:
		furniture.skull(Vector3(side * 2.6, 0, 3.0), 0.28)

func _wall(size: Vector2, color: Color, depth: float) -> void:
	var half := size.x * 0.5
	kit.stones(
		[Vector3(-half, 0, depth), Vector3(half, 0, depth), Vector3(half, size.y, depth), Vector3(-half, size.y, depth)],
		Vector3(0.5, 0.31, 0.3), color
	)


func _pave(depth: float) -> void:
	kit.box("earth", Vector3(0, -0.16, depth * 0.5), Vector3(15, 0.2, depth), Color(0.1, 0.09, 0.08))
	for row in int(depth / 0.3):
		for column in 44:
			var at := Vector3((column - 22 + 0.5 * (row % 2)) * 0.33, -0.06 + kit.random.randf_range(-0.02, 0.02), row * 0.3)
			kit.put("cobble", "cobble", Transform3D(Basis.from_scale(Vector3(0.32, 0.18, 0.29)), at), kit.vary(COBBLE, 0.3))


func _flagstones(depth: float) -> void:
	kit.stones(
		[Vector3(-7, 0, depth), Vector3(7, 0, depth), Vector3(7, 0, 0), Vector3(-7, 0, 0)],
		Vector3(0.75, 0.5, 0.2), DARK_STONE.darkened(0.15)
	)


func _hearth() -> void:
	masonry.four_walls(Vector3(2.5, 0.95, 1.3), Vector3(0.36, 0.22, 0.25), DARK_STONE.lightened(0.05))
	kit.box("stone", Vector3(0, 0.98, 0.1), Vector3(2.8, 0.14, 1.7), DARK_STONE.lightened(0.08))
	kit.box("plaster", Vector3(0, 1.6, -0.25), Vector3(2.0, 1.4, 0.1), Color(0.03, 0.025, 0.02))
	for side: float in [-1.0, 1.0]:
		for level in 4:
			kit.box("stone", Vector3(side * 1.1, 1.2 + level * 0.28, 0.35), Vector3(0.36, 0.27, 0.8), DARK_STONE)
	masonry.arch(Vector3(0, 2.05, 0.65), 1.0, 0.35, 0.34, 0.4, DARK_STONE.lightened(0.08))
	var hood: Array[Vector3] = [Vector3(-1.4, 2.42, 0.85), Vector3(1.4, 2.42, 0.85), Vector3(0.7, 5.3, 0.1), Vector3(-0.7, 5.3, 0.1)]
	kit.stones(hood, Vector3(0.38, 0.24, 0.25), DARK_STONE)
	for coal in 260:
		var spot := Vector3(kit.random.randf_range(-0.85, 0.85), 1.06 + kit.random.randf() * 0.14, kit.random.randf_range(-0.1, 0.6))
		var heat := pow(kit.random.randf(), 2.0) * (1.0 - absf(spot.x) * 0.7)
		var basis := Basis(Vector3.UP, kit.random.randf() * TAU) * Basis.from_scale(Vector3.ONE * kit.random.randf_range(0.06, 0.15))
		if heat < 0.12:
			kit.put("lump", "stone", Transform3D(basis, spot), Color(0.05, 0.045, 0.045))
		else:
			kit.put("lump", "flame", Transform3D(basis, spot), Color(1.0, 0.16 + heat * 0.3, 0.02), heat * 1.6)
	for layer in 3:
		_fire(Vector3((layer - 1) * 0.32, 1.52, layer * 0.14), Vector2(1.15, 0.95 + layer * 0.12), layer * 11.0)
	kit.light(Vector3(0, 1.6, 0.8), EMBER, 4.0, 11.0, true)
	kit.light(Vector3(0, 1.4, 2.0), EMBER, 1.4, 8.0)


func _fire(at: Vector3, size: Vector2, seed_value: float) -> void:
	var flame := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = size
	flame.mesh = quad
	flame.position = kit.to_world(at)
	var material := ShaderMaterial.new()
	material.shader = FIRE
	material.set_shader_parameter("seed_value", seed_value)
	material.set_shader_parameter("strength", 0.75)
	flame.material_override = material
	kit.add_child(flame)


func _torch(at: Vector3, energy: float) -> void:
	kit.beam(at + Vector3(0, -0.45, 0.05), at + Vector3(0, 0.12, 0.3), Vector2(0.08, 0.08), TIMBER)
	kit.box("metal", at + Vector3(0, -0.12, 0.14), Vector3(0.18, 0.06, 0.22), IRON)
	kit.box("metal", at + Vector3(0, 0.12, 0.3), Vector3(0.15, 0.1, 0.15), IRON)
	_fire(at + Vector3(0, 0.36, 0.36), Vector2(0.42, 0.7), at.x * 3.0)
	kit.light(at + Vector3(0, 0.4, 0.7), EMBER.lerp(TownProps.FLAME, 0.5), energy, 7.0)


func _brazier(at: Vector3, height: float) -> void:
	for leg in 3:
		var angle := TAU * leg / 3.0
		var out := Vector3(sin(angle), 0, cos(angle))
		kit.beam(at + out * 0.42, at + out * 0.2 + Vector3.UP * height, Vector2(0.05, 0.05), IRON, "metal")
	kit.put("pot", "metal", Transform3D(Basis.from_scale(Vector3(0.75, 0.32, 0.75)), at + Vector3(0, height - 0.1, 0)), IRON)
	for layer in 2:
		_fire(at + Vector3(0, height + 0.5, 0.05 + layer * 0.15), Vector2(0.8, 0.85), layer * 7.0)
	kit.light(at + Vector3(0, height + 0.7, 0.4), EMBER.lerp(TownProps.FLAME, 0.4), 2.2, 9.0, true)


func _orrery(at: Vector3) -> void:
	kit.beam(at, at + Vector3(0, 1.0, 0), Vector2(0.025, 0.025), IRON, "metal")
	for tilt: float in [0.3, 1.0, 1.7]:
		var turn := Basis.from_euler(Vector3(tilt, tilt * 0.8, 0))
		var radius := 0.24 + tilt * 0.15
		for piece in 24:
			var from := Vector3(cos(TAU * piece / 24.0), sin(TAU * piece / 24.0), 0) * radius
			var to := Vector3(cos(TAU * (piece + 1.1) / 24.0), sin(TAU * (piece + 1.1) / 24.0), 0) * radius
			kit.beam(at + turn * from, at + turn * to, Vector2(0.035, 0.02), BRASS, "metal")
		kit.lump("metal", at + turn * Vector3(radius, 0, 0), Vector3.ONE * 0.11, BRASS)
	kit.put("lump", "flame", Transform3D(Basis.from_scale(Vector3.ONE * 0.15), at), TownPlaces.ARCANE, 2.5)
	kit.light(at + Vector3(0, 0, 0.5), TownPlaces.ARCANE, 0.8, 5.0)


func _ceiling(height: float) -> void:
	kit.box("wood", Vector3(0, height + 0.3, 2.0), Vector3(15, 0.1, 4.4), TIMBER.darkened(0.5))
	for beam in 9:
		var x := (beam - 4) * 1.55
		kit.beam(Vector3(x, height + 0.12, 0.0), Vector3(x, height + 0.12, 3.6), Vector2(0.26, 0.3), TIMBER)
	kit.beam(Vector3(-7, height - 0.12, 0.35), Vector3(7, height - 0.08, 0.35), Vector2(0.3, 0.32), TIMBER)


func _tool_rack(at: Vector3, width: float) -> void:
	kit.push(at)
	kit.beam(Vector3(0, 0.12, 0), Vector3(width, 0.1, 0), Vector2(0.13, 0.09), OLD_TIMBER)
	var count := roundi(width / 0.36)
	for index in count:
		var x := (index + 0.5) * width / count
		kit.beam(Vector3(x, 0.12, 0), Vector3(x, 0.13, 0.16), Vector2(0.03, 0.03), IRON, "metal")
		match index % 4:
			0:
				_hammer(Vector3(x, 0.1, 0.13))
			1:
				_tongs(Vector3(x, 0.1, 0.13))
			2:
				_horseshoe(Vector3(x, -0.06, 0.13))
			3:
				_file(Vector3(x, 0.1, 0.13))
	kit.pop()


func _hammer(at: Vector3) -> void:
	var lean := kit.random.randf_range(-0.05, 0.05)
	kit.beam(at + Vector3(0, 0.05, 0), at + Vector3(lean, -0.75, 0), Vector2(0.045, 0.04), OLD_TIMBER)
	kit.box("metal", at + Vector3(0, 0.02, 0.01), Vector3(0.3, 0.13, 0.12), STEEL.darkened(0.3), Vector3(0, 0, lean))


func _tongs(at: Vector3) -> void:
	for side: float in [-1.0, 1.0]:
		kit.beam(at + Vector3(side * 0.02, 0, 0), at + Vector3(side * 0.07, -0.62, 0), Vector2(0.03, 0.03), IRON.lightened(0.12), "metal")
		kit.beam(at + Vector3(side * 0.07, -0.62, 0), at + Vector3(-side * 0.05, -0.92, 0), Vector2(0.035, 0.04), IRON.lightened(0.12), "metal")


func _horseshoe(at: Vector3) -> void:
	for piece in 9:
		var from := PI * (0.85 + piece * 0.145)
		var to := from + PI * 0.16
		kit.beam(
			at + Vector3(sin(from) * 0.13, cos(from) * 0.15, 0), at + Vector3(sin(to) * 0.13, cos(to) * 0.15, 0),
			Vector2(0.05, 0.03), IRON.lightened(0.2), "metal"
		)


func _file(at: Vector3) -> void:
	kit.beam(at + Vector3(0, 0.02, 0), at + Vector3(0, -0.2, 0), Vector2(0.05, 0.05), OLD_TIMBER)
	kit.beam(at + Vector3(0, -0.2, 0), at + Vector3(0.01, -0.82, 0), Vector2(0.05, 0.02), STEEL.darkened(0.2), "metal")


func _shield(at: Vector3, color: Color) -> void:
	kit.put("tube", "wood", Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3(1.05, 0.1, 1.05)), at), color)
	kit.put("hoop", "metal", Transform3D(Basis.from_scale(Vector3.ONE * 1.05), at + Vector3(0, 0, 0.08)), IRON.lightened(0.2))
	kit.lump("metal", at + Vector3(0, 0, 0.12), Vector3.ONE * 0.3, IRON.lightened(0.2))
	for arm in 4:
		var way := Vector3(cos(arm * PI * 0.5 + 0.4), sin(arm * PI * 0.5 + 0.4), 0)
		kit.beam(at + way * 0.12 + Vector3(0, 0, 0.11), at + way * 0.5 + Vector3(0, 0, 0.11), Vector2(0.07, 0.03), IRON.lightened(0.1), "metal")


func _blades(at: Vector3, count: int) -> void:
	kit.push(at)
	kit.beam(Vector3(-0.2, 0.55, 0.05), Vector3(count * 0.3, 0.55, 0.05), Vector2(0.1, 0.1), OLD_TIMBER)
	for index in count:
		var x := index * 0.3
		var tilt := kit.random.randf_range(-0.05, 0.05)
		kit.beam(Vector3(x, -0.9, 0.35), Vector3(x + tilt, 0.5, 0.15), Vector2(0.085, 0.025), STEEL, "metal")
		kit.beam(Vector3(x + tilt - 0.15, 0.52, 0.15), Vector3(x + tilt + 0.15, 0.52, 0.15), Vector2(0.05, 0.05), BRASS, "metal")
		kit.beam(Vector3(x + tilt, 0.54, 0.15), Vector3(x + tilt, 0.78, 0.12), Vector2(0.05, 0.05), Color(0.2, 0.1, 0.07))
	kit.pop()


func _anvil(at: Vector3) -> void:
	kit.push(at)
	kit.put("tube", "wood", Transform3D(Basis.from_scale(Vector3(0.75, 0.65, 0.75)), Vector3.ZERO), OLD_TIMBER)
	kit.box("metal", Vector3(0, 0.74, 0), Vector3(0.5, 0.18, 0.32), IRON)
	kit.box("metal", Vector3(0, 0.88, 0), Vector3(0.3, 0.16, 0.22), IRON)
	kit.box("metal", Vector3(0, 1.03, 0), Vector3(0.75, 0.18, 0.34), STEEL.darkened(0.25))
	kit.beam(Vector3(-0.4, 1.03, 0), Vector3(-0.85, 1.08, 0), Vector2(0.12, 0.13), STEEL.darkened(0.25), "metal")
	kit.pop()
