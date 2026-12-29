extends RefCounted

const TownKit := preload("res://tools/town/town_kit.gd")
const TownMasonry := preload("res://tools/town/town_masonry.gd")
const TownProps := preload("res://tools/town/town_props.gd")
const TownPlaces := preload("res://tools/town/town_places.gd")
const PIXELS_PER_METRE := 40.0
const DARK_WOOD := Color(0.15, 0.108, 0.078)
const WORN_WOOD := Color(0.26, 0.185, 0.128)
const LEATHER := Color(0.075, 0.062, 0.056)
const THREAD := Color(0.3, 0.22, 0.13)
const IRON := Color(0.24, 0.24, 0.245)
const BRASS := TownPlaces.BRASS
const VERDIGRIS := Color(0.13, 0.42, 0.37)
const OXBLOOD := Color(0.3, 0.06, 0.05)
const WAX := Color(0.42, 0.035, 0.03)
const SLATE := Color(0.23, 0.29, 0.33)
const SURFACES := {
	"cloth": {"noise_scale": 20.0, "contrast": 0.45, "bump": 0.7, "streaks": 0.0},
	"wood": {"noise_scale": 13.0, "contrast": 0.7, "bump": 0.55, "cracks": 0.3},
	"metal": {"noise_scale": 14.0, "bump": 0.4, "base_metallic": 0.3, "base_roughness": 0.6},
}
const PARTS := {
	"board": {"size": Vector2(880, 480), "density": 1.0, "build": "build_board"},
	"plate": {"size": Vector2(560, 260), "build": "build_plate", "with": [IRON]},
	"plate_unique": {"size": Vector2(560, 260), "build": "build_plate", "with": [VERDIGRIS]},
	"button": {"size": Vector2(200, 48), "build": "build_button", "with": [WORN_WOOD, IRON]},
	"button_chosen": {"size": Vector2(200, 48), "build": "build_button", "with": [Color(0.34, 0.235, 0.14), BRASS]},
	"button_primary": {"size": Vector2(200, 52), "build": "build_button", "with": [OXBLOOD, BRASS]},
	"sign": {"size": Vector2(260, 100), "build": "build_sign"},
	"label": {"size": Vector2(280, 34), "build": "build_label"},
	"frame": {"size": Vector2(84, 84), "build": "build_frame", "with": [Color(0.27, 0.27, 0.28)]},
	"frame_chosen": {"size": Vector2(84, 84), "build": "build_frame", "with": [Color(0.62, 0.46, 0.2)]},
	"slot": {"size": Vector2(64, 60), "build": "build_frame", "with": [Color(0.27, 0.27, 0.28), SLATE]},
	"slot_chosen": {"size": Vector2(64, 60), "build": "build_frame", "with": [Color(0.62, 0.46, 0.2), SLATE]},
	"track": {"size": Vector2(160, 16), "build": "build_track"},
	"fill": {"size": Vector2(160, 16), "build": "build_fill"},
	"knob": {"size": Vector2(32, 32), "density": 1.0, "build": "build_knob"},
	"scroll": {"size": Vector2(14, 120), "build": "build_scroll"},
	"grabber": {"size": Vector2(14, 80), "build": "build_grabber"},
	"card": {"size": Vector2(290, 386), "build": "build_card"},
	"ribbon_passive": {"size": Vector2(280, 34), "build": "build_label", "with": [Color(0.045, 0.2, 0.19)]},
	"seal": {"size": Vector2(64, 64), "build": "build_seal"},
	"toggle_on": {"size": Vector2(72, 36), "density": 1.0, "build": "build_toggle", "with": [1.0, BRASS]},
	"toggle_off": {"size": Vector2(72, 36), "density": 1.0, "build": "build_toggle", "with": [-1.0, IRON]},
}

var parts: Dictionary = PARTS
var surfaces: Dictionary = SURFACES
var kit: TownKit
var half := Vector2.ZERO


