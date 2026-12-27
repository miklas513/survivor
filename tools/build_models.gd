extends SceneTree

const LowPolyBuilder := preload("res://tools/models/low_poly_builder.gd")
const GroundCoverModel := preload("res://tools/models/ground_cover_model.gd")
const CrystalModel := preload("res://tools/models/crystal_model.gd")
const RECIPE_PATTERN := "res://tools/models/%s_model.gd"
const OUTPUT_PATTERN := "res://assets/models/%s.res"
const GROUND_COVER_VARIANTS := 4
const MODEL_NAMES: Array[String] = [
	"mage",
	"knight",
	"rogue",
	"druid",
	"goblin",
	"zombie",
	"shadow_bat",
	"skeleton",
	"skeleton_champion",
	"skeleton_warlord",
	"forest_king",
	"pine",
	"oak",
	"dead_tree",
	"boulder",
	"fireball",
	"magic_bolt",
	"orbit_blade",
	"dagger",
	"nature_orb",
	"meteor",
	"health_orb",
]


func _init() -> void:
	for model_name in MODEL_NAMES:
		_save_model(model_name, load(RECIPE_PATTERN % model_name).new())
	for variant in range(1, GROUND_COVER_VARIANTS + 1):
		_save_model("ground_cover_%d" % variant, GroundCoverModel.new(variant))
	_save_model("xp_crystal", CrystalModel.new(0.18, 0.8))
	_save_model("cursed_crystal", CrystalModel.new(0.25, 1.15))
	quit()


func _save_model(model_name: String, recipe: RefCounted) -> void:
	var builder := LowPolyBuilder.new()
	recipe.call("build", builder)
	var path := OUTPUT_PATTERN % model_name
	var error := ResourceSaver.save(builder.build(), path, ResourceSaver.FLAG_COMPRESS)
	if error != OK:
		push_error("build_models: cannot save %s, error %d" % [path, error])
		return
	print("built ", path)
