extends RefCounted

const TownKit := preload("res://tools/town/town_kit.gd")
const TownMasonry := preload("res://tools/town/town_masonry.gd")
const TownProps := preload("res://tools/town/town_props.gd")
const STONE := TownMasonry.STONE
const DARK_STONE := TownMasonry.DARK_STONE
const TIMBER := TownMasonry.TIMBER
const OLD_TIMBER := TownMasonry.OLD_TIMBER
const IRON := TownMasonry.IRON
const CANDLE := TownMasonry.CANDLE
const ARCANE := Color(0.32, 0.72, 0.78)
const OXBLOOD := Color(0.36, 0.07, 0.06)
const BRASS := Color(0.5, 0.38, 0.17)
const MARKET_RED := Color(0.25, 0.06, 0.05)
const MARKET_GREEN := Color(0.08, 0.14, 0.1)
const LINEN := Color(0.33, 0.29, 0.22)
const GOODS: Array[Color] = [Color(0.3, 0.1, 0.06), Color(0.17, 0.21, 0.08), Color(0.33, 0.22, 0.08)]

var kit: TownKit
var masonry: TownMasonry
var props: TownProps


func _init(town_kit: TownKit, town_masonry: TownMasonry, town_props: TownProps) -> void:
	kit = town_kit
	masonry = town_masonry
	props = town_props


func build_tavern() -> void:
	var door := Rect2(-0.95, 0.0, 1.7, 2.9)
	var holes: Array[Rect2] = [door, Rect2(-3.5, 1.0, 1.5, 1.5), Rect2(1.5, 1.0, 1.8, 1.5)]
	kit.push(Vector3(0, 0, 3.6))
	masonry.stone_wall(Vector2(8.2, 3.2), STONE, holes)
	masonry.door(Vector3(-0.1, 0.12, -0.05), Vector2(1.4, 2.1), Color(0.3, 0.13, 0.08))
	masonry.window(Vector3(-2.75, 1.75, 0.03), Vector2(1.3, 1.25), CANDLE, 2.3)
	masonry.window(Vector3(2.4, 1.75, 0.03), Vector2(1.6, 1.25), CANDLE, 2.5)
	masonry.shutters(Vector3(-2.75, 1.75, 0.1), Vector2(1.3, 1.25), Color(0.16, 0.2, 0.15))
	masonry.shutters(Vector3(2.4, 1.75, 0.1), Vector2(1.6, 1.25), Color(0.16, 0.2, 0.15))
	for step in 2:
		kit.box("stone", Vector3(-0.1, 0.1 - step * 0.05, 0.55 + step * 0.35), Vector3(2.4 + step * 0.4, 0.2, 0.5), STONE)
	props.hanging_lantern(Vector3(-1.5, 3.0, 0.1), 0.8, 2.4)
	props.hanging_lantern(Vector3(1.25, 3.0, 0.1), 0.8, 1.6)
	_tavern_sign(Vector3(3.75, 3.6, 0.6))
	kit.pop()
	_side_walls(Vector3(8.2, 3.2, 7.2))
	for joist in 14:
		var x := (joist + 0.5) * 8.6 / 14.0 - 4.3
		kit.beam(Vector3(x, 3.27, 2.9), Vector3(x, 3.27, 4.28), Vector2(0.17, 0.2), TIMBER)
	kit.push(Vector3(0, 3.42, 4.15))
	masonry.timber_wall(Vector2(8.7, 2.7), 6, TownMasonry.PLASTER, [1, 2, 4])
	kit.pop()
	_timber_sides(Vector3(8.7, 2.7, 8.3), 3.42, TownMasonry.PLASTER)
	kit.push(Vector3(0, 6.12, 0), 0.0)
	masonry.gable_roof(Vector3(8.7, 4.3, 8.4), 0.0, TownMasonry.RUST_TILE, 0.32)
	for side: float in [-1.0, 1.0]:
		kit.push(Vector3(side * 4.35, 0, 0), side * 90.0)
		masonry.gable_end(Vector2(8.2, 4.2), TownMasonry.PLASTER, 0.7)
		kit.pop()
	kit.push(Vector3(-1.9, 0.3, 2.6))
	_dormer(1.7)
	kit.pop()
	kit.push(Vector3(1.8, 0.3, 2.6))
	_dormer(0.0)
	kit.pop()
	masonry.chimney(Vector3(3.2, 1.4, -0.9), Vector3(1.0, 5.0, 0.9), STONE)
	kit.pop()
	_tavern_yard()


func _tavern_yard() -> void:
	props.barrel(Vector3(-3.9, 0, 4.7), 1.15)
	props.barrel(Vector3(-3.0, 0, 5.2), 1.0)
	props.barrel(Vector3(-3.5, 1.05, 4.8), 0.8)
	props.crate(Vector3(4.6, 0, 4.4), 0.95, 12.0)
	props.crate(Vector3(4.75, 0.95, 4.35), 0.65, 40.0)
	props.sack(Vector3(3.8, 0, 4.9))
	for side: float in [-0.6, 0.6]:
		kit.box("wood", Vector3(2.0, 0.45, 5.5 + side), Vector3(2.0, 0.09, 0.32), OLD_TIMBER)
		for leg: float in [-0.8, 0.8]:
			kit.beam(Vector3(2.0 + leg, 0, 5.5 + side), Vector3(2.0 + leg, 0.45, 5.5 + side), Vector2(0.1, 0.2), TIMBER)
	kit.box("wood", Vector3(2.0, 0.82, 5.5), Vector3(2.1, 0.1, 0.75), OLD_TIMBER)
	for leg: float in [-0.8, 0.8]:
		kit.beam(Vector3(2.0 + leg, 0, 5.5), Vector3(2.0 + leg, 0.8, 5.5), Vector2(0.12, 0.5), TIMBER)
	for mug: float in [-0.5, 0.1, 0.6]:
		kit.put("keg", "wood", Transform3D(Basis.from_scale(Vector3.ONE * 0.2), Vector3(2.0 + mug, 0.87, 5.45)), OLD_TIMBER)
	props.person(Vector3(0.5, 0, 5.0), 1.8, 40.0, 0)
	props.person(Vector3(1.2, 0, 4.8), 1.75, -60.0, 1)
	props.ivy(Vector3(-4.0, 0, 3.75), Vector2(0.9, 6.2), 900)
	props.wood_pile(Vector3(-5.9, 0, 3.4), 6, 6)


