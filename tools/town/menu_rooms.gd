extends RefCounted

const TownKit := preload("res://tools/town/town_kit.gd")
const TownMasonry := preload("res://tools/town/town_masonry.gd")
const TownProps := preload("res://tools/town/town_props.gd")
const TownPlaces := preload("res://tools/town/town_places.gd")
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
}

var kit := TownKit.new()
var masonry := TownMasonry.new(kit)
var props := TownProps.new(kit)
var places := TownPlaces.new(kit, masonry, props)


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
