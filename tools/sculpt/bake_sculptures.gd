extends Node

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const BAKE_SHADER := preload("res://tools/sculpt/sculpt_bake.gdshader")
const SculptFiles := preload("res://tools/sculpt/sculpt_files.gd")
const OUTPUT := "res://out/"
const DRAFT := "draft"
const COLOR := 0
const NORMAL := 1
const MATTER := 2
const SPREAD_STEPS := 14

var _oversampling := 2


func _ready() -> void:
	DirAccess.make_dir_absolute(OUTPUT)
	var subjects := OS.get_cmdline_user_args()
	if DRAFT in subjects:
		subjects.erase(DRAFT)
		_oversampling = 1
	for subject in subjects:
		await _bake(subject)
	get_tree().quit()


func _bake(subject: String) -> void:
	var started := Time.get_ticks_msec()
	var sculpture := Sculpture.new()
	var recipe := SculptFiles.get_recipe(subject)
	recipe.build(sculpture)
	var look: Dictionary = recipe.call(SculptFiles.BAKE_LOOK_METHOD) if recipe.has_method(SculptFiles.BAKE_LOOK_METHOD) else {}
	var mesh := load(SculptFiles.get_mesh_path(subject)) as Mesh
	var layers: Array[Image] = []
	for layer: int in [COLOR, NORMAL, MATTER]:
		layers.append(await _render(sculpture, mesh, layer, look))
	_save(subject + "_color", layers[COLOR], layers[MATTER], 0)
	_save(subject + "_form", layers[NORMAL], layers[MATTER], 1)
	print("%s baked in %d ms" % [subject, Time.get_ticks_msec() - started])


func _render(sculpture: Sculpture, mesh: Mesh, layer: int, look: Dictionary) -> Image:
	var view := SubViewport.new()
	view.size = Vector2i.ONE * sculpture.texture_size * _oversampling
	view.own_world_3d = true
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 1.0, 9.0)
	view.add_child(camera)
	var body := MeshInstance3D.new()
	body.mesh = mesh
	body.extra_cull_margin = 1000.0
	var material := ShaderMaterial.new()
	material.shader = BAKE_SHADER
	material.set_shader_parameter("pieces", ImageTexture.create_from_image(sculpture.to_image()))
	material.set_shader_parameter("piece_count", sculpture.pieces.size())
	material.set_shader_parameter("layer", layer)
	material.set_shader_parameter("has_headwear", sculpture.headwear_triangles > 0)
	for parameter: String in look:
		material.set_shader_parameter(parameter, look[parameter])
	body.material_override = material
	view.add_child(body)
	add_child(view)
	for frame in 3:
		await RenderingServer.frame_post_draw
	var picture := view.get_texture().get_image()
	view.queue_free()
	picture.convert(Image.FORMAT_RGBA8)
	return picture


func _save(file: String, picture: Image, matter: Image, channel: int) -> void:
	var size := picture.get_width() / _oversampling
	var sums := PackedVector4Array()
	var extras := PackedFloat32Array()
	for y in size:
		for x in size:
			var sum := Vector4.ZERO
			var extra := 0.0
			for step in _oversampling * _oversampling:
				var spot := Vector2i(x, y) * _oversampling + Vector2i(step % _oversampling, step / _oversampling)
				var color := picture.get_pixelv(spot)
				if color.a > 0.5:
					sum += Vector4(color.r, color.g, color.b, 1.0)
					extra += matter.get_pixelv(spot)[channel]
			sums.append(sum / maxf(sum.w, 1.0) if sum.w > 0.0 else Vector4.ZERO)
			extras.append(extra / maxf(sum.w, 1.0))
	_spread(sums, extras, size)
	var result := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for index in sums.size():
		var texel := sums[index]
		result.set_pixel(index % size, index / size, Color(texel.x, texel.y, texel.z, extras[index]))
	result.save_webp(OUTPUT + file + ".webp")


func _spread(sums: PackedVector4Array, extras: PackedFloat32Array, size: int) -> void:
	for round_index in SPREAD_STEPS:
		var old := sums.duplicate()
		for index in old.size():
			if old[index].w > 0.0:
				continue
			for step: int in [1, -1, size, -size]:
				var near := index + step
				if near >= 0 and near < old.size() and old[near].w > 0.0:
					sums[index] = old[near]
					extras[index] = extras[near]
					break