func _tavern_sign(at: Vector3) -> void:
	kit.beam(at + Vector3(0, 0, -0.6), at + Vector3(0, 0, 1.3), Vector2(0.09, 0.09), IRON, "metal")
	kit.push(at + Vector3(0, -0.75, 0.75), 55.0)
	kit.box("wood", Vector3.ZERO, Vector3(1.15, 1.05, 0.09), Color(0.17, 0.11, 0.07))
	kit.put("keg", "metal", Transform3D(Basis.from_scale(Vector3(0.5, 0.55, 0.12)), Vector3(-0.06, -0.3, 0.06)), BRASS)
	kit.put("hoop", "metal", Transform3D(Basis.from_scale(Vector3(0.34, 0.36, 0.5)), Vector3(0.24, -0.03, 0.08)), BRASS)
	kit.lump("cloth", Vector3(-0.06, 0.27, 0.08), Vector3(0.5, 0.2, 0.14), Color(0.7, 0.66, 0.55))
	kit.pop()


func _dormer(glow: float) -> void:
	kit.push(Vector3(0, 0.35, 0.95))
	masonry.timber_wall(Vector2(1.7, 1.3), 1, TownMasonry.PLASTER.darkened(0.1), [])
	kit.box("plaster", Vector3(0, 0.65, -0.9), Vector3(1.6, 1.3, 1.7), TownMasonry.PLASTER.darkened(0.3))
	masonry.window(Vector3(0, 0.66, 0.12), Vector2(0.9, 0.85), CANDLE, glow)
	kit.push(Vector3(0, 1.3, -1.0), 90.0)
	masonry.gable_roof(Vector3(1.8, 1.05, 1.8), 0.0, TownMasonry.RUST_TILE, 0.0)
	kit.pop()
	kit.pop()


func build_forge() -> void:
	var holes: Array[Rect2] = [Rect2(-0.6, 1.0, 1.3, 1.4)]
	kit.push(Vector3(2.2, 0, 0))
	kit.push(Vector3(0, 0, 2.8))
	masonry.stone_wall(Vector2(5.0, 3.5), DARK_STONE.lightened(0.06), holes)
	masonry.window(Vector3(0.05, 1.75, 0.03), Vector2(1.1, 1.2), Color(1.0, 0.45, 0.14), 2.4)
	masonry.shutters(Vector3(0.05, 1.75, 0.1), Vector2(1.1, 1.2), Color(0.2, 0.16, 0.13))
	kit.pop()
	_side_walls(Vector3(5.0, 3.5, 5.6))
	kit.push(Vector3(0, 3.5, 0), 90.0)
	masonry.gable_roof(Vector3(5.6, 3.5, 5.0), 0.0, TownMasonry.SLATE, 0.22)
	kit.pop()
	kit.push(Vector3(0, 3.5, 2.85))
	masonry.gable_end(Vector2(5.0, 3.5), TownMasonry.PLASTER.darkened(0.25), 1.1)
	kit.pop()
	masonry.chimney(Vector3(-2.0, 0.0, -1.2), Vector3(1.9, 8.6, 1.7), DARK_STONE)
	kit.pop()
	_forge_shed()
	_forge_yard()


func _forge_shed() -> void:
	for x: float in [-4.7, -0.35]:
		kit.beam(Vector3(x, 0, 3.6), Vector3(x + 0.05, 3.5, 3.6), Vector2(0.27, 0.27), TIMBER)
		kit.box("stone", Vector3(x, 0.15, 3.6), Vector3(0.55, 0.35, 0.55), STONE)
		for side: float in [-1.0, 1.0]:
			if absf(x + side * 0.9 + 2.5) < 2.2:
				kit.beam(Vector3(x, 2.7, 3.6), Vector3(x + side * 0.8, 3.45, 3.6), Vector2(0.15, 0.15), TIMBER)
	kit.beam(Vector3(-5.0, 3.55, 3.6), Vector3(0.0, 3.48, 3.6), Vector2(0.27, 0.27), TIMBER)
	var roof: Array[Vector3] = [
		Vector3(-5.2, 3.4, 4.2), Vector3(0.0, 3.4, 4.2), Vector3(0.0, 5.3, -0.4), Vector3(-5.2, 5.3, -0.4)
	]
	kit.shingles(roof, Vector2(0.32, 0.3), TownMasonry.SLATE.darkened(0.1), 0.25)
	kit.push(Vector3(-2.5, 0, -0.4))
	kit.stones(_wall_plane(Vector2(5.2, 5.1)), Vector3(0.5, 0.32, 0.3), DARK_STONE)
	kit.pop()
	kit.push(Vector3(-4.9, 0, 1.4), -90.0)
	kit.stones(_wall_plane(Vector2(3.4, 2.4)), Vector3(0.5, 0.32, 0.3), DARK_STONE)
	kit.pop()
	build_hearth(Vector3(-2.7, 0, 0.9))


