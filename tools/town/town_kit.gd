extends Node3D

const TownMeshes := preload("res://tools/town/town_meshes.gd")
const SURFACE := preload("res://tools/town/town_surface.gdshader")
const GLOW := preload("res://tools/town/town_glow.gdshader")
const VARIANTS := 6
const PLACE_STEPS := 8.0
const GLOW_STEPS := 8.0
const SURFACES := {
	"stone":
	{"noise_scale": 3.2, "contrast": 0.75, "bump": 1.0, "edge_wear": 0.35, "moss": 0.5, "wetness": 0.5},
	"wood":
	{"noise_scale": 11.0, "contrast": 0.85, "bump": 0.8, "grain": 1.0, "edge_wear": 0.4, "wetness": 0.2},
	"slate":
	{
		"noise_scale": 6.0, "contrast": 0.6, "bump": 0.6, "edge_wear": 0.5, "moss": 0.7,
		"wetness": 0.7, "base_roughness": 0.62
	},
	"plaster": {"noise_scale": 1.6, "contrast": 0.6, "bump": 0.7, "streaks": 0.75, "moss": 0.15},
	"metal":
	{
		"noise_scale": 9.0, "contrast": 0.6, "bump": 0.3, "edge_wear": 0.8, "base_metallic": 0.75,
		"base_roughness": 0.45
	},
	"cloth": {"noise_scale": 7.0, "contrast": 0.5, "bump": 0.3, "streaks": 0.4},
	"banner": {"noise_scale": 5.0, "contrast": 0.5, "bump": 0.3, "streaks": 0.5},
	"earth": {"noise_scale": 1.1, "contrast": 0.5, "bump": 0.9, "turf": 1.0},
	"river": {"noise_scale": 0.9, "contrast": 0.35, "bump": 0.35, "base_roughness": 0.14, "sheen": 0.35},
	"cobble":
	{"noise_scale": 5.0, "contrast": 0.6, "bump": 0.5, "moss": 0.35, "wetness": 1.0, "base_roughness": 0.7},
	"leaf": {"noise_scale": 5.0, "contrast": 0.7, "bump": 0.4},
	"water": {"noise_scale": 0.6, "contrast": 0.2, "bump": 0.04, "wetness": 1.0, "base_roughness": 0.06, "sheen": 0.16},
}

var place := 0
var random := RandomNumberGenerator.new()
var meshes := TownMeshes.new()
var materials := {}
var flickering_lights: Array[Light3D] = []
var chimneys: Array[Vector3] = []

var _frames: Array[Transform3D] = [Transform3D.IDENTITY]
var _batches := {}
var _library := {}


func _init() -> void:
	random.seed = 4711
	for surface: String in SURFACES:
		var material := ShaderMaterial.new()
		material.shader = SURFACE
		for key: String in SURFACES[surface]:
			material.set_shader_parameter(key, SURFACES[surface][key])
		materials[surface] = material
	for glow: String in ["glass", "flame"]:
		var material := ShaderMaterial.new()
		material.shader = GLOW
		material.set_shader_parameter("leaded", glow == "glass")
		materials[glow] = material
	for index in VARIANTS:
		_library["block_%d" % index] = meshes.create_block(index, 0.06, 0.05)
		_library["plank_%d" % index] = meshes.create_block(index + 50, 0.035, 0.03)
		_library["cobble_%d" % index] = meshes.create_lump(index, 4.5, 0.42)
		_library["lump_%d" % index] = meshes.create_lump(index + 20, 2.2, 0.6)
	_library["quad"] = meshes.create_plate(
		[Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]
	)


func push(at: Vector3, yaw_degrees := 0.0) -> void:
	_frames.append(_frames[-1] * Transform3D(Basis(Vector3.UP, deg_to_rad(yaw_degrees)), at))


func enlarge(share: float) -> void:
	_frames[-1] = _frames[-1] * Transform3D(Basis.from_scale(Vector3.ONE * share), Vector3.ZERO)


func pop() -> void:
	_frames.pop_back()


func to_world(point: Vector3) -> Vector3:
	return _frames[-1] * point


func define_shape(shape: String, mesh: Mesh) -> void:
	_library[shape] = mesh


func put(shape: String, surface: String, at: Transform3D, color: Color, glow := 0.0) -> void:
	var name_in_library := shape if _library.has(shape) else shape + "_%d" % (random.randi() % VARIANTS)
	var info := Color(place / PLACE_STEPS, random.randf(), glow / GLOW_STEPS, 0.0)
	var items: Array = _batches.get_or_add([name_in_library, surface], [])
	items.append([_frames[-1] * at, color.srgb_to_linear(), info])


func vary(color: Color, amount := 0.16) -> Color:
	var level := 1.0 + random.randf_range(-amount, amount)
	var warmth := random.randf_range(-amount, amount) * 0.3
	return Color(color.r * level * (1.0 + warmth), color.g * level, color.b * level * (1.0 - warmth))


func box(
	surface: String, center: Vector3, size: Vector3, color: Color, turn := Vector3.ZERO
) -> void:
	var basis := Basis.from_euler(turn) * Basis.from_scale(size)
	var shape := "plank" if surface == "wood" else "block"
	put(shape, surface, Transform3D(basis, center), vary(color))


func lump(surface: String, center: Vector3, size: Vector3, color: Color) -> void:
	var basis := Basis(Vector3.UP, random.randf() * TAU) * Basis.from_scale(size)
	put("lump", surface, Transform3D(basis, center), vary(color))


