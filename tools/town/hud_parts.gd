extends "res://tools/town/menu_parts.gd"

const PALE_IRON := Color(0.34, 0.33, 0.32)
const HUD_PARTS := {
	"ring": {"size": Vector2(170, 170), "build": "build_ring"},
	"disc": {"size": Vector2(88, 88), "build": "build_disc", "with": [LEATHER, PALE_IRON]},
	"knob": {"size": Vector2(70, 70), "build": "build_disc", "with": [Color(0.2, 0.125, 0.075), BRASS]},
	"panel": {"size": Vector2(96, 48), "build": "build_panel"},
	"trough": {"size": Vector2(96, 28), "build": "build_trough"},
	"level": {"size": Vector2(80, 36), "build": "build_level"},
	"pause": {"size": Vector2(64, 70), "build": "build_pause"},
	"boss": {"size": Vector2(160, 40), "build": "build_boss"},
}
const CALM_SURFACES := {
	"metal": {"noise_scale": 5.0, "contrast": 0.3, "bump": 0.18, "edge_wear": 1.0, "base_metallic": 0.3, "base_roughness": 0.6},
	"cloth": {"noise_scale": 9.0, "contrast": 0.3, "bump": 0.35, "streaks": 0.0},
}
const FACING := Basis(Vector3.RIGHT, PI * 0.5)
const RIM_SIDES := 72


func _init() -> void:
	parts = HUD_PARTS
	surfaces = SURFACES.merged(CALM_SURFACES, true)


func build_ring() -> void:
	_rim(half.x - 0.04, 0.15, 0.09, PALE_IRON)
	_rim(half.x - 0.17, 0.035, 0.05, BRASS.darkened(0.25))
	for index in 8:
		var around := TAU * index / 8.0
		var at := Vector3(sin(around), cos(around), 0.0) * (half.x - 0.12) + Vector3(0, 0, 0.09)
		if index == 0:
			_thorn(at - Vector3(0, 0.14, 0), at + Vector3(0, 0.12, 0), 0.12, BRASS.lightened(0.15))
		else:
			kit.lump("metal", at, Vector3.ONE * (0.13 if index % 2 else 0.17), PALE_IRON.lightened(0.35))


func build_disc(ground: Color, metal: Color) -> void:
	kit.put("tube", "cloth", Transform3D(FACING * Basis.from_scale(Vector3(half.x * 1.9, 0.08, half.x * 1.9)), Vector3(0, 0, -0.05)), ground)
	_rim(half.x - 0.03, 0.12, 0.1, metal)
	for index in 4:
		var around := TAU * (index + 0.5) / 4.0
		kit.lump("metal", Vector3(sin(around), cos(around), 0.0) * (half.x - 0.09) + Vector3(0, 0, 0.1), Vector3.ONE * 0.13, metal.lightened(0.35))


func build_panel() -> void:
	kit.put("quad", "cloth", Transform3D(Basis.from_scale(Vector3(half.x * 2.0 - 0.1, half.y * 2.0 - 0.1, 1.0)), Vector3.ZERO), LEATHER.darkened(0.3))
	_edge(0.05, 0.055, PALE_IRON.darkened(0.15))
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var at := corner * (half - Vector2(0.09, 0.09))
		kit.box("metal", Vector3(at.x, at.y, 0.07), Vector3(0.17, 0.17, 0.06), PALE_IRON)
		kit.lump("metal", Vector3(at.x, at.y, 0.11), Vector3.ONE * 0.09, BRASS.lightened(0.3))


func build_trough() -> void:
	kit.box("metal", Vector3.ZERO, Vector3(half.x * 2.0 - 0.06, half.y * 2.0 - 0.06, 0.05), Color(0.022, 0.018, 0.018))
	_edge(0.045, 0.075, PALE_IRON)
	for side: float in [-1.0, 1.0]:
		kit.box("metal", Vector3(side * (half.x - 0.07), 0, 0.08), Vector3(0.13, half.y * 2.0 - 0.02, 0.1), PALE_IRON.lightened(0.08))