func build_hearth(at: Vector3) -> void:
	kit.push(at)
	kit.push(Vector3(0, 0, 0.1))
	masonry.four_walls(Vector3(2.4, 1.0, 1.5), Vector3(0.4, 0.25, 0.25), DARK_STONE.lightened(0.05))
	kit.pop()
	for side: float in [-1.0, 1.0]:
		kit.box("stone", Vector3(side * 1.05, 1.5, 0.3), Vector3(0.35, 1.1, 0.9), DARK_STONE)
	var hood: Array[Vector3] = [Vector3(-1.35, 2.0, 0.95), Vector3(1.35, 2.0, 0.95), Vector3(0.6, 4.0, 0.0), Vector3(-0.6, 4.0, 0.0)]
	kit.stones(hood, Vector3(0.4, 0.26, 0.25), DARK_STONE)
	for coal in 110:
		var spot := Vector3(kit.random.randf_range(-0.9, 0.9), 1.05 + kit.random.randf() * 0.16, kit.random.randf_range(-0.4, 0.7))
		var heat := kit.random.randf()
		var basis := Basis(Vector3.UP, kit.random.randf() * TAU) * Basis.from_scale(Vector3.ONE * kit.random.randf_range(0.1, 0.2))
		kit.put("lump", "flame", Transform3D(basis, spot), Color(1.0, 0.18 + heat * 0.35, 0.03), 0.2 + heat * 2.6)
	for tongue in 11:
		var size := kit.random.randf_range(0.35, 0.95)
		var foot := Vector3(kit.random.randf_range(-0.7, 0.7), 1.1, kit.random.randf_range(-0.2, 0.4))
		kit.put("flame", "flame", Transform3D(Basis.from_scale(Vector3(0.24, size, 0.2)), foot), Color(1.0, 0.3 + size * 0.16, 0.05), 1.5)
	kit.light(Vector3(0, 1.75, 0.9), Color(1.0, 0.45, 0.15), 9.0, 17.0, true)
	kit.light(Vector3(-0.6, 1.4, 2.2), Color(1.0, 0.45, 0.15), 2.5, 9.0)
	kit.pop()


func _forge_yard() -> void:
	kit.put("tube", "wood", Transform3D(Basis.from_scale(Vector3(0.75, 0.65, 0.75)), Vector3(-2.6, 0, 3.0)), OLD_TIMBER)
	kit.box("metal", Vector3(-2.6, 0.74, 3.0), Vector3(0.5, 0.18, 0.32), IRON)
	kit.box("metal", Vector3(-2.6, 0.88, 3.0), Vector3(0.3, 0.16, 0.22), IRON)
	kit.box("metal", Vector3(-2.6, 1.03, 3.0), Vector3(0.75, 0.18, 0.34), Color(0.3, 0.3, 0.32))
	kit.beam(Vector3(-3.0, 1.03, 3.0), Vector3(-3.45, 1.08, 3.0), Vector2(0.12, 0.13), Color(0.3, 0.3, 0.32), "metal")
	kit.beam(Vector3(-2.7, 1.15, 3.05), Vector3(-1.9, 1.17, 3.2), Vector2(0.07, 0.03), Color(0.3, 0.3, 0.32), "metal")
	props.person(Vector3(-0.95, 0, 2.9), 1.9, -80.0, 1)
	kit.beam(Vector3(-1.2, 1.35, 3.0), Vector3(-1.6, 1.95, 3.1), Vector2(0.05, 0.05), OLD_TIMBER)
	kit.box("metal", Vector3(-1.62, 1.98, 3.1), Vector3(0.36, 0.16, 0.16), IRON.lightened(0.1))
	props.barrel(Vector3(-4.2, 0, 4.2), 0.95)
	props.barrel(Vector3(5.2, 0, 3.4), 1.1)
	props.wheel(Vector3(4.2, 0.75, 3.15), 0.75, 8.0, -0.2)
	props.crate(Vector3(1.0, 0, 3.8), 0.8, -15.0)
	for lump in 60:
		var heap := Vector3(5.9 + kit.random.randfn(0.0, 0.4), 0.0, 4.3 + kit.random.randfn(0.0, 0.35))
		kit.lump("stone", heap + Vector3.UP * kit.random.randf() * 0.4, Vector3.ONE * kit.random.randf_range(0.15, 0.32), Color(0.07, 0.07, 0.08))
	kit.beam(Vector3(2.35, 1.2, 3.5), Vector3(4.0, 1.2, 3.35), Vector2(0.1, 0.1), OLD_TIMBER)
	for sword in 5:
		var x := 2.45 + sword * 0.34
		var tilt := kit.random.randf_range(-0.08, 0.08)
		kit.beam(Vector3(x, 0.05, 3.62), Vector3(x + tilt, 1.25, 3.5), Vector2(0.09, 0.025), Color(0.42, 0.44, 0.48), "metal")
		kit.beam(Vector3(x + tilt - 0.15, 1.26, 3.5), Vector3(x + tilt + 0.15, 1.26, 3.5), Vector2(0.05, 0.05), BRASS, "metal")
		kit.beam(Vector3(x + tilt, 1.28, 3.5), Vector3(x + tilt, 1.52, 3.48), Vector2(0.05, 0.05), Color(0.2, 0.1, 0.07))
	for shield in 2:
		var center := Vector3(1.05 + shield * 2.35, 2.75, 3.06)
		kit.put("tube", "wood", Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3(0.85, 0.09, 0.85)), center), OXBLOOD)
		kit.put("hoop", "metal", Transform3D(Basis.from_scale(Vector3.ONE * 0.85), center + Vector3(0, 0, 0.07)), IRON.lightened(0.2))
		kit.lump("metal", center + Vector3(0, 0, 0.1), Vector3.ONE * 0.24, IRON.lightened(0.2))


