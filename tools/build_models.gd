extends SceneTree

const LowPolyBuilder := preload("res://tools/models/low_poly_builder.gd")
const GroundCoverModel := preload("res://tools/models/ground_cover_model.gd")
const CrystalModel := preload("res://tools/models/crystal_model.gd")
const GolemModel := preload("res://tools/models/golem_model.gd")
const SpiderModel := preload("res://tools/models/spider_model.gd")
const MineFloorModel := preload("res://tools/models/mine_floor_model.gd")
const RECIPE_PATTERN := "res://tools/models/%s_model.gd"
const OUTPUT_PATTERN := "res://assets/models/%s.res"
const GROUND_COVER_VARIANTS := 4
const STONE := Color(0.5, 0.48, 0.58)
const DARK_STONE := Color(0.34, 0.32, 0.43)
const COAL := Color(0.3, 0.26, 0.4)
const DARK_COAL := Color(0.19, 0.16, 0.28)
const OBSIDIAN := Color(0.24, 0.2, 0.3)
const DARK_OBSIDIAN := Color(0.13, 0.1, 0.18)
const AMBER := Color(1.0, 0.62, 0.2)
const CYAN := Color(0.3, 0.88, 1.0)
const PINK := Color(1.0, 0.45, 0.85)
const SPIDER_SHELL := Color(0.3, 0.42, 0.62)
const DARK_SPIDER_SHELL := Color(0.2, 0.26, 0.44)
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
	"rock_pillar",
	"crystal_cluster",
	"mine_cart",
	"crystal_queen",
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
		_save_model("mine_floor_%d" % variant, MineFloorModel.new(variant))
	_save_model("xp_crystal", CrystalModel.new(0.18, 0.8))
	_save_model("cursed_crystal", CrystalModel.new(0.25, 1.15))
	_save_model("stone_golem", GolemModel.new(STONE, DARK_STONE, AMBER, 0.95, 0.35))
	_save_model("crystal_golem", GolemModel.new(COAL, DARK_COAL, PINK, 1.2, 0.75))
	_save_model("mine_warden", GolemModel.new(OBSIDIAN, DARK_OBSIDIAN, CYAN, 1.75, 0.9))
	_save_model("crystal_spider", SpiderModel.new(SPIDER_SHELL, DARK_SPIDER_SHELL, CYAN, 0.95))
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
