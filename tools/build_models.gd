extends SceneTree

const LowPolyBuilder := preload("res://tools/models/low_poly_builder.gd")
const CrystalModel := preload("res://tools/models/crystal_model.gd")
const RECIPE_PATTERN := "res://tools/models/%s_model.gd"
const OUTPUT_PATTERN := "res://assets/models/%s.res"
const MODEL_NAMES: Array[String] = [
	"shrine",
	"portal",
	"treasure_chest",
	"treasure_lid",
]


func _init() -> void:
	for model_name in MODEL_NAMES:
		_save_model(model_name, load(RECIPE_PATTERN % model_name).new())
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
