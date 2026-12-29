extends Node

const TownKit := preload("res://tools/town/town_kit.gd")
const TownProps := preload("res://tools/town/town_props.gd")
const PLAQUE_SIZE := Vector2(4.4, 1.5)
const FIGURE_SIZE := Vector2(1.5, 2.1)
const PLAQUE_DENSITY := 60.0
const FIGURE_DENSITY := 44.0
const VIEW_FROM_ABOVE := 55.0
const OUTPUT := "res://out/"
const BOARD := Color(0.23, 0.165, 0.115)
const IRON := Color(0.3, 0.29, 0.28)


func _ready() -> void:
	await _bake("plaque", PLAQUE_SIZE, PLAQUE_DENSITY, _build_plaque, 0.0)
	await _bake("walker_1", FIGURE_SIZE, FIGURE_DENSITY, _build_walker.bind(0), VIEW_FROM_ABOVE)
	await _bake("walker_2", FIGURE_SIZE, FIGURE_DENSITY, _build_walker.bind(2), VIEW_FROM_ABOVE)
	_save_mist()
	get_tree().quit()


func _bake(layer: String, size: Vector2, density: float, build: Callable, pitch: float) -> void:
	var view := SubViewport.new()
	view.size = Vector2i(size * density)
	view.transparent_bg = true
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = size.y
	camera.rotation_degrees.x = -pitch
	camera.position = camera.basis.z * 6.0
	view.add_child(camera)
	var sun := DirectionalLight3D.new()
	sun.look_at_from_position(Vector3(-2.0, 5.0, 4.0), Vector3.ZERO)
	sun.light_color = Color(1.0, 0.86, 0.7)
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	view.add_child(sun)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color(0.5, 0.58, 0.7)
	world.environment.ambient_light_energy = 0.4
	view.add_child(world)
	var kit := TownKit.new()
	build.call(kit)
	kit.finish()
	view.add_child(kit)
	for frame in 3:
		await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png(OUTPUT + layer + ".png")
	view.queue_free()


func _save_mist() -> void:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.012
	noise.fractal_octaves = 5
	noise.get_seamless_image(256, 256).save_png(OUTPUT + "mist.png")


func _build_plaque(kit: TownKit) -> void:
	var half := PLAQUE_SIZE * 0.5 - Vector2(0.11, 0.11)
	for board in 4:
		var y := (board - 1.5) * half.y * 0.49
		kit.box("wood", Vector3(0.0, y, 0.0), Vector3(half.x * 2.0 - 0.26, half.y * 0.48, 0.12), BOARD)
	for side: float in [-1.0, 1.0]:
		kit.beam(Vector3(-half.x, side * (half.y - 0.05), 0.1), Vector3(half.x, side * (half.y - 0.05), 0.1), Vector2(0.09, 0.1), IRON, "metal")
		kit.beam(Vector3(side * (half.x - 0.05), -half.y, 0.1), Vector3(side * (half.x - 0.05), half.y, 0.1), Vector2(0.1, 0.09), IRON, "metal")
		for level: float in [-1.0, 1.0]:
			var corner := Vector3(side * (half.x - 0.13), level * (half.y - 0.13), 0.13)
			kit.box("metal", corner, Vector3(0.24, 0.24, 0.05), IRON)
			kit.lump("metal", corner + Vector3(0.0, 0.0, 0.06), Vector3.ONE * 0.11, IRON.lightened(0.25))


func _build_walker(kit: TownKit, cloak: int) -> void:
	var props := TownProps.new(kit)
	var foot := Vector3(0.0, -0.9, 0.0)
	props.person(foot, 1.85, 75.0, cloak)
	if cloak == 0:
		kit.beam(foot + Vector3(0.42, 0, 0.1), foot + Vector3(0.36, 2.0, 0.1), Vector2(0.05, 0.05), BOARD)
	else:
		props.lantern(foot + Vector3(0.44, 0.72, 0.15), 0.9, 3.0)
