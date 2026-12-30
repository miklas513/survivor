extends Node

const SHEET_PATTERN := "res://tools/sculpt/sheets/%s.gdshader"
const OUTPUT := "res://out/"
const OVERSAMPLING := 2
const SHEETS := {
	"forest_litter": ["forest_ground", 0, Vector2i(1024, 1024)],
	"forest_moss": ["forest_ground", 1, Vector2i(1024, 1024)],
	"forest_form": ["forest_ground", 2, Vector2i(1024, 1024)],
	"shadow_crust": ["shadow_ground", 0, Vector2i(1024, 1024)],
	"shadow_ash": ["shadow_ground", 1, Vector2i(1024, 1024)],
	"shadow_form": ["shadow_ground", 2, Vector2i(1024, 1024)],
	"shadow_debris": ["shadow_debris", 0, Vector2i(1024, 1024)],
	"shadow_debris_form": ["shadow_debris", 1, Vector2i(1024, 1024)],
	"mine_earth": ["mine_ground", 0, Vector2i(1024, 1024)],
	"mine_gravel": ["mine_ground", 1, Vector2i(1024, 1024)],
	"mine_form": ["mine_ground", 2, Vector2i(1024, 1024)],
	"mine_rock": ["mine_rock", 0, Vector2i(1024, 1024)],
	"mine_rock_form": ["mine_rock", 1, Vector2i(1024, 1024)],
	"ice_snow": ["ice_ground", 0, Vector2i(1024, 1024)],
	"ice_barren": ["ice_ground", 1, Vector2i(1024, 1024)],
	"ice_form": ["ice_ground", 2, Vector2i(1024, 1024)],
	"ice_lake": ["ice_lake", 0, Vector2i(1024, 1024)],
	"ice_debris": ["ice_debris", 0, Vector2i(1024, 1024)],
	"ice_debris_form": ["ice_debris", 1, Vector2i(1024, 1024)],
	"swamp_peat": ["swamp_ground", 0, Vector2i(1024, 1024)],
	"swamp_moss": ["swamp_ground", 1, Vector2i(1024, 1024)],
	"swamp_form": ["swamp_ground", 2, Vector2i(1024, 1024)],
	"swamp_pool": ["swamp_pool", 0, Vector2i(1024, 1024)],
	"swamp_debris": ["swamp_debris", 0, Vector2i(1024, 1024)],
	"swamp_debris_form": ["swamp_debris", 1, Vector2i(1024, 1024)],
	"desert_sand": ["desert_ground", 0, Vector2i(1024, 1024)],
	"desert_paving": ["desert_ground", 1, Vector2i(1024, 1024)],
	"desert_form": ["desert_ground", 2, Vector2i(1024, 1024)],
	"desert_stone": ["desert_stone", 0, Vector2i(1024, 1024)],
	"desert_stone_form": ["desert_stone", 1, Vector2i(1024, 1024)],
	"castle_slabs": ["castle_ground", 0, Vector2i(1024, 1024)],
	"castle_ruin": ["castle_ground", 1, Vector2i(1024, 1024)],
	"castle_form": ["castle_ground", 2, Vector2i(1024, 1024)],
	"castle_stone": ["castle_stone", 0, Vector2i(1024, 1024)],
	"castle_stone_form": ["castle_stone", 1, Vector2i(1024, 1024)],
	"inferno_basalt": ["inferno_ground", 0, Vector2i(1024, 1024)],
	"inferno_ash": ["inferno_ground", 1, Vector2i(1024, 1024)],
	"inferno_form": ["inferno_ground", 2, Vector2i(1024, 1024)],
	"inferno_lava": ["inferno_lava", 0, Vector2i(1024, 1024)],
	"inferno_debris": ["inferno_debris", 0, Vector2i(1024, 1024)],
	"inferno_debris_form": ["inferno_debris", 1, Vector2i(1024, 1024)],
	"forest_plants": ["forest_plants", 0, Vector2i(1024, 512)],
}


func _ready() -> void:
	DirAccess.make_dir_absolute(OUTPUT)
	var wanted := OS.get_cmdline_user_args()
	for sheet: String in SHEETS:
		if wanted.is_empty() or sheet in wanted:
			await _bake(sheet)
	get_tree().quit()


func _bake(sheet: String) -> void:
	var started := Time.get_ticks_msec()
	var size: Vector2i = SHEETS[sheet][2]
	var view := SubViewport.new()
	view.size = size * OVERSAMPLING
	view.transparent_bg = true
	view.disable_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	var canvas := ColorRect.new()
	canvas.size = view.size
	canvas.material = ShaderMaterial.new()
	canvas.material.shader = load(SHEET_PATTERN % SHEETS[sheet][0])
	canvas.material.set_shader_parameter("layer", SHEETS[sheet][1])
	view.add_child(canvas)
	add_child(view)
	for frame in 3:
		await RenderingServer.frame_post_draw
	var picture := view.get_texture().get_image()
	view.queue_free()
	picture.convert(Image.FORMAT_RGBA8)
	picture.resize(size.x, size.y, Image.INTERPOLATE_BILINEAR)
	picture.save_webp(OUTPUT + sheet + ".webp")
	print("%s baked in %d ms" % [sheet, Time.get_ticks_msec() - started])
