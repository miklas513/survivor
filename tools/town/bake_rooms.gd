extends Node

const MenuRooms := preload("res://tools/town/menu_rooms.gd")
const PICTURE_SIZE := Vector2(1760, 960)
const FOCAL_PIXELS := 1500.0
const DISTANCE := 10.0
const EYE_HEIGHT := 2.27
const PREVIEW_DENSITY := 0.75
const FINAL_DENSITY := 1.25
const WARM_UP_FRAMES := 2
const QUALITY := 0.9
const OUTPUT := "res://out/"


func _ready() -> void:
	var wanted := OS.get_cmdline_user_args()
	for room: String in MenuRooms.ROOMS:
		if room in wanted:
			await _bake(room, FINAL_DENSITY if "final" in wanted else PREVIEW_DENSITY)
	get_tree().quit()


func _bake(room: String, density: float) -> void:
	var look: Dictionary = MenuRooms.ROOMS[room]
	var view := SubViewport.new()
	view.size = Vector2i(PICTURE_SIZE * density)
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_2X
	view.positional_shadow_atlas_size = 4096
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	_add_camera(view)
	_add_moon(view, look["moon"])
	_add_environment(view, look)
	view.add_child(MenuRooms.new().build(room))
	for frame in WARM_UP_FRAMES:
		await RenderingServer.frame_post_draw
	var picture := view.get_texture().get_image()
	picture.convert(Image.FORMAT_RGB8)
	picture.save_webp(OUTPUT + "room_%s.webp" % room, true, QUALITY)
	if density < FINAL_DENSITY:
		picture.save_png(OUTPUT + "room_%s.png" % room)
	view.free()


func _add_camera(view: SubViewport) -> void:
	var camera := Camera3D.new()
	camera.position = Vector3(0.0, EYE_HEIGHT, DISTANCE)
	camera.fov = rad_to_deg(2.0 * atan(PICTURE_SIZE.y * 0.5 / FOCAL_PIXELS))
	view.add_child(camera)


func _add_moon(view: SubViewport, energy: float) -> void:
	var moon := DirectionalLight3D.new()
	moon.look_at_from_position(Vector3(-5.0, 9.0, 8.0), Vector3.ZERO)
	moon.light_color = Color(0.6, 0.73, 0.95)
	moon.light_energy = energy
	moon.shadow_enabled = true
	moon.shadow_bias = 0.03
	moon.directional_shadow_max_distance = 30.0
	view.add_child(moon)


func _add_environment(view: SubViewport, look: Dictionary) -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color.BLACK
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = look["ambient"]
	environment.ambient_light_energy = look["ambient_energy"]
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.25
	environment.tonemap_white = 5.0
	environment.ssao_enabled = true
	environment.ssao_radius = 0.7
	environment.ssao_intensity = 3.0
	environment.ssao_light_affect = 0.2
	environment.glow_enabled = true
	environment.glow_intensity = 0.5
	environment.adjustment_enabled = true
	environment.adjustment_contrast = 1.06
	environment.adjustment_saturation = 0.92
	var world := WorldEnvironment.new()
	world.environment = environment
	view.add_child(world)