func build_kennel() -> void:
	var gate := Rect2(-1.5, 0.0, 3.0, 3.1)
	kit.push(Vector3(0, 0, 2.6))
	var is_gate := func(along: float, height: float) -> bool: return gate.has_point(Vector2(along - 3.3, height))
	kit.stones(_wall_plane(Vector2(6.6, 1.3)), Vector3(0.5, 0.3, 0.32), STONE, is_gate)
	for board in 28:
		var x := (board + 0.5) * 6.6 / 28.0 - 3.3
		var foot := 1.3 if absf(x) > 1.5 else 3.1
		kit.box("wood", Vector3(x, (foot + 3.7) * 0.5, 0.0), Vector3(0.225, 3.7 - foot, 0.09), OLD_TIMBER.darkened(0.12))
	for side: float in [-1.0, 1.0]:
		kit.beam(Vector3(side * 1.55, 0, 0.1), Vector3(side * 1.55, 3.15, 0.1), Vector2(0.28, 0.28), TIMBER)
		kit.beam(Vector3(side * 3.3, 0, 0.08), Vector3(side * 3.3, 3.7, 0.08), Vector2(0.26, 0.26), TIMBER)
		kit.push(Vector3(side * 2.45, 0, 0.75), side * 38.0)
		for board in 6:
			kit.box("wood", Vector3((board - 2.5) * 0.24, 1.45, 0), Vector3(0.23, 2.7, 0.07), OLD_TIMBER)
		kit.beam(Vector3(-0.7, 0.3, 0.06), Vector3(0.7, 2.6, 0.06), Vector2(0.15, 0.08), TIMBER)
		kit.box("metal", Vector3(0, 0.5, 0.07), Vector3(1.4, 0.09, 0.04), IRON)
		kit.box("metal", Vector3(0, 2.4, 0.07), Vector3(1.4, 0.09, 0.04), IRON)
		kit.pop()
	kit.beam(Vector3(-1.9, 3.2, 0.12), Vector3(1.9, 3.2, 0.12), Vector2(0.3, 0.3), TIMBER)
	props.hanging_lantern(Vector3(1.95, 3.05, 0.2), 0.8, 2.2)
	kit.pop()
	kit.box("plaster", Vector3(0, 1.6, -0.9), Vector3(6.4, 3.2, 0.2), Color(0.09, 0.07, 0.05))
	kit.light(Vector3(-0.3, 2.3, 0.7), CANDLE, 5.0, 8.0)
	_side_walls(Vector3(6.6, 3.7, 5.2))
	kit.push(Vector3(0, 3.7, 0), 90.0)
	masonry.gable_roof(Vector3(5.4, 3.7, 6.6), 0.0, Color(0.27, 0.23, 0.18), 0.35)
	kit.pop()
	_hayloft()
	_beasts()


func _hayloft() -> void:
	kit.push(Vector3(0, 3.7, 2.62))
	for board in 27:
		var x := (board + 0.5) * 6.4 / 27.0 - 3.2
		var tall := 3.6 * (1.0 - absf(x) / 3.3)
		if absf(x) > 0.65:
			kit.box("wood", Vector3(x, tall * 0.5, 0.0), Vector3(0.22, tall, 0.09), OLD_TIMBER.darkened(0.12))
	kit.box("wood", Vector3(0, 2.75, 0), Vector3(1.3, 1.3, 0.1), OLD_TIMBER.darkened(0.12))
	kit.box("wood", Vector3(0, 0.15, 0), Vector3(1.3, 0.3, 0.1), OLD_TIMBER.darkened(0.12))
	kit.box("plaster", Vector3(0, 1.2, -0.5), Vector3(1.4, 2.0, 0.1), Color(0.05, 0.04, 0.03))
	props.straw(Vector3(0, 0.35, 0.05), Vector2(0.55, 0.2), 70)
	kit.beam(Vector3(0, 2.6, -0.2), Vector3(0, 2.6, 1.3), Vector2(0.16, 0.18), TIMBER)
	kit.beam(Vector3(0, 2.55, 1.15), Vector3(0, 0.9, 1.15), Vector2(0.03, 0.03), Color(0.42, 0.36, 0.26))
	kit.push(Vector3(0, 2.72, 1.1))
	kit.lump("leaf", Vector3(0, 0.24, 0), Vector3(0.3, 0.5, 0.28), Color(0.26, 0.21, 0.17))
	kit.lump("leaf", Vector3(0, 0.53, 0.03), Vector3(0.28, 0.25, 0.25), Color(0.3, 0.25, 0.2))
	for side: float in [-1.0, 1.0]:
		kit.put("lump", "flame", Transform3D(Basis.from_scale(Vector3.ONE * 0.07), Vector3(side * 0.07, 0.55, 0.15)), Color(1.0, 0.75, 0.25), 1.5)
	kit.pop()
	kit.pop()


