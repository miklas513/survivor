extends Node

const MenuParts := preload("res://tools/town/menu_parts.gd")
const PAPER := preload("res://tools/town/menu_paper.gdshader")
const DENSITY := 1.5
const PAPERS := {
	"paper_1": {"size": Vector2(560, 150), "seed_value": 1.0},
	"paper_2": {"size": Vector2(560, 150), "seed_value": 2.0},
	"paper_3": {"size": Vector2(560, 150), "seed_value": 5.0},
	"paper_strip": {"size": Vector2(620, 44), "seed_value": 7.0, "raggedness": 3.0, "is_pinned": false},
}
const QUALITY := 0.92
const OUTPUT := "res://out/"

var _parts := MenuParts.new()


func _ready() -> void:
	RenderingServer.directional_shadow_atlas_set_size(8192, false)
	var wanted := OS.get_cmdline_user_args()
	for part: String in MenuParts.PARTS:
		if wanted.is_empty() or part in wanted:
			await _bake_part(part)
	for paper: String in PAPERS:
		if wanted.is_empty() or paper in wanted:
			await _bake_paper(paper)
	get_tree().quit()


func _bake_part(part: String) -> void:
	var size: Vector2 = MenuParts.PARTS[part]["size"]
	var view := _create_view(size, MenuParts.PARTS[part].get("density", DENSITY))
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = size.y / MenuParts.PIXELS_PER_METRE
	camera.position.z = 6.0
	view.add_child(camera)
	_add_light(view)
	view.add_child(_parts.build(part))
	await _save(view, part)


func _bake_paper(paper: String) -> void:
	var size: Vector2 = PAPERS[paper]["size"]
	var view := _create_view(size)
	var sheet := ColorRect.new()
	sheet.size = view.size
	var material := ShaderMaterial.new()
	material.shader = PAPER
	for key: String in PAPERS[paper]:
		material.set_shader_parameter(key, PAPERS[paper][key])
	sheet.material = material
	view.add_child(sheet)
	await _save(view, paper)


func _create_view(size: Vector2, density := DENSITY) -> SubViewport:
	var view := SubViewport.new()
	view.size = Vector2i(size * density)
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	return view


func _add_light(view: SubViewport) -> void:
	var sun := DirectionalLight3D.new()
	sun.look_at_from_position(Vector3(-2.4, 5.0, 4.2), Vector3.ZERO)
	sun.light_color = Color(1.0, 0.84, 0.66)
	sun.light_energy = 1.9
	sun.shadow_enabled = true
	sun.shadow_bias = 0.02
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 9.0
	view.add_child(sun)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color(0.5, 0.58, 0.7)
	world.environment.ambient_light_energy = 0.55
	view.add_child(world)


func _save(view: SubViewport, part: String) -> void:
	for frame in 3:
		await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_webp(OUTPUT + part + ".webp", true, QUALITY)
	view.queue_free()