func build(part: String) -> TownKit:
	kit = TownKit.new()
	TownProps.new(kit)
	kit.random.seed = hash(part)
	kit.define_shape("link", _create_link())
	for variant in TownKit.VARIANTS:
		kit.define_shape("plank_%d" % variant, kit.meshes.create_block(variant + 50, 0.02, 0.007))
	for surface: String in surfaces:
		for key: String in surfaces[surface]:
			kit.materials[surface].set_shader_parameter(key, surfaces[surface][key])
	kit.set_shader_value("has_exact_normals", true)
	half = (parts[part]["size"] as Vector2) / PIXELS_PER_METRE * 0.5
	callv(parts[part]["build"], parts[part].get("with", []))
	kit.finish()
	return kit


func build_board() -> void:
	kit.box("wood", Vector3(0, 0, -0.3), Vector3(half.x * 2.0 - 0.4, half.y * 2.0 - 0.4, 0.05), DARK_WOOD.darkened(0.7))
	_planks(Rect2(-half + Vector2(0.3, 0.3), half * 2.0 - Vector2(0.6, 0.6)), 11, DARK_WOOD, 3)
	var beam := 0.5
	for level: float in [-1.0, 1.0]:
		var y := level * (half.y - beam * 0.5 - 0.06)
		kit.beam(Vector3(-half.x + 0.08, y, 0.12), Vector3(half.x - 0.08, y, 0.12), Vector2(beam, 0.36), WORN_WOOD)
	for side: float in [-1.0, 1.0]:
		var x := side * (half.x - beam * 0.5 - 0.06)
		kit.beam(Vector3(x, -half.y + beam, 0.1), Vector3(x, half.y - beam, 0.1), Vector2(beam, 0.36), WORN_WOOD)
		for level: float in [-1.0, 1.0]:
			_corner_iron(Vector3(side * (half.x - 0.05), level * (half.y - 0.05), 0.4), Vector2(-side, -level), 1.0)


func build_plate(metal: Color) -> void:
	kit.put("quad", "cloth", Transform3D(Basis.from_scale(Vector3(half.x * 2.0 - 0.14, half.y * 2.0 - 0.14, 1.0)), Vector3.ZERO), LEATHER)
	_stitch(half - Vector2(0.27, 0.27))
	for level: float in [-1.0, 1.0]:
		var y := level * (half.y - 0.07)
		kit.beam(Vector3(-half.x + 0.05, y, 0.06), Vector3(half.x - 0.05, y, 0.06), Vector2(0.075, 0.1), metal.darkened(0.25), "metal")
	for side: float in [-1.0, 1.0]:
		var x := side * (half.x - 0.07)
		kit.beam(Vector3(x, -half.y + 0.05, 0.06), Vector3(x, half.y - 0.05, 0.06), Vector2(0.075, 0.1), metal.darkened(0.25), "metal")
		for level: float in [-1.0, 1.0]:
			_corner_iron(Vector3(side * (half.x - 0.03), level * (half.y - 0.03), 0.12), Vector2(-side, -level), 0.42, metal)


func build_card() -> void:
	build_plate(IRON.lightened(0.12))
	for level: float in [-1.0, 1.0]:
		var y := level * (half.y - 0.09)
		kit.box("metal", Vector3(0, y, 0.13), Vector3(1.5, 0.24, 0.07), IRON)
		for side: float in [-1.0, 0.0, 1.0]:
			kit.lump("metal", Vector3(side * 0.58, y, 0.19), Vector3.ONE * (0.14 if side else 0.2), BRASS if is_zero_approx(side) else IRON.lightened(0.35))


func build_button(wood: Color, metal: Color) -> void:
	kit.box("wood", Vector3(0, 0, -0.12), Vector3(half.x * 2.0 - 0.15, half.y * 2.0 - 0.15, 0.05), wood.darkened(0.8))
	_planks(Rect2(-half + Vector2(0.05, 0.05), half * 2.0 - Vector2(0.1, 0.1)), 2, wood, 1)
	for level: float in [-1.0, 1.0]:
		var y := level * (half.y - 0.055)
		kit.beam(Vector3(-half.x + 0.03, y, 0.07), Vector3(half.x - 0.03, y, 0.07), Vector2(0.075, 0.1), metal, "metal")
	for side: float in [-1.0, 1.0]:
		var x := side * (half.x - 0.11)
		kit.box("metal", Vector3(x, 0, 0.08), Vector3(0.19, half.y * 2.0 - 0.04, 0.09), metal)
		for level: float in [-1.0, 1.0]:
			kit.lump("metal", Vector3(x, level * (half.y - 0.2), 0.14), Vector3.ONE * 0.13, metal.lightened(0.3))


