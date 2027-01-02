extends Node

const OUTPUT := "res://out/%s_icon.webp"
const MODEL_PATTERN := "res://assets/models/%s.res"
const SIZE := 256
const OVERSAMPLING := 4
const TURN := 24.0
const FIELD_OF_VIEW := 21.5
const CAMERA_PLACE := Vector3(0.20, 1.95, 4.9)
const CAMERA_TARGET := Vector3(0.20, 1.50, 0.0)


func _ready() -> void:
	DirAccess.make_dir_absolute("res://out/")
	for subject in OS.get_cmdline_user_args():
		await _shoot(subject)
	get_tree().quit()


func _shoot(subject: String) -> void:
	var view := SubViewport.new()
	view.size = Vector2i.ONE * SIZE * OVERSAMPLING
	view.own_world_3d = true
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	var body := CreatureBody.new()
	body.mesh = load(MODEL_PATTERN % subject)
	body.rotation_degrees.y = TURN
	view.add_child(body)
	body.stand_still(1.0)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-40.0, -38.0, 0.0)
	light.light_energy = 1.7
	view.add_child(light)
	var camera := Camera3D.new()
	camera.fov = FIELD_OF_VIEW
	view.add_child(camera)
	camera.look_at_from_position(CAMERA_PLACE, CAMERA_TARGET)
	for frame in 4:
		await RenderingServer.frame_post_draw
	var picture := view.get_texture().get_image()
	picture.convert(Image.FORMAT_RGBA8)
	picture.resize(SIZE, SIZE, Image.INTERPOLATE_LANCZOS)
	picture.save_webp(OUTPUT % subject)
	view.queue_free()