func _beasts() -> void:
	for beast: Vector3 in [Vector3(-0.75, 0.0, 1.6), Vector3(0.6, 0.0, 1.1)]:
		_hound(beast, 0.0, Color(0.2, 0.17, 0.15))
	_hound(Vector3(-3.6, 0, 4.6), 55.0, Color(0.24, 0.21, 0.19))
	props.fence(Vector3(-4.6, 0, 3.0), Vector3(-4.9, 0, 6.0))
	props.fence(Vector3(-4.9, 0, 6.0), Vector3(-1.9, 0, 6.3))
	props.hay_bale(Vector3(2.7, 0, 3.7), 10.0)
	props.hay_bale(Vector3(3.6, 0, 3.4), -20.0)
	props.hay_bale(Vector3(3.1, 0.58, 3.55), 5.0)
	props.straw(Vector3(0, 0, 3.8), Vector2(2.6, 1.4), 340)
	for side in 2:
		kit.box("wood", Vector3(-2.6, 0.32, 4.0 + side * 0.5), Vector3(1.4, 0.4, 0.07), OLD_TIMBER)
	kit.box("water", Vector3(-2.6, 0.42, 4.25), Vector3(1.3, 0.05, 0.45), Color(0.03, 0.04, 0.05))


func _hound(at: Vector3, yaw: float, fur: Color) -> void:
	kit.push(at, yaw)
	kit.lump("leaf", Vector3(0, 0.75, 0.15), Vector3(0.46, 0.55, 0.6), fur)
	kit.lump("leaf", Vector3(0, 0.66, -0.35), Vector3(0.36, 0.42, 0.75), fur)
	kit.lump("leaf", Vector3(0, 1.1, 0.42), Vector3(0.32, 0.34, 0.36), fur)
	kit.lump("leaf", Vector3(0, 1.04, 0.66), Vector3(0.17, 0.17, 0.34), fur.darkened(0.2))
	for side: float in [-1.0, 1.0]:
		kit.beam(Vector3(side * 0.15, 0.65, 0.25), Vector3(side * 0.16, 0, 0.3), Vector2(0.11, 0.12), fur, "leaf")
		kit.beam(Vector3(side * 0.14, 0.6, -0.6), Vector3(side * 0.15, 0, -0.65), Vector2(0.11, 0.14), fur, "leaf")
		kit.beam(Vector3(side * 0.1, 1.2, 0.34), Vector3(side * 0.14, 1.42, 0.3), Vector2(0.1, 0.05), fur, "leaf")
		kit.put("lump", "flame", Transform3D(Basis.from_scale(Vector3.ONE * 0.06), Vector3(side * 0.08, 1.14, 0.6)), Color(1.0, 0.6, 0.15), 2.5)
	kit.beam(Vector3(0, 0.75, -0.65), Vector3(0, 0.5, -1.15), Vector2(0.1, 0.1), fur, "leaf")
	kit.pop()


func build_mage_tower() -> void:
	var is_door := func(angle: float, height := 1.0) -> bool: return cos(angle) > 0.95 and height < 2.7
	masonry.round_wall(Vector2(2.75, 2.25), 6.6, Vector3(0.52, 0.34, 0.34), STONE.darkened(0.12), is_door)
	kit.push(Vector3(0, 6.6, 0))
	masonry.round_wall(Vector2(2.25, 2.9), 0.9, Vector3(0.45, 0.3, 0.3), DARK_STONE)
	kit.push(Vector3(0, 0.9, 0))
	masonry.round_wall(Vector2(2.85, 2.8), 2.5, Vector3(0.48, 0.32, 0.32), STONE.darkened(0.12))
	masonry.cone_roof(Vector3(0, 2.4, 0), 3.3, 5.3, Color(0.17, 0.2, 0.27), Vector2(0.45, 0.0))
	for angle: float in [-52.0, 0.0, 52.0]:
		kit.push(Vector3.ZERO, angle)
		build_pointed_window(Vector3(0, 1.2, 2.9), Vector2(0.9, 1.5), 3.2)
		kit.pop()
	kit.pop()
	kit.pop()
	for spot: Vector3 in [Vector3(24.0, 4.2, 2.5), Vector3(-26.0, 5.2, 2.42)]:
		kit.push(Vector3.ZERO, spot.x)
		build_pointed_window(Vector3(0, spot.y, spot.z), Vector2(0.55, 1.2), 2.4)
		kit.pop()
	masonry.door(Vector3(0, 0.45, 2.62), Vector2(1.25, 1.9), Color(0.16, 0.17, 0.2))
	for step in 4:
		kit.box("stone", Vector3(0, 0.36 - step * 0.11, 3.4 + step * 0.35), Vector3(2.0 + step * 0.35, 0.2, 0.5), STONE)
	for angle: float in [-62.0, 58.0]:
		kit.push(Vector3.ZERO, angle)
		for level in 9:
			kit.box("stone", Vector3(0, level * 0.36 + 0.18, 2.8 + (9 - level) * 0.09), Vector3(0.8, 0.35, 0.9), STONE.darkened(0.1))
		kit.pop()
	_turret()
	_orrery(Vector3(0.45, 15.9, 0.0))
	props.ivy(Vector3(-1.3, 0, 2.5), Vector2(1.2, 6.5), 1700, Color(0.1, 0.15, 0.1))
	for side: float in [-1.5, 1.5]:
		kit.push(Vector3(side, 0, 4.1))
		kit.box("stone", Vector3(0, 0.5, 0), Vector3(0.45, 1.0, 0.45), DARK_STONE)
		kit.put("lump", "flame", Transform3D(Basis.from_scale(Vector3(0.24, 0.42, 0.24)), Vector3(0, 1.25, 0)), ARCANE, 3.5)
		kit.light(Vector3(0, 1.4, 0.4), ARCANE, 1.6, 7.0)
		kit.pop()
	props.grass(Vector3(2.8, 0, 3.4), 1.6, 160)


