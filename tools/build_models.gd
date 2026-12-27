extends SceneTree

const LowPolyBuilder := preload("res://tools/models/low_poly_builder.gd")
const OUTPUT_PATTERN := "res://assets/models/%s.res"
const MODELS := {
	"goblin": preload("res://tools/models/goblin_model.gd"),
	"zombie": preload("res://tools/models/zombie_model.gd"),
	"shadow_bat": preload("res://tools/models/shadow_bat_model.gd"),
	"skeleton": preload("res://tools/models/skeleton_model.gd"),
	"skeleton_champion": preload("res://tools/models/skeleton_champion_model.gd"),
	"skeleton_warlord": preload("res://tools/models/skeleton_warlord_model.gd"),
	"forest_king": preload("res://tools/models/forest_king_model.gd"),
}


func _init() -> void:
	for model_name: String in MODELS:
		_save_model(model_name)
	quit()


func _save_model(model_name: String) -> void:
	var builder := LowPolyBuilder.new()
	MODELS[model_name].new().build(builder)
	var path := OUTPUT_PATTERN % model_name
	var error := ResourceSaver.save(builder.build(), path, ResourceSaver.FLAG_COMPRESS)
	if error != OK:
		push_error("build_models: cannot save %s, error %d" % [path, error])
		return
	print("built ", path)