func beam(from: Vector3, to: Vector3, thickness: Vector2, color: Color, surface := "wood") -> void:
	var direction := (to - from).normalized()
	var reference := Vector3.BACK if absf(direction.y) > 0.9 else Vector3.UP
	var side := reference.cross(direction).normalized()
	var up := direction.cross(side)
	var basis := Basis(side * thickness.x, up * thickness.y, direction * from.distance_to(to))
	put("plank", surface, Transform3D(basis, (from + to) * 0.5), vary(color))


func pane(center: Vector3, size: Vector2, color: Color, glow: float, surface := "glass") -> void:
	var basis := Basis.from_scale(Vector3(size.x, size.y, 1.0))
	put("quad", surface, Transform3D(basis, center), color, glow)


func sheet(corners: Array[Vector3], surface: String, color: Color) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index: int in [0, 2, 1, 0, 3, 2]:
		tool.add_vertex(corners[index])
	tool.generate_normals()
	var shape := "sheet_%d" % _library.size()
	_library[shape] = tool.commit()
	put(shape, surface, Transform3D.IDENTITY, color)


func stones(
	corners: Array[Vector3], stone: Vector3, color: Color, is_open := Callable()
) -> void:
	var up := corners[3] - corners[0]
	var normal := (corners[1] - corners[0]).cross(up).normalized()
	var rows := maxi(1, roundi(up.length() / stone.y))
	var row_height := up.length() / rows
	if is_open.is_null():
		var back: Array[Vector3] = []
		for corner in corners:
			back.append(corner - normal * stone.z * 0.32)
		sheet(back, "plaster", color.darkened(0.62))
	for row in rows:
		var level := (row + 0.5) / rows
		var left := corners[0].lerp(corners[3], level)
		var right := corners[1].lerp(corners[2], level)
		var length := left.distance_to(right)
		var along := (right - left).normalized()
		var at := -random.randf() * stone.x
		while at < length:
			var piece := stone.x * random.randf_range(0.6, 1.45)
			var from := maxf(at, 0.0)
			var to := minf(at + piece, length)
			at += piece
			var middle := (from + to) * 0.5
			if to - from < stone.x * 0.2 or _is_open(is_open, middle, level * up.length()):
				continue
			var basis := (
				Basis(along, normal.cross(along), normal)
				* Basis.from_euler(Vector3(0.0, 0.0, random.randf_range(-0.02, 0.02)))
				* Basis.from_scale(Vector3(to - from - 0.012, row_height - 0.012, stone.z))
			)
			var out := normal * random.randf_range(-0.05, 0.05)
			put("block", "stone", Transform3D(basis, left + along * middle + out), vary(color, 0.26))


func shingles(corners: Array[Vector3], tile: Vector2, color: Color, sag := 0.0) -> void:
	var back: Array[Vector3] = []
	for corner in corners:
		back.append(corner - Vector3.UP * (0.06 + sag * 0.9))
	sheet(back, "wood", color.darkened(0.7))
	var slope := (corners[3] + corners[2] - corners[0] - corners[1]) * 0.5
	var rows := maxi(1, roundi(slope.length() / tile.y))
	for row in rows + 1:
		var level := float(row) / rows
		var left := corners[0].lerp(corners[3], level)
		var right := corners[1].lerp(corners[2], level)
		var length := left.distance_to(right)
		if length < tile.x * 0.4:
			continue
		var along := (right - left).normalized()
		var normal := along.cross(slope).normalized()
		var count := maxi(1, roundi(length / tile.x))
		var width := length / count
		for column in count + 1:
			if random.randf() < 0.012:
				continue
			var share := clampf((column + 0.5 * (row % 2)) / count, 0.0, 1.0)
			var dip := Vector3.DOWN * sag * sin(PI * share) * (0.35 + 0.65 * level)
			var basis := (
				Basis(along, normal.cross(along), normal)
				* Basis.from_euler(
					Vector3(random.randf_range(0.09, 0.18), 0.0, random.randf_range(-0.05, 0.05))
				)
				* Basis.from_scale(
					Vector3(width * 0.99, tile.y * random.randf_range(1.35, 1.65), 0.07)
				)
			)
			var center := left + along * length * share + dip + normal * 0.03
			put("plank", "slate", Transform3D(basis, center), vary(color, 0.3))


func light(at: Vector3, color: Color, energy: float, reach: float, has_shadow := false) -> void:
	var lamp := OmniLight3D.new()
	lamp.position = _frames[-1] * at
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.omni_range = reach * _frames[-1].basis.get_scale().x
	lamp.omni_attenuation = 1.3
	lamp.light_size = 0.15
	lamp.shadow_enabled = has_shadow
	lamp.shadow_blur = 1.6
	lamp.light_volumetric_fog_energy = 0.9
	flickering_lights.append(lamp)
	add_child(lamp)


func finish() -> void:
	for key: Array in _batches:
		var items: Array = _batches[key]
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.use_colors = true
		batch.use_custom_data = true
		batch.mesh = _library[key[0]]
		batch.instance_count = items.size()
		for index in items.size():
			batch.set_instance_transform(index, items[index][0])
			batch.set_instance_color(index, items[index][1])
			batch.set_instance_custom_data(index, items[index][2])
		var node := MultiMeshInstance3D.new()
		node.multimesh = batch
		node.material_override = materials[key[1]]
		add_child(node)


func set_shader_value(key: String, value: Variant) -> void:
	for material: ShaderMaterial in materials.values():
		material.set_shader_parameter(key, value)


func _is_open(is_open: Callable, along: float, height: float) -> bool:
	return not is_open.is_null() and is_open.call(along, height)
