extends Node

const TownKit := preload("res://tools/town/town_kit.gd")
const TownScene := preload("res://tools/town/town_scene.gd")
const LIGHT_SHADER := preload("res://tools/town/town_light.gdshader")
const MASK_SHADER := preload("res://tools/town/town_mask.gdshader")
const PICTURE_SIZE := Vector2(1760, 960)
const FOCAL_PIXELS := 2280.0
const PITCH_DEGREES := 55.0
const DISTANCE := 130.0
const LOOK_AT := Vector3(0.0, 0.0, 1.0)
const WARM_UP_FRAMES := 2
const PREVIEW_DENSITY := 1.0
const FINAL_DENSITY := 1.5
const LIGHT_DENSITY := 0.75
const MASK_DENSITY := 0.5
const PICTURE_QUALITY := 0.93
const PLACE_PASS := 1
const OUTPUT := "res://out/"

var _view := SubViewport.new()
var _canvas := SubViewport.new()
var _camera := Camera3D.new()
var _environment := Environment.new()
var _moon := DirectionalLight3D.new()
var _fill := DirectionalLight3D.new()
var _kit: TownKit


func _ready() -> void:
	var is_final := "final" in OS.get_cmdline_user_args()
	var density := FINAL_DENSITY if is_final else PREVIEW_DENSITY
	_view.size = Vector2i(PICTURE_SIZE * density)
	_view.msaa_3d = Viewport.MSAA_2X if is_final else Viewport.MSAA_DISABLED
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_view.positional_shadow_atlas_size = 8192
	RenderingServer.directional_shadow_atlas_set_size(8192, false)
	add_child(_view)
	_canvas.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_canvas)
	_add_camera()
	_add_sky_light()
	_add_environment()
	_kit = TownScene.new().build()
	_view.add_child(_kit)
	_describe_chimneys()
	if "picture" in OS.get_cmdline_user_args():
		(await _draw()).save_webp(OUTPUT + "town.webp", true, PICTURE_QUALITY)
	elif "masks" in OS.get_cmdline_user_args():
		await _bake_masks()
	else:
		await _bake_layers()
	get_tree().quit()


func _bake_layers() -> void:
	var lit := await _draw()
	lit.save_webp(OUTPUT + "town.webp", true, PICTURE_QUALITY)
	for lamp in _kit.flickering_lights:
		lamp.visible = false
	_kit.set_shader_value("flicker_level", 0.0)
	var unlit := await _draw()
	var light := await _compose(
		LIGHT_SHADER, LIGHT_DENSITY, {"lit": _texture(lit), "unlit": _texture(unlit)}
	)
	light.save_webp(OUTPUT + "town_light.webp", true, PICTURE_QUALITY)
	await _bake_masks()


func _bake_masks() -> void:
	_show_plain_values()
	_kit.set_shader_value("bake_pass", PLACE_PASS)
	var places := _texture(await _draw())
	var marks := TownScene.PLACES.merged(TownScene.MARKED_HOUSES)
	for place: String in marks:
		var values := {
			"places": places,
			"place": marks[place]["id"],
			"pixel": Vector2.ONE / (PICTURE_SIZE * MASK_DENSITY)
		}
		var mask := await _compose(MASK_SHADER, MASK_DENSITY, values)
		var area := _find_used_area(mask)
		mask.get_region(area).save_png(OUTPUT + "place_%s.png" % place)
		print("PLACE %s %s" % [place, Rect2(Vector2(area.position) / MASK_DENSITY, Vector2(area.size) / MASK_DENSITY)])


func _find_used_area(mask: Image) -> Rect2i:
	var first := mask.get_size()
	var last := Vector2i.ZERO
	for y in mask.get_height():
		for x in mask.get_width():
			if mask.get_pixel(x, y).g > 0.01:
				first = Vector2i(mini(first.x, x), mini(first.y, y))
				last = Vector2i(maxi(last.x, x), maxi(last.y, y))
	return Rect2i(first, last - first + Vector2i.ONE)


func _draw() -> Image:
	for frame in WARM_UP_FRAMES:
		await RenderingServer.frame_post_draw
	print("drawn after %d s" % (Time.get_ticks_msec() / 1000))
	return _view.get_texture().get_image()


func _compose(shader: Shader, density: float, values: Dictionary) -> Image:
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var material := ShaderMaterial.new()
	material.shader = shader
	for key: String in values:
		material.set_shader_parameter(key, values[key])
	var surface := ColorRect.new()
	surface.material = material
	surface.size = PICTURE_SIZE * density
	_canvas.size = Vector2i(surface.size)
	_canvas.add_child(surface)
	for frame in WARM_UP_FRAMES:
		await RenderingServer.frame_post_draw
	var image := _canvas.get_texture().get_image()
	surface.free()
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	image.convert(Image.FORMAT_RGB8)
	return image


func _texture(image: Image) -> ImageTexture:
	return ImageTexture.create_from_image(image)


func _describe_chimneys() -> void:
	for chimney in _kit.chimneys:
		var seen := _camera.global_transform.affine_inverse() * chimney
		var point := PICTURE_SIZE * 0.5 + Vector2(seen.x, -seen.y) / -seen.z * FOCAL_PIXELS
		print("CHIMNEY %d %d" % [point.x, point.y])


func _show_plain_values() -> void:
	_moon.visible = false
	_fill.visible = false
	_view.msaa_3d = Viewport.MSAA_DISABLED
	_environment.ambient_light_energy = 0.0
	_environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	_environment.tonemap_exposure = 1.0
	_environment.ssao_enabled = false
	_environment.glow_enabled = false
	_environment.adjustment_enabled = false


func _add_camera() -> void:
	var pitch := deg_to_rad(PITCH_DEGREES)
	_camera.position = Vector3(0.0, sin(pitch), cos(pitch)) * DISTANCE + LOOK_AT
	_camera.rotation.x = -pitch
	_camera.fov = rad_to_deg(2.0 * atan(PICTURE_SIZE.y * 0.5 / FOCAL_PIXELS))
	_camera.near = 60.0
	_camera.far = 260.0
	_view.add_child(_camera)


func _add_sky_light() -> void:
	_moon.look_at_from_position(Vector3(34.0, 60.0, 12.0), Vector3.ZERO)
	_moon.light_color = Color(0.66, 0.77, 0.95)
	_moon.light_energy = 3.1
	_moon.light_angular_distance = 0.5
	_moon.shadow_enabled = true
	_moon.shadow_bias = 0.05
	_moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_moon.directional_shadow_max_distance = 200.0
	_view.add_child(_moon)
	_fill.look_at_from_position(Vector3(-40.0, 46.0, 40.0), Vector3.ZERO)
	_fill.light_color = Color(0.55, 0.62, 0.8)
	_fill.light_energy = 0.55
	_view.add_child(_fill)


func _add_environment() -> void:
	_environment.background_mode = Environment.BG_COLOR
	_environment.background_color = Color.BLACK
	_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_environment.ambient_light_color = Color(0.44, 0.52, 0.64)
	_environment.ambient_light_energy = 0.95
	_environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_environment.tonemap_exposure = 1.3
	_environment.tonemap_white = 5.0
	_environment.ssao_enabled = true
	_environment.ssao_radius = 1.6
	_environment.ssao_intensity = 3.0
	_environment.ssao_light_affect = 0.2
	_environment.glow_enabled = true
	_environment.glow_intensity = 0.6
	_environment.adjustment_enabled = true
	_environment.adjustment_contrast = 1.06
	_environment.adjustment_saturation = 0.95
	var world := WorldEnvironment.new()
	world.environment = _environment
	_view.add_child(world)
