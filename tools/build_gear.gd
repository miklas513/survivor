extends SceneTree

const LowPolyBuilder := preload("res://tools/models/low_poly_builder.gd")
const RECIPE_PATTERN := "res://tools/models/gear/%s_gear.gd"
const OUTPUT_PATTERN := "res://assets/models/gear/%s.res"
const HEROES: Array[String] = [
	"mage", "knight", "rogue", "druid", "necromancer", "frost_witch", "berserker"
]


func _init() -> void:
	for hero in HEROES:
		_save_gear(hero)
	quit()


func _save_gear(hero: String) -> void:
	var recipe: RefCounted = load(RECIPE_PATTERN % hero).new()
	var slots: Dictionary = recipe.call("get_slots")
	var gear := ArrayMesh.new()
	for slot: StringName in slots:
		var builder := LowPolyBuilder.new()
		slots[slot].call(builder)
		gear.add_surface_from_arrays(
			Mesh.PRIMITIVE_TRIANGLES, builder.build().surface_get_arrays(0)
		)
		gear.surface_set_name(gear.get_surface_count() - 1, slot)
	var path := OUTPUT_PATTERN % hero
	var error := ResourceSaver.save(gear, path, ResourceSaver.FLAG_COMPRESS)
	if error != OK:
		push_error("build_gear: cannot save %s, error %d" % [path, error])
		return
	print("built ", path)
