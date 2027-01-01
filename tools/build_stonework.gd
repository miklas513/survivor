extends SceneTree

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const RECIPE_PATTERN := "res://tools/models/%s_model.gd"
const OUTPUT_PATTERN := "res://assets/models/%s.res"
const PIECES: Array[String] = ["castle_wall", "cracked_wall", "mine_wall", "ruin_wall", "stone_bridge", "lava_bank", "obelisk", "spike_plate", "spikes", "city_gate", "city_gate_doors", "rampart", "town_house", "turret_stand", "arrow_tower", "catapult", "frost_tower", "longbow"]
const COVERS := {"castle_cover": "castle_floor", "shadow_cover": "shadow_floor", "mine_cover": "mine_floor", "ice_cover": "ice_floor", "swamp_cover": "swamp_floor", "desert_cover": "desert_floor", "inferno_cover": "inferno_floor"}
const COVER_VARIANTS := 4


func _init() -> void:
	for piece in PIECES:
		_save(piece, load(RECIPE_PATTERN % piece).new())
	for recipe: String in COVERS:
		for variant in range(1, COVER_VARIANTS + 1):
			_save("%s_%d" % [COVERS[recipe], variant], load(RECIPE_PATTERN % recipe).new(variant))
	quit()


func _save(model: String, recipe: RefCounted) -> void:
	var wanted := OS.get_cmdline_user_args()
	if not (wanted.is_empty() or model in wanted):
		return
	var builder := StoneBuilder.new()
	recipe.call("build", builder)
	var path := OUTPUT_PATTERN % model
	var mesh := builder.build()
	var error := ResourceSaver.save(mesh, path, ResourceSaver.FLAG_COMPRESS)
	if error != OK:
		push_error("build_stonework: cannot save %s, error %d" % [path, error])
		return
	print("built %s: %d triangles, %s" % [path, mesh.surface_get_array_index_len(0) / 3, mesh.get_aabb()])