func build_pointed_window(at: Vector3, size: Vector2, glow: float) -> void:
	kit.push(at)
	var half := size.x * 0.5
	var outline := PackedVector2Array([Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.15), Vector2(0.3, 0.36), Vector2(0, 0.5), Vector2(-0.3, 0.36), Vector2(-0.5, 0.15)])
	kit.define_shape("lancet", kit.meshes.create_plate(outline))
	kit.put("lancet", "glass", Transform3D(Basis.from_scale(Vector3(size.x, size.y, 1.0)), Vector3(0, 0, 0.06)), ARCANE, glow)
	for side: float in [-1.0, 1.0]:
		kit.beam(Vector3(side * (half + 0.08), -size.y * 0.55, 0.1), Vector3(side * (half + 0.08), size.y * 0.17, 0.1), Vector2(0.2, 0.3), STONE, "stone")
		kit.beam(Vector3(side * (half + 0.08), size.y * 0.15, 0.1), Vector3(0, size.y * 0.58, 0.1), Vector2(0.3, 0.22), STONE, "stone")
	kit.beam(Vector3(0, -size.y * 0.5, 0.1), Vector3(0, size.y * 0.5, 0.1), Vector2(0.06, 0.06), IRON, "metal")
	kit.beam(Vector3(-half, 0, 0.1), Vector3(half, 0, 0.1), Vector2(0.05, 0.05), IRON, "metal")
	kit.box("stone", Vector3(0, -size.y * 0.58, 0.18), Vector3(size.x + 0.6, 0.16, 0.45), STONE)
	kit.light(Vector3(0, 0, 0.8), ARCANE, 0.6 * glow * size.x, 5.0)
	kit.pop()


func _turret() -> void:
	kit.push(Vector3(2.4, 3.6, 0.9))
	masonry.round_wall(Vector2(0.35, 1.15), 1.7, Vector3(0.36, 0.28, 0.25), DARK_STONE)
	kit.push(Vector3(0, 1.7, 0))
	masonry.round_wall(Vector2(1.15, 1.1), 2.6, Vector3(0.38, 0.28, 0.25), STONE.darkened(0.12))
	masonry.cone_roof(Vector3(0, 2.5, 0), 1.45, 3.2, Color(0.17, 0.2, 0.27), Vector2(-0.15, 0.0))
	build_pointed_window(Vector3(0.1, 1.3, 1.12), Vector2(0.5, 1.1), 2.6)
	kit.pop()
	kit.pop()


func _orrery(at: Vector3) -> void:
	for tilt: float in [0.3, 1.2]:
		var turn := Basis.from_euler(Vector3(tilt, tilt * 0.8, 0)) * Basis.from_scale(Vector3.ONE * (1.1 + tilt * 0.35))
		kit.put("hoop", "metal", Transform3D(turn, at), BRASS)
	kit.put("lump", "flame", Transform3D(Basis.from_scale(Vector3.ONE * 0.34), at), ARCANE, 4.5)
	kit.light(at + Vector3(0, 0, 0.6), ARCANE, 1.8, 7.0)


func build_city_gate() -> void:
	for side: float in [-1.0, 1.0]:
		kit.push(Vector3(side * 4.35, 0, 0))
		masonry.round_wall(Vector2(2.35, 2.15), 10.6 + side * 0.5, Vector3(0.58, 0.38, 0.36), STONE)
		kit.push(Vector3(0, 10.6 + side * 0.5, 0))
		masonry.round_wall(Vector2(2.15, 2.6), 0.6, Vector3(0.45, 0.3, 0.3), DARK_STONE)
		masonry.round_battlements(Vector3(0, 0.6, 0), 2.55, STONE)
		kit.pop()
		for level: float in [4.2, 7.6]:
			_arrow_slit(Vector3(-side * 0.35, level, 2.28))
		kit.pop()
	masonry.cone_roof(Vector3(4.35, 11.9, 0), 2.35, 5.4, TownMasonry.SLATE, Vector2(-0.25, 0.0))
	var gate := Rect2(-2.0, 0.0, 4.0, 4.1)
	var is_gate := func(along: float, height: float) -> bool:
		var x := along - 2.5
		return absf(x) < 2.0 and (height < gate.size.y or Vector2(x, height - gate.size.y).length() < 2.15)
	kit.push(Vector3(0, 0, 1.0))
	kit.stones(_wall_plane(Vector2(5.0, 9.2)), Vector3(0.58, 0.36, 0.4), STONE, is_gate)
	masonry.arch(Vector3(0, 4.1, 0.12), 2.0, 1.0, 0.55, 0.6, STONE.lightened(0.1))
	for level in 11:
		for side: float in [-1.0, 1.0]:
			kit.box("stone", Vector3(side * 2.2, level * 0.38 + 0.19, 0.12), Vector3(0.42 + 0.16 * (level % 2), 0.36, 0.6), STONE.lightened(0.1))
	kit.push(Vector3(0, 9.2, 0.25))
	masonry.battlements(Vector2(5.2, 0.5), STONE)
	for corbel in 7:
		kit.box("stone", Vector3((corbel - 3) * 0.72, -0.4, 0.0), Vector3(0.3, 0.6, 0.6), DARK_STONE)
	kit.pop()
	_gate_relief(Vector3(0, 7.5, 0.25))
	for side: float in [-1.0, 1.0]:
		props.torch(Vector3(side * 2.75, 3.4, 0.9), 2.6)
	kit.pop()
	_portcullis()
	for side: float in [-1.0, 1.0]:
		props.banner(Vector3(side * 4.2, 9.4, 2.62), Vector2(1.35, 5.0), OXBLOOD)
		props.emblem(Vector3(side * 4.2, 7.4, 2.8), _crown_outline(), 0.85, BRASS)
		props.brazier(Vector3(side * 3.3, 0, 4.2), 1.25, 3.6)
		props.guard(Vector3(side * 2.35, 0, 3.6), -side * 12.0)