func build_sign() -> void:
	var bottom := -half.y
	var top := bottom + 1.45
	_planks(Rect2(-half.x + 0.08, bottom + 0.08, half.x * 2.0 - 0.16, 1.3), 3, WORN_WOOD, 1)
	for y: float in [bottom + 0.1, top - 0.1]:
		kit.beam(Vector3(-half.x + 0.03, y, 0.08), Vector3(half.x - 0.03, y, 0.08), Vector2(0.1, 0.11), IRON, "metal")
	for side: float in [-1.0, 1.0]:
		var x := side * (half.x - 0.2)
		kit.box("metal", Vector3(x, bottom + 0.72, 0.09), Vector3(0.24, 1.4, 0.08), IRON)
		for level: float in [0.25, 0.72, 1.2]:
			kit.lump("metal", Vector3(x, bottom + level, 0.15), Vector3.ONE * 0.13, IRON.lightened(0.3))
		_chain(Vector3(x, top - 0.02, 0.05), half.y + 0.1)


func build_label(cloth := OXBLOOD) -> void:
	var folds := func(across: float, down: float) -> Vector3:
		var x := (across - 0.5) * (half.x * 2.0 - 0.1)
		var y := (0.5 - down) * (half.y * 2.0 - 0.12)
		return Vector3(x, y + sin(across * 9.0) * 0.012, sin(across * 23.0 + down) * 0.03)
	kit.define_shape("strip", kit.meshes.create_grid(60, 4, folds))
	kit.put("strip", "banner", Transform3D.IDENTITY, cloth)
	for level: float in [-1.0, 1.0]:
		var y := level * (half.y - 0.12)
		kit.beam(Vector3(-half.x + 0.09, y, 0.05), Vector3(half.x - 0.09, y, 0.05), Vector2(0.025, 0.02), BRASS, "metal")
	for side: float in [-1.0, 1.0]:
		kit.lump("metal", Vector3(side * (half.x - 0.2), 0, 0.09), Vector3(0.16, 0.16, 0.1), BRASS.lightened(0.2))


func build_frame(metal: Color, ground := Color(0.06, 0.05, 0.045)) -> void:
	kit.box("plaster", Vector3(0, 0, -0.06), Vector3(half.x * 2.0 - 0.2, half.y * 2.0 - 0.2, 0.05), ground)
	for side: float in [-1.0, 1.0]:
		var edge := side * (half.x - 0.1)
		kit.beam(Vector3(-half.x + 0.03, edge, 0.06), Vector3(half.x - 0.03, edge, 0.06), Vector2(0.15, 0.13), metal, "metal")
		kit.beam(Vector3(edge, -half.y + 0.17, 0.05), Vector3(edge, half.y - 0.17, 0.05), Vector2(0.15, 0.13), metal, "metal")
		for level: float in [-1.0, 1.0]:
			kit.lump("metal", Vector3(edge, level * absf(edge), 0.14), Vector3.ONE * 0.13, metal.lightened(0.35))


func build_track() -> void:
	kit.box("metal", Vector3.ZERO, Vector3(half.x * 2.0 - 0.04, half.y * 2.0 - 0.04, 0.06), Color(0.035, 0.03, 0.028))
	for level: float in [-1.0, 1.0]:
		var y := level * (half.y - 0.045)
		kit.beam(Vector3(-half.x + 0.02, y, 0.06), Vector3(half.x - 0.02, y, 0.06), Vector2(0.06, 0.08), IRON, "metal")
	for side: float in [-1.0, 1.0]:
		kit.box("metal", Vector3(side * (half.x - 0.06), 0, 0.07), Vector3(0.1, half.y * 2.0 - 0.02, 0.1), IRON.lightened(0.1))


