extends Node

const TownKit := preload("res://tools/town/town_kit.gd")
const TownScene := preload("res://tools/town/town_scene.gd")
const LIGHT_SHADER := preload("res://tools/town/town_light.gdshader")
const MASK_SHADER := preload("res://tools/town/town_mask.gdshader")
const PICTURE_SIZE := Vector2(1760, 960)
const FOCAL_PIXELS := 1250.0
const CAMERA_HEIGHT := 11.0
const CAMERA_PITCH_DEGREES := -4.5
const WARM_UP_FRAMES := 2
const PREVIEW_DENSITY := 0.75
const FINAL_DENSITY := 1.5
const LIGHT_DENSITY := 0.75
const DEPTH_DENSITY := 0.5
const MASK_DENSITY := 0.5
const PICTURE_QUALITY := 0.93
const PLACE_PASS := 1
const DEPTH_PASS := 2
const OUTPUT := "res://out/"

var _view := SubViewport.new()
var _canvas := SubViewport.new()
var _camera := Camera3D.new()
var _environment := Environment.new()
var _moon := DirectionalLight3D.new()
var _kit: TownKit


func _ready() -> void:
	var is_final := "final" in OS.get_cmdline_user_args()
	var density := FINAL_DENSITY if is_final else PREVIEW_DENSITY
	_view.size = Vector2i(PICTURE_SIZE * density)
	_view.msaa_3d = Viewport.MSAA_2X if is_final else Viewport.MSAA_DISABLED
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_view.positional_shadow_atlas_size = 8192
	add_child(_view)
	_canvas.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_canvas)
	_add_camera()
	_add_moon()
	_add_environment()
	_kit = TownScene.new().build()
	_view.add_child(_kit)
	_describe_chimneys()
	if "picture" in OS.get_cmdline_user_args():
		(await _draw()).save_webp(OUTPUT + "town.webp", true, PICTURE_QUALITY)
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
	_show_plain_values()
	_kit.set_shader_value("bake_pass", DEPTH_PASS)
	var depth := await _draw()
	depth.resize(int(PICTURE_SIZE.x * DEPTH_DENSITY), int(PICTURE_SIZE.y * DEPTH_DENSITY), Image.INTERPOLATE_NEAREST)
	depth.save_png(OUTPUT + "town_depth.png")
	_kit.set_shader_value("bake_pass", PLACE_PASS)
	await _bake_masks(_texture(await _draw()))


func _bake_masks(places: Texture2D) -> void:
	for place: String in TownScene.PLACES:
		var values := {
			"places": places,
			"place": TownScene.PLACES[place]["id"],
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
		print("CHIMNEY %d %d depth %.1f" % [point.x, point.y, -seen.z])


func _show_plain_values() -> void:
	_moon.visible = false
	_view.msaa_3d = Viewport.MSAA_DISABLED
	_environment.ambient_light_energy = 0.0
	_environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	_environment.tonemap_exposure = 1.0
	_environment.ssao_enabled = false
	_environment.ssr_enabled = false
	_environment.glow_enabled = false
	_environment.fog_enabled = false
	_environment.volumetric_fog_enabled = false
	_environment.adjustment_enabled = false


func _add_camera() -> void:
	_camera.position = Vector3(0.0, CAMERA_HEIGHT, 0.0)
	_camera.rotation_degrees.x = CAMERA_PITCH_DEGREES
	_camera.fov = rad_to_deg(2.0 * atan(PICTURE_SIZE.y * 0.5 / FOCAL_PIXELS))
	_camera.near = 1.0
	_camera.far = 2500.0
	_view.add_child(_camera)


func _add_moon() -> void:
	_moon.look_at_from_position(Vector3(26.0, 38.0, -30.0), Vector3(0.0, 0.0, -48.0))
	_moon.light_color = Color(0.62, 0.74, 0.9)
	_moon.light_energy = 2.0
	_moon.light_angular_distance = 0.6
	_moon.shadow_enabled = true
	_moon.directional_shadow_max_distance = 190.0
	_moon.light_volumetric_fog_energy = 0.6
	_view.add_child(_moon)


func _add_environment() -> void:
	_environment.background_mode = Environment.BG_COLOR
	_environment.background_color = Color.BLACK
	_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_environment.ambient_light_color = Color(0.42, 0.49, 0.57)
	_environment.ambient_light_energy = 0.27
	_environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_environment.tonemap_exposure = 1.25
	_environment.tonemap_white = 5.0
	_environment.ssao_enabled = true
	_environment.ssao_radius = 1.2
	_environment.ssao_intensity = 3.2
	_environment.ssao_light_affect = 0.25
	_environment.ssr_enabled = true
	_environment.glow_enabled = true
	_environment.glow_intensity = 0.7
	_environment.glow_bloom = 0.04
	_environment.fog_enabled = true
	_environment.fog_mode = Environment.FOG_MODE_DEPTH
	_environment.fog_light_color = Color(0.085, 0.112, 0.14)
	_environment.fog_depth_begin = 58.0
	_environment.fog_depth_end = 520.0
	_environment.fog_depth_curve = 0.62
	_environment.fog_density = 0.78
	_environment.volumetric_fog_enabled = true
	_environment.volumetric_fog_density = 0.008
	_environment.volumetric_fog_albedo = Color(0.75, 0.8, 0.86)
	_environment.volumetric_fog_length = 150.0
	_environment.volumetric_fog_temporal_reprojection_enabled = false
	_environment.adjustment_enabled = true
	_environment.adjustment_contrast = 1.08
	_environment.adjustment_saturation = 0.88
	var world := WorldEnvironment.new()
	world.environment = _environment
	_view.add_child(world)