func _arrow_slit(at: Vector3) -> void:
	kit.box("plaster", at, Vector3(0.18, 1.25, 0.1), Color(0.02, 0.02, 0.02))
	for side: float in [-1.0, 1.0]:
		kit.box("stone", at + Vector3(side * 0.24, 0, 0.05), Vector3(0.26, 1.5, 0.25), STONE.lightened(0.08))


func _gate_relief(at: Vector3) -> void:
	kit.push(at)
	kit.box("stone", Vector3.ZERO, Vector3(1.9, 1.9, 0.25), DARK_STONE)
	kit.box("stone", Vector3(0, 1.02, 0.1), Vector3(2.3, 0.2, 0.5), STONE.lightened(0.1))
	kit.lump("stone", Vector3(0, 0.22, 0.12), Vector3(0.95, 0.95, 0.55), STONE.lightened(0.2))
	kit.box("stone", Vector3(0, -0.32, 0.18), Vector3(0.5, 0.35, 0.35), STONE.lightened(0.15))
	for side: float in [-1.0, 1.0]:
		kit.lump("plaster", Vector3(side * 0.21, 0.13, 0.36), Vector3(0.26, 0.28, 0.16), Color(0.02, 0.02, 0.02))
		kit.beam(Vector3(side * 0.85, -0.8, 0.16), Vector3(-side * 0.85, -0.1, 0.12), Vector2(0.14, 0.14), STONE.lightened(0.12), "stone")
	kit.pop()


func _portcullis() -> void:
	var gate_place := kit.place
	kit.place = 0
	for bar in 9:
		var x := (bar - 4) * 0.46
		kit.beam(Vector3(x, 3.4, 0.55), Vector3(x, 6.4, 0.55), Vector2(0.13, 0.13), IRON, "metal")
		kit.put("flame", "metal", Transform3D(Basis.from_scale(Vector3(0.15, -0.35, 0.15)), Vector3(x, 3.42, 0.55)), IRON)
	for rail in 5:
		kit.beam(Vector3(-2.0, 3.8 + rail * 0.55, 0.6), Vector3(2.0, 3.8 + rail * 0.55, 0.6), Vector2(0.1, 0.12), IRON, "metal")
	for side: float in [-1.0, 1.0]:
		kit.push(Vector3(side * 1.95, 0, -0.9), -side * 72.0)
		masonry.door(Vector3.ZERO, Vector2(1.9, 4.3), OLD_TIMBER)
		kit.pop()
	kit.place = gate_place


func build_notice_board() -> void:
	for x: float in [-1.9, 1.9]:
		kit.beam(Vector3(x, 0, 0.25), Vector3(x, 3.0, -0.75), Vector2(0.24, 0.24), TIMBER)
		kit.beam(Vector3(x, 0, -1.3), Vector3(x, 2.4, -0.6), Vector2(0.16, 0.16), TIMBER)
		kit.box("stone", Vector3(x, 0.15, 0.2), Vector3(0.6, 0.34, 0.6), STONE)
	var lean := Basis(Vector3.RIGHT, -0.32)
	for board in 9:
		var middle := Vector3(0, 0.75, 0.05) + lean * Vector3(0, board * 0.265, 0)
		kit.box("wood", middle, Vector3(3.7, 0.255, 0.08), OLD_TIMBER, Vector3(-0.32, 0, 0))
	for level: float in [-0.16, 2.28]:
		var from := Vector3(-2.0, 0.75, 0.05) + lean * Vector3(0, level, 0.07)
		kit.beam(from, from + Vector3(4.0, 0, 0), Vector2(0.15, 0.14), TIMBER)
	for side: float in [1.0, -1.0]:
		var roof: Array[Vector3] = [Vector3(-2.4 * side, 3.0, -0.8 + 0.4 * side), Vector3(2.4 * side, 3.0, -0.8 + 0.4 * side), Vector3(2.4 * side, 3.35, -0.8), Vector3(-2.4 * side, 3.35, -0.8)]
		kit.shingles(roof, Vector2(0.26, 0.24), TownMasonry.SLATE, 0.04)
	for sheet in 14:
		var column := sheet % 7
		var spot := Vector3((column - 3) * 0.5 + kit.random.randf_range(-0.07, 0.07), 0.55 + int(sheet / 7.0) * 1.0 + kit.random.randf_range(-0.14, 0.14), 0.06 + sheet * 0.004)
		pin_notice(Vector3(0, 0.75, 0.05) + lean * spot, lean)
	kit.push(Vector3(2.15, 0, 0.2))
	props.lantern(Vector3(0.25, 2.35, 0.25), 2.6, 9.0, true)
	kit.beam(Vector3(-0.1, 2.75, -0.6), Vector3(0.35, 2.78, 0.3), Vector2(0.06, 0.06), IRON, "metal")
	kit.pop()
	kit.light(Vector3(-0.8, 2.6, 2.2), CANDLE, 2.2, 5.0)
	props.crate(Vector3(-2.8, 0, 0.3), 0.7, 25.0)
	props.sack(Vector3(-2.5, 0, 0.9), 0.55)