func build_level() -> void:
	kit.put("quad", "cloth", Transform3D(Basis.from_scale(Vector3(half.x * 2.0 - 0.1, half.y * 2.0 - 0.1, 1.0)), Vector3.ZERO), OXBLOOD.darkened(0.45))
	_edge(0.055, 0.075, BRASS.darkened(0.1))
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var at := corner * (half - Vector2(0.08, 0.08))
		kit.lump("metal", Vector3(at.x, at.y, 0.1), Vector3.ONE * 0.15, BRASS.lightened(0.25))


func build_pause() -> void:
	kit.box("wood", Vector3(0, 0, -0.12), Vector3(half.x * 2.0 - 0.1, half.y * 2.0 - 0.1, 0.05), DARK_WOOD.darkened(0.8))
	_planks(Rect2(-half + Vector2(0.05, 0.05), half * 2.0 - Vector2(0.1, 0.1)), 3, DARK_WOOD.lightened(0.04), 1)
	_edge(0.07, 0.12, PALE_IRON)
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var at := corner * (half - Vector2(0.1, 0.1))
		kit.lump("metal", Vector3(at.x, at.y, 0.13), Vector3.ONE * 0.15, PALE_IRON.lightened(0.35))


func build_boss() -> void:
	var trough := half.x - 0.62
	kit.box("metal", Vector3.ZERO, Vector3(trough * 2.0, 0.56, 0.05), Color(0.022, 0.016, 0.018))
	for level: float in [-1.0, 1.0]:
		kit.beam(Vector3(-trough, level * 0.29, 0.07), Vector3(trough, level * 0.29, 0.07), Vector2(0.09, 0.1), PALE_IRON, "metal")
	for side: float in [-1.0, 1.0]:
		var x := side * trough
		kit.box("metal", Vector3(x, 0, 0.1), Vector3(0.2, 0.76, 0.12), PALE_IRON.darkened(0.1))
		_thorn(Vector3(x + side * 0.08, 0, 0.1), Vector3(x + side * 0.6, 0, 0.1), 0.2, PALE_IRON.lightened(0.15))
		for level: float in [-1.0, 1.0]:
			_thorn(Vector3(x, level * 0.3, 0.1), Vector3(x + side * 0.3, level * 0.49, 0.1), 0.11, PALE_IRON.lightened(0.1))
		kit.lump("metal", Vector3(x, 0, 0.17), Vector3(0.17, 0.24, 0.14), Color(0.5, 0.05, 0.05))


func _rim(outer: float, width: float, height: float, metal: Color) -> void:
	var shape := "rim_%.3f_%.3f" % [outer, width]
	kit.define_shape(shape, kit.meshes.create_lathe([Vector2(outer, 0), Vector2(outer - width * 0.35, height), Vector2(outer - width * 0.65, height), Vector2(outer - width, 0)], RIM_SIDES))
	kit.put(shape, "metal", Transform3D(FACING, Vector3.ZERO), metal)


func _thorn(from: Vector3, to: Vector3, thickness: float, metal: Color) -> void:
	kit.define_shape("thorn", kit.meshes.create_lathe([Vector2(0.5, 0.0), Vector2(0.36, 0.45), Vector2(0.0, 1.0)], 10))
	var way := to - from
	var side := way.normalized().cross(Vector3.BACK)
	kit.put("thorn", "metal", Transform3D(Basis(side * thickness, way, Vector3.BACK * thickness), from), metal)


func _edge(inset: float, thickness: float, metal: Color) -> void:
	for level: float in [-1.0, 1.0]:
		var y := level * (half.y - inset)
		kit.beam(Vector3(-half.x + 0.02, y, 0.05), Vector3(half.x - 0.02, y, 0.05), Vector2(thickness, 0.09), metal, "metal")
		var x := level * (half.x - inset)
		kit.beam(Vector3(x, -half.y + 0.02, 0.05), Vector3(x, half.y - 0.02, 0.05), Vector2(thickness, 0.09), metal, "metal")
