extends SceneTree

const LowPolyBuilder := preload("res://tools/models/low_poly_builder.gd")
const CrystalModel := preload("res://tools/models/crystal_model.gd")
const GolemModel := preload("res://tools/models/golem_model.gd")
const RubbleFloorModel := preload("res://tools/models/rubble_floor_model.gd")
const DeadTreeModel := preload("res://tools/models/dead_tree_model.gd")
const RockPillarModel := preload("res://tools/models/rock_pillar_model.gd")
const WolfModel := preload("res://tools/models/wolf_model.gd")
const ArmoredKnightModel := preload("res://tools/models/armored_knight_model.gd")
const DemonModel := preload("res://tools/models/demon_model.gd")
const RECIPE_PATTERN := "res://tools/models/%s_model.gd"
const OUTPUT_PATTERN := "res://assets/models/%s.res"
const FLOOR_VARIANTS := 4
const OBSIDIAN := Color(0.24, 0.2, 0.3)
const BASALT := Color(0.27, 0.22, 0.25)
const DARK_BASALT := Color(0.18, 0.14, 0.17)
const LIGHT_BASALT := Color(0.37, 0.29, 0.3)
const LAVA := Color(1.0, 0.45, 0.08)
const EMBER := Color(1.0, 0.74, 0.2)
const RED_SKIN := Color(0.78, 0.2, 0.14)
const DARK_RED_SKIN := Color(0.46, 0.1, 0.12)
const BRUTE_SKIN := Color(0.5, 0.2, 0.3)
const DARK_BRUTE_SKIN := Color(0.3, 0.12, 0.2)
const FLOOR_PALETTES := {
	"inferno_floor":
	{
		"stones": [Color(0.25, 0.2, 0.23), Color(0.18, 0.14, 0.17), Color(0.36, 0.27, 0.28)],
		"shards": [Color(1.0, 0.5, 0.1), Color(0.9, 0.25, 0.08)],
		"debris": Color(0.78, 0.7, 0.62),
	},
}
const MODEL_NAMES: Array[String] = [
	"flame_skull",
	"lava_pool",
	"hell_lord",
	"shrine",
	"portal",
	"treasure_chest",
	"treasure_lid",
	"lava_river",
	"stone_bridge",
]


func _init() -> void:
	for model_name in MODEL_NAMES:
		_save_model(model_name, load(RECIPE_PATTERN % model_name).new())
	for variant in range(1, FLOOR_VARIANTS + 1):
		for floor_name: String in FLOOR_PALETTES:
			_save_floor(floor_name, variant)
	_save_model("cursed_crystal", CrystalModel.new(0.25, 1.15))
	_save_inferno_models()
	quit()


func _save_floor(floor_name: String, variant: int) -> void:
	var palette: Dictionary = FLOOR_PALETTES[floor_name]
	var stones: Array[Color] = []
	stones.assign(palette.stones)
	var shards: Array[Color] = []
	shards.assign(palette.shards)
	var recipe := RubbleFloorModel.new(variant, stones, shards, palette.debris)
	_save_model("%s_%d" % [floor_name, variant], recipe)


func _save_inferno_models() -> void:
	var pillar := RockPillarModel.new(BASALT, DARK_BASALT, LIGHT_BASALT, DARK_BASALT)
	_save_model("basalt_pillar", pillar)
	_save_model("charred_tree", DeadTreeModel.new(DARK_BASALT, LIGHT_BASALT))
	_save_model("hellhound", WolfModel.new(DARK_RED_SKIN, DARK_BASALT, LAVA, 1.1))
	_save_model("fire_imp", DemonModel.new(RED_SKIN, DARK_RED_SKIN, EMBER, 0.72, 0.9, 0.7))
	_save_model("demon_brute", DemonModel.new(BRUTE_SKIN, DARK_BRUTE_SKIN, LAVA, 1.05, 1.45, 0.0))
	_save_model("hell_knight", ArmoredKnightModel.new(LIGHT_BASALT, DARK_BASALT, LAVA, 1.2))
	_save_model("infernal_smith", GolemModel.new(DARK_BASALT, OBSIDIAN, LAVA, 1.8, 0.7))


func _save_model(model_name: String, recipe: RefCounted) -> void:
	var builder := LowPolyBuilder.new()
	recipe.call("build", builder)
	var path := OUTPUT_PATTERN % model_name
	var error := ResourceSaver.save(builder.build(), path, ResourceSaver.FLAG_COMPRESS)
	if error != OK:
		push_error("build_models: cannot save %s, error %d" % [path, error])
		return
	print("built ", path)