func build_stall(cloth: Color) -> void:
	for x: float in [-1.5, 1.5]:
		kit.beam(Vector3(x, 0, 0.95), Vector3(x, 1.95, 0.95), Vector2(0.13, 0.13), TIMBER)
		kit.beam(Vector3(x, 0, -0.85), Vector3(x, 2.75, -0.85), Vector2(0.13, 0.13), TIMBER)
	for board in 4:
		kit.box("wood", Vector3(0, 0.85, 0.6 + board * 0.24), Vector3(3.1, 0.08, 0.23), OLD_TIMBER)
	kit.box("wood", Vector3(0, 0.45, 1.28), Vector3(3.0, 0.75, 0.06), TIMBER)
	_awning(cloth)
	_stall_goods()
	props.lantern(Vector3(1.55, 1.6, 1.35), 2.0, 7.0)


func _awning(cloth: Color) -> void:
	var stripes := 8
	var width := 3.5 / stripes
	for stripe in stripes:
		var left := stripe * width - 1.75
		var color := kit.vary(cloth if stripe % 2 == 0 else LINEN)
		var edge := kit.random.randf_range(-0.05, 0.05)
		kit.sheet([Vector3(left, 1.95 + edge, 1.15), Vector3(left + width, 1.95 + edge, 1.15), Vector3(left + width, 2.8, -0.95), Vector3(left, 2.8, -0.95)], "cloth", color)
		kit.sheet([Vector3(left, 1.62 + edge, 1.2), Vector3(left + width, 1.62 + edge, 1.2), Vector3(left + width, 1.95 + edge, 1.15), Vector3(left, 1.95 + edge, 1.15)], "cloth", color.darkened(0.12))


func _stall_goods() -> void:
	for heap in 5:
		var color := GOODS[heap % GOODS.size()]
		for piece in 9:
			var at := Vector3((heap - 2) * 0.58 + kit.random.randf_range(-0.2, 0.2), 0.96, 1.02 + kit.random.randf_range(-0.2, 0.25))
			kit.lump("leaf", at, Vector3.ONE * kit.random.randf_range(0.15, 0.24), color)
	props.crate(Vector3(-1.0, 0, 1.85), 0.75, 12.0)
	props.sack(Vector3(0.0, 0, 1.8), 0.8)
	props.sack(Vector3(0.6, 0, 1.95), 0.65)


func pin_notice(at: Vector3, lean: Basis) -> void:
	var size := Vector2(kit.random.randf_range(0.34, 0.6), kit.random.randf_range(0.42, 0.75))
	var tilt := lean * Basis(Vector3.BACK, kit.random.randf_range(-0.14, 0.14))
	var paper := kit.vary(Color(0.78, 0.7, 0.53), 0.2)
	var curl := func(across: float, down: float) -> Vector3:
		return Vector3((across - 0.5) * size.x, (0.5 - down) * size.y, pow(down, 3.0) * 0.09)
	var shape := "notice_%d" % kit.random.randi()
	kit.define_shape(shape, kit.meshes.create_grid(3, 5, curl))
	kit.put(shape, "plaster", Transform3D(tilt, at), paper)
	for line in int(size.y / 0.08) - 2:
		var width := size.x * kit.random.randf_range(0.45, 0.78)
		kit.put(
			"quad", "cloth",
			Transform3D(tilt * Basis.from_scale(Vector3(width, 0.022, 1)), at + tilt * Vector3((width - size.x * 0.8) * 0.5, size.y * 0.36 - line * 0.075, 0.035)),
			Color(0.13, 0.09, 0.06)
		)
	kit.lump("metal", at + tilt * Vector3(0, size.y * 0.45, 0.02), Vector3.ONE * 0.07, IRON)
	if kit.random.randf() < 0.45:
		kit.lump("cloth", at + tilt * Vector3(size.x * 0.25, -size.y * 0.34, 0.06), Vector3(0.11, 0.11, 0.04), Color(0.45, 0.05, 0.04))


func _crown_outline() -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(-0.5, -0.35), Vector2(0.5, -0.35), Vector2(0.55, 0.35), Vector2(0.27, 0.05),
		Vector2(0, 0.5), Vector2(-0.27, 0.05), Vector2(-0.55, 0.35)
	])


func _side_walls(size: Vector3) -> void:
	for side: float in [-1.0, 1.0]:
		kit.push(Vector3(side * size.x * 0.5, 0, 0), side * 90.0)
		kit.stones(_wall_plane(Vector2(size.z, size.y)), Vector3(0.52, 0.32, 0.3), STONE)
		kit.pop()


func _timber_sides(size: Vector3, base: float, plaster: Color) -> void:
	for side: float in [-1.0, 1.0]:
		kit.push(Vector3(side * size.x * 0.5, base, 0), side * 90.0)
		masonry.timber_wall(Vector2(size.z, size.y), 5, plaster, [1, 3])
		kit.pop()


func _wall_plane(size: Vector2) -> Array[Vector3]:
	var half := size.x * 0.5
	return [Vector3(-half, 0, 0), Vector3(half, 0, 0), Vector3(half, size.y, 0), Vector3(-half, size.y, 0)]


func build_house(width: float, is_front_gabled: bool) -> void:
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