func build_fill() -> void:
	kit.box("metal", Vector3.ZERO, Vector3(half.x * 2.0 - 0.02, half.y * 2.0 - 0.16, 0.1), Color(0.72, 0.52, 0.2))


func build_knob() -> void:
	kit.put("tube", "metal", Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3(0.74, 0.12, 0.74)), Vector3.ZERO), BRASS.lightened(0.1))
	kit.lump("metal", Vector3(0, 0, 0.13), Vector3(0.36, 0.36, 0.2), BRASS.lightened(0.35))


func build_scroll() -> void:
	kit.box("wood", Vector3.ZERO, Vector3(half.x * 2.0 - 0.06, half.y * 2.0 - 0.02, 0.05), DARK_WOOD.darkened(0.4))


func build_grabber() -> void:
	kit.box("metal", Vector3.ZERO, Vector3(half.x * 2.0 - 0.08, half.y * 2.0 - 0.04, 0.1), BRASS.darkened(0.1))
	for side: float in [-1.0, 1.0]:
		kit.box("metal", Vector3(0, side * (half.y - 0.12), 0.06), Vector3(half.x * 2.0 - 0.03, 0.16, 0.1), IRON)


func build_seal() -> void:
	kit.materials["wax"] = _create_wax()
	for drip in 11:
		var angle := TAU * drip / 11.0 + kit.random.randf_range(-0.2, 0.2)
		var out := Vector3(cos(angle), sin(angle), 0) * kit.random.randf_range(0.5, 0.58)
		kit.lump("wax", out, Vector3(0.42, 0.42, 0.2) * kit.random.randf_range(0.85, 1.15), WAX)
	kit.lump("wax", Vector3(0, 0, -0.02), Vector3(1.25, 1.25, 0.26), WAX)
	kit.put("tube", "wax", Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3(0.96, 0.1, 0.96)), Vector3(0, 0, 0.1)), WAX.darkened(0.3))
	kit.define_shape("rim", kit.meshes.create_lathe([Vector2(0.44, 0), Vector2(0.5, 0.08), Vector2(0.56, 0)], 32))
	kit.put("rim", "wax", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.19)), WAX.lightened(0.1))
	var crown := PackedVector2Array([Vector2(-0.24, -0.2), Vector2(0.24, -0.2), Vector2(0.28, 0.17), Vector2(0.13, 0.02), Vector2(0, 0.25), Vector2(-0.13, 0.02), Vector2(-0.28, 0.17)])
	for index in crown.size():
		var from := crown[index]
		var to := crown[(index + 1) % crown.size()]
		kit.beam(Vector3(from.x, from.y, 0.22), Vector3(to.x, to.y, 0.22), Vector2(0.06, 0.08), WAX.lightened(0.18), "wax")


func build_toggle(side: float, metal: Color) -> void:
	kit.box("wood", Vector3.ZERO, Vector3(half.x * 2.0 - 0.1, half.y * 1.5, 0.06), DARK_WOOD.darkened(0.45))
	for level: float in [-1.0, 1.0]:
		kit.beam(Vector3(-half.x + 0.04, level * half.y * 0.76, 0.06), Vector3(half.x - 0.04, level * half.y * 0.76, 0.06), Vector2(0.09, 0.1), IRON, "metal")
		kit.box("metal", Vector3(level * (half.x - 0.08), 0, 0.06), Vector3(0.12, half.y * 1.6, 0.1), IRON)
	if side > 0.0:
		kit.box("metal", Vector3(-0.32, 0, 0.05), Vector3(0.95, half.y * 1.1, 0.03), BRASS.darkened(0.25))
	kit.put("tube", "metal", Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3(0.78, 0.14, 0.78)), Vector3(side * 0.42, 0, 0.12)), metal.lightened(0.15))
	kit.lump("metal", Vector3(side * 0.42, 0, 0.27), Vector3(0.34, 0.34, 0.16), metal.lightened(0.4))


