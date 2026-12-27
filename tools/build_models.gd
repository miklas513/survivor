extends SceneTree

const LowPolyBuilder := preload("res://tools/models/low_poly_builder.gd")
const OUTPUT_PATTERN := "res://assets/models/%s.res"
const MODELS := {
	"skeleton": preload("res://tools/models/skeleton_model.gd"),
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
