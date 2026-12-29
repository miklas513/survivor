extends SceneTree

const PlantBuilder := preload("res://tools/models/plant_builder.gd")
const GroundCoverModel := preload("res://tools/models/ground_cover_model.gd")
const RECIPE_PATTERN := "res://tools/models/%s_model.gd"
const OUTPUT_PATTERN := "res://assets/models/%s.res"
const PLANTS: Array[String] = ["pine", "oak", "thicket", "snow_pine"]
const GROUND_COVER_VARIANTS := 4


func _init() -> void:
	for plant in PLANTS:
		_save(plant, load(RECIPE_PATTERN % plant).new())
	for variant in range(1, GROUND_COVER_VARIANTS + 1):
		_save("ground_cover_%d" % variant, GroundCoverModel.new(variant))
	quit()


func _save(plant: String, recipe: RefCounted) -> void:
	var builder := PlantBuilder.new()
	recipe.call("build", builder)
	var path := OUTPUT_PATTERN % plant
	var mesh := builder.build()
	var error := ResourceSaver.save(mesh, path, ResourceSaver.FLAG_COMPRESS)
	if error != OK:
		push_error("build_plants: cannot save %s, error %d" % [path, error])
		return
	print("built %s: %d triangles, %s" % [path, mesh.surface_get_array_index_len(0) / 3, mesh.get_aabb()])