func _stitch(reach: Vector2) -> void:
	var stitch := 0.2
	for side: float in [-1.0, 1.0]:
		var x := -reach.x + stitch
		while x < reach.x - stitch:
			kit.beam(Vector3(x, side * reach.y, 0.04), Vector3(x + stitch * 0.6, side * reach.y + 0.012, 0.04), Vector2(0.035, 0.03), THREAD, "cloth")
			x += stitch
		var y := -reach.y + stitch
		while y < reach.y - stitch:
			kit.beam(Vector3(side * reach.x, y, 0.04), Vector3(side * reach.x + 0.012, y + stitch * 0.6, 0.04), Vector2(0.035, 0.03), THREAD, "cloth")
			y += stitch


func _planks(area: Rect2, rows: int, color: Color, joints: int) -> void:
	var tall := area.size.y / rows
	for row in rows:
		var from := area.position.x
		var y := area.position.y + (row + 0.5) * tall
		var cuts := joints if joints == 1 else kit.random.randi_range(1, joints)
		for cut in cuts:
			var to := area.end.x
			if cut < cuts - 1:
				to = from + (area.end.x - from) * kit.random.randf_range(0.3, 0.7)
			var center := Vector3((from + to) * 0.5, y, kit.random.randf_range(-0.012, 0.012))
			var tilt := Vector3(kit.random.randf_range(-0.01, 0.01), 0, kit.random.randf_range(-0.003, 0.003))
			kit.box("wood", center, Vector3(to - from - 0.025, tall - 0.02, 0.12), color, tilt)
			if joints > 1:
				for end: float in [from + 0.16, to - 0.16]:
					kit.lump("metal", Vector3(end, y + kit.random.randf_range(-0.1, 0.1), 0.08), Vector3(0.12, 0.12, 0.08), IRON.darkened(0.2))
			from = to


func _corner_iron(corner: Vector3, inward: Vector2, size: float, metal := IRON) -> void:
	var wide := 0.42 * size
	var arm := 1.15 * size
	kit.box("metal", corner + Vector3(inward.x * arm * 0.5, inward.y * wide * 0.5, 0), Vector3(arm, wide, 0.05), metal)
	kit.box("metal", corner + Vector3(inward.x * wide * 0.5, inward.y * arm * 0.5, 0.01), Vector3(wide, arm, 0.05), metal)
	for spot: Vector2 in [Vector2(0.5, 0.5), Vector2(2.2, 0.5), Vector2(0.5, 2.2)]:
		var at := corner + Vector3(inward.x * wide * spot.x, inward.y * wide * spot.y, 0.05)
		kit.lump("metal", at, Vector3(0.22, 0.22, 0.14) * maxf(size, 0.5), metal.lightened(0.3))


func _chain(from: Vector3, to_height: float) -> void:
	var link := 0.17
	var at := from + Vector3.UP * link * 0.5
	var is_flat := true
	while at.y < to_height:
		var turn := Basis.IDENTITY if is_flat else Basis(Vector3.UP, PI * 0.42)
		kit.put("link", "metal", Transform3D(turn * Basis.from_scale(Vector3(0.16, 0.24, 0.16)), at), kit.vary(IRON.lightened(0.15)))
		at.y += link
		is_flat = not is_flat


func _create_wax() -> ShaderMaterial:
	var wax := (kit.materials["cloth"] as ShaderMaterial).duplicate() as ShaderMaterial
	for key: String in ["contrast", "bump", "streaks"]:
		wax.set_shader_parameter(key, 0.15)
	wax.set_shader_parameter("base_roughness", 0.32)
	return wax


func _create_link() -> ArrayMesh:
	var bend := func(around: float, across: float) -> Vector3:
		var ring := around * TAU
		var tube := -across * TAU
		var out := 0.5 + cos(tube) * 0.13
		return Vector3(cos(ring) * out, sin(ring) * out, sin(tube) * 0.13)
	return kit.meshes.create_grid(18, 6, bend)
