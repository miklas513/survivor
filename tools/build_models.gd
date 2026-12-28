extends SceneTree

const LowPolyBuilder := preload("res://tools/models/low_poly_builder.gd")
const GroundCoverModel := preload("res://tools/models/ground_cover_model.gd")
const CrystalModel := preload("res://tools/models/crystal_model.gd")
const GolemModel := preload("res://tools/models/golem_model.gd")
const SpiderModel := preload("res://tools/models/spider_model.gd")
const RubbleFloorModel := preload("res://tools/models/rubble_floor_model.gd")
const PineModel := preload("res://tools/models/pine_model.gd")
const DeadTreeModel := preload("res://tools/models/dead_tree_model.gd")
const RockPillarModel := preload("res://tools/models/rock_pillar_model.gd")
const CrystalClusterModel := preload("res://tools/models/crystal_cluster_model.gd")
const WolfModel := preload("res://tools/models/wolf_model.gd")
const YetiModel := preload("res://tools/models/yeti_model.gd")
const ArmoredKnightModel := preload("res://tools/models/armored_knight_model.gd")
const DemonModel := preload("res://tools/models/demon_model.gd")
const InsectModel := preload("res://tools/models/insect_model.gd")
const TreantModel := preload("res://tools/models/treant_model.gd")
const MummyModel := preload("res://tools/models/mummy_model.gd")
const GhostModel := preload("res://tools/models/ghost_model.gd")
const PoolModel := preload("res://tools/models/pool_model.gd")
const ObeliskModel := preload("res://tools/models/obelisk_model.gd")
const BrokenColumnModel := preload("res://tools/models/broken_column_model.gd")
const LanternModel := preload("res://tools/models/lantern_model.gd")
const RiftRimModel := preload("res://tools/models/rift_rim_model.gd")
const RiftCoreModel := preload("res://tools/models/rift_core_model.gd")
const PetCanineModel := preload("res://tools/models/pet_canine_model.gd")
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
const SNOW := Color(0.9, 0.95, 1.0)
const SNOW_SHADE := Color(0.66, 0.77, 0.9)
const WOLF_FUR := Color(0.42, 0.47, 0.6)
const DARK_WOLF_FUR := Color(0.25, 0.29, 0.42)
const ICE := Color(0.5, 0.88, 1.0)
const DEEP_ICE := Color(0.3, 0.6, 0.92)
const FROZEN_ROCK := Color(0.4, 0.48, 0.62)
const DARK_FROZEN_ROCK := Color(0.29, 0.36, 0.5)
const STEEL := Color(0.56, 0.72, 0.88)
const DARK_STEEL := Color(0.28, 0.38, 0.56)
const BASALT := Color(0.27, 0.22, 0.25)
const DARK_BASALT := Color(0.18, 0.14, 0.17)
const LIGHT_BASALT := Color(0.37, 0.29, 0.3)
const LAVA := Color(1.0, 0.45, 0.08)
const EMBER := Color(1.0, 0.74, 0.2)
const RED_SKIN := Color(0.78, 0.2, 0.14)
const DARK_RED_SKIN := Color(0.46, 0.1, 0.12)
const BRUTE_SKIN := Color(0.5, 0.2, 0.3)
const DARK_BRUTE_SKIN := Color(0.3, 0.12, 0.2)
const MOSS := Color(0.34, 0.46, 0.2)
const DARK_MOSS := Color(0.2, 0.3, 0.16)
const SWAMP_BARK := Color(0.34, 0.29, 0.22)
const DARK_SWAMP_BARK := Color(0.22, 0.19, 0.16)
const VENOM := Color(0.68, 1.0, 0.2)
const MUD := Color(0.27, 0.17, 0.1)
const LIGHT_MUD := Color(0.37, 0.25, 0.15)
const DARK_MUD := Color(0.17, 0.11, 0.07)
const SANDSTONE := Color(0.82, 0.66, 0.42)
const DARK_SANDSTONE := Color(0.6, 0.46, 0.3)
const SUN_GOLD := Color(1.0, 0.76, 0.26)
const LAPIS := Color(0.14, 0.34, 0.72)
const TOMB_GLOW := Color(0.3, 1.0, 0.86)
const JACKAL_FUR := Color(0.2, 0.18, 0.24)
const RAT_FUR := Color(0.4, 0.34, 0.36)
const DARK_RAT_FUR := Color(0.27, 0.22, 0.25)
const CASTLE_STONE := Color(0.5, 0.48, 0.6)
const DARK_CASTLE_STONE := Color(0.34, 0.32, 0.43)
const PALE_SKIN := Color(0.66, 0.64, 0.7)
const BLOOD := Color(1.0, 0.2, 0.22)
const SPIRIT := Color(0.8, 0.9, 1.0)
const DARK_SPIRIT := Color(0.52, 0.66, 0.88)
const VOID := Color(0.24, 0.17, 0.36)
const DARK_VOID := Color(0.14, 0.1, 0.22)
const RIFT := Color(0.82, 0.38, 1.0)
const FOX_FUR := Color(1.0, 0.5, 0.14)
const FOX_SOCKS := Color(0.3, 0.16, 0.14)
const CREAM := Color(1.0, 0.95, 0.86)
const PET_WOLF_FUR := Color(0.58, 0.36, 0.24)
const SCARF_GREEN := Color(0.2, 0.62, 0.4)
const SCARF_RED := Color(0.85, 0.16, 0.2)
const PINE_TRUNK := Color(0.42, 0.27, 0.18)
const PINE_TIERS: Array[Color] = [
	Color(0.13, 0.36, 0.28), Color(0.17, 0.44, 0.31), Color(0.22, 0.52, 0.34), Color(0.3, 0.6, 0.37)
]
const SNOW_PINE_TIERS: Array[Color] = [
	Color(0.24, 0.44, 0.5), Color(0.5, 0.68, 0.76), Color(0.72, 0.84, 0.92), Color(0.93, 0.97, 1.0)
]
const FLOOR_PALETTES := {
	"mine_floor":
	{
		"stones": [Color(0.34, 0.32, 0.42), Color(0.27, 0.25, 0.35), Color(0.42, 0.39, 0.5)],
		"shards": [Color(0.3, 0.8, 0.95), Color(0.62, 0.4, 0.95)],
		"debris": Color(0.72, 0.68, 0.6),
	},
	"ice_floor":
	{
		"stones": [Color(0.86, 0.92, 1.0), Color(0.7, 0.8, 0.92), Color(0.46, 0.55, 0.7)],
		"shards": [Color(0.55, 0.88, 1.0), Color(0.4, 0.7, 0.98)],
		"debris": Color(0.4, 0.3, 0.26),
	},
	"swamp_floor":
	{
		"stones": [Color(0.3, 0.42, 0.2), Color(0.22, 0.33, 0.18), Color(0.36, 0.33, 0.24)],
		"shards": [Color(0.5, 0.68, 0.24), Color(0.36, 0.55, 0.2)],
		"debris": Color(0.36, 0.28, 0.2),
	},
	"desert_floor":
	{
		"stones": [Color(0.78, 0.62, 0.4), Color(0.64, 0.49, 0.32), Color(0.88, 0.74, 0.5)],
		"shards": [Color(0.72, 0.6, 0.32), Color(0.56, 0.5, 0.26)],
		"debris": Color(0.94, 0.9, 0.78),
	},
	"castle_floor":
	{
		"stones": [Color(0.36, 0.34, 0.45), Color(0.28, 0.26, 0.36), Color(0.44, 0.42, 0.53)],
		"shards": [Color(0.62, 0.12, 0.2), Color(0.42, 0.4, 0.5)],
		"debris": Color(0.82, 0.78, 0.68),
	},
	"shadow_floor":
	{
		"stones": [Color(0.27, 0.22, 0.38), Color(0.2, 0.16, 0.3), Color(0.34, 0.28, 0.46)],
		"shards": [Color(0.7, 0.34, 0.95), Color(0.4, 0.26, 0.72)],
		"debris": Color(0.6, 0.55, 0.68),
	},
	"inferno_floor":
	{
		"stones": [Color(0.25, 0.2, 0.23), Color(0.18, 0.14, 0.17), Color(0.36, 0.27, 0.28)],
		"shards": [Color(1.0, 0.5, 0.1), Color(0.9, 0.25, 0.08)],
		"debris": Color(0.78, 0.7, 0.62),
	},
}
const MODEL_NAMES: Array[String] = [
	"mage",
	"knight",
	"rogue",
	"druid",
	"necromancer",
	"frost_witch",
	"berserker",
	"goblin",
	"zombie",
	"shadow_bat",
	"skeleton",
	"skeleton_champion",
	"skeleton_warlord",
	"forest_king",
	"oak",
	"boulder",
	"mine_cart",
	"crystal_queen",
	"frost_wisp",
	"frost_dragon",
	"flame_skull",
	"lava_pool",
	"hell_lord",
	"shrine",
	"portal",
	"treasure_chest",
	"treasure_lid",
	"toad",
	"hydra",
	"scarab",
	"pharaoh",
	"cactus",
	"castle_wall",
	"vampire_count",
	"shadow_lord",
	"fireball",
	"magic_bolt",
	"orbit_blade",
	"dagger",
	"nature_orb",
	"soul_skull",
	"ice_shard",
	"axe",
	"meteor",
	"health_orb",
	"thicket",
	"fallen_log",
	"mine_wall",
	"explosive_barrel",
	"ice_pillar",
	"ice_lake",
	"lava_river",
	"stone_bridge",
	"ruin_wall",
	"spike_plate",
	"spikes",
	"cracked_wall",
	"spore_pod",
	"pet_owl",
	"pet_fairy",
]


func _init() -> void:
	for model_name in MODEL_NAMES:
		_save_model(model_name, load(RECIPE_PATTERN % model_name).new())
	for variant in range(1, GROUND_COVER_VARIANTS + 1):
		_save_model("ground_cover_%d" % variant, GroundCoverModel.new(variant))
		for floor_name: String in FLOOR_PALETTES:
			_save_floor(floor_name, variant)
	_save_model("xp_crystal", CrystalModel.new(0.18, 0.8))
	_save_model("cursed_crystal", CrystalModel.new(0.25, 1.15))
	_save_model("stone_golem", GolemModel.new(STONE, DARK_STONE, AMBER, 0.95, 0.35))
	_save_model("crystal_golem", GolemModel.new(COAL, DARK_COAL, PINK, 1.2, 0.75))
	_save_model("mine_warden", GolemModel.new(OBSIDIAN, DARK_OBSIDIAN, CYAN, 1.75, 0.9))
	_save_model("crystal_spider", SpiderModel.new(SPIDER_SHELL, DARK_SPIDER_SHELL, CYAN, 0.95))
	_save_model("pine", PineModel.new(PINE_TRUNK, PINE_TIERS))
	_save_model("dead_tree", DeadTreeModel.new(Color(0.44, 0.37, 0.36), Color(0.32, 0.26, 0.28)))
	_save_mine_scenery()
	_save_ice_models()
	_save_inferno_models()
	_save_swamp_models()
	_save_desert_models()
	_save_castle_models()
	_save_shadow_models()
	_save_pets()
	quit()


func _save_floor(floor_name: String, variant: int) -> void:
	var palette: Dictionary = FLOOR_PALETTES[floor_name]
	var stones: Array[Color] = []
	stones.assign(palette.stones)
	var shards: Array[Color] = []
	shards.assign(palette.shards)
	var recipe := RubbleFloorModel.new(variant, stones, shards, palette.debris)
	_save_model("%s_%d" % [floor_name, variant], recipe)


func _save_mine_scenery() -> void:
	var rock := Color(0.36, 0.33, 0.44)
	var top := Color(0.2, 0.18, 0.27)
	var pillar := RockPillarModel.new(rock, Color(0.26, 0.24, 0.34), Color(0.46, 0.43, 0.54), top)
	_save_model("rock_pillar", pillar)
	var violet := Color(0.68, 0.42, 1.0)
	var pink := Color(1.0, 0.5, 0.85)
	var cluster := CrystalClusterModel.new(CYAN, violet, pink, Color(0.3, 0.27, 0.38))
	_save_model("crystal_cluster", cluster)


func _save_ice_models() -> void:
	_save_model("snow_pine", PineModel.new(PINE_TRUNK, SNOW_PINE_TIERS))
	var pillar := RockPillarModel.new(FROZEN_ROCK, DARK_FROZEN_ROCK, SNOW_SHADE, SNOW)
	_save_model("frozen_rock", pillar)
	_save_model("ice_spire", CrystalClusterModel.new(ICE, DEEP_ICE, SNOW, SNOW_SHADE))
	_save_model("frost_wolf", WolfModel.new(WOLF_FUR, DARK_WOLF_FUR, ICE, 0.95))
	_save_model("yeti", YetiModel.new(SNOW, SNOW_SHADE, 1.0, 0.35))
	_save_model("yeti_chief", YetiModel.new(SNOW_SHADE, DEEP_ICE, 1.75, 0.8))
	_save_model("frost_knight", ArmoredKnightModel.new(STEEL, DARK_STEEL, ICE, 1.2))


func _save_inferno_models() -> void:
	var pillar := RockPillarModel.new(BASALT, DARK_BASALT, LIGHT_BASALT, DARK_BASALT)
	_save_model("basalt_pillar", pillar)
	_save_model("charred_tree", DeadTreeModel.new(DARK_BASALT, LIGHT_BASALT))
	_save_model("hellhound", WolfModel.new(DARK_RED_SKIN, DARK_BASALT, LAVA, 1.1))
	_save_model("fire_imp", DemonModel.new(RED_SKIN, DARK_RED_SKIN, EMBER, 0.72, 0.9, 0.7))
	_save_model("demon_brute", DemonModel.new(BRUTE_SKIN, DARK_BRUTE_SKIN, LAVA, 1.05, 1.45, 0.0))
	_save_model("hell_knight", ArmoredKnightModel.new(LIGHT_BASALT, DARK_BASALT, LAVA, 1.2))
	_save_model("infernal_smith", GolemModel.new(DARK_BASALT, OBSIDIAN, LAVA, 1.8, 0.7))


func _save_swamp_models() -> void:
	_save_model("mangrove", DeadTreeModel.new(SWAMP_BARK, DARK_SWAMP_BARK))
	_save_model("mossy_rock", RockPillarModel.new(FROZEN_ROCK, DARK_MOSS, MOSS, MOSS))
	_save_model("mud_pool", PoolModel.new(MUD, LIGHT_MUD, DARK_MUD))
	_save_model("toxic_pool", PoolModel.new(Color(0.36, 0.6, 0.12), Color(0.55, 0.85, 0.2), DARK_MOSS))
	_save_model("bog_spider", SpiderModel.new(MOSS, DARK_MOSS, VENOM, 1.0))
	_save_model("mosquito", InsectModel.new(MOSS, SWAMP_BARK, SNOW_SHADE, BLOOD))
	_save_model("bog_troll", YetiModel.new(MOSS, DARK_MOSS, 1.0, 0.3))
	_save_model("treant", TreantModel.new(SWAMP_BARK, DARK_SWAMP_BARK, MOSS, VENOM, 1.05))
	_save_model("elder_treant", TreantModel.new(DARK_SWAMP_BARK, SWAMP_BARK, DARK_MOSS, AMBER, 1.6))


func _save_desert_models() -> void:
	_save_model("obelisk", ObeliskModel.new(SANDSTONE, DARK_SANDSTONE, LAPIS, SUN_GOLD))
	_save_model("sand_column", BrokenColumnModel.new(SANDSTONE, DARK_SANDSTONE))
	_save_model("mummy", MummyModel.new(TOMB_GLOW, 1.0))
	_save_model("locust", InsectModel.new(SANDSTONE, DARK_SANDSTONE, SNOW, BLOOD))
	_save_model("jackal", WolfModel.new(JACKAL_FUR, DARK_SANDSTONE, SUN_GOLD, 1.05))
	_save_model("tomb_guard", ArmoredKnightModel.new(SUN_GOLD, LAPIS, TOMB_GLOW, 1.2))
	_save_model("sphinx_golem", GolemModel.new(SANDSTONE, DARK_SANDSTONE, TOMB_GLOW, 1.8, 0.7))


func _save_castle_models() -> void:
	_save_model("castle_column", BrokenColumnModel.new(CASTLE_STONE, DARK_CASTLE_STONE))
	_save_model("rat", WolfModel.new(RAT_FUR, DARK_RAT_FUR, BLOOD, 0.72))
	_save_model("ghost", GhostModel.new(SPIRIT, DARK_SPIRIT, CYAN, 0.95))
	_save_model("ghoul", DemonModel.new(PALE_SKIN, DARK_RAT_FUR, BLOOD, 1.0, 1.25, 0.0))
	_save_model("gargoyle", DemonModel.new(CASTLE_STONE, DARK_CASTLE_STONE, AMBER, 0.95, 1.1, 0.95))
	_save_model("haunted_armor", ArmoredKnightModel.new(CASTLE_STONE, JACKAL_FUR, BLOOD, 1.2))
	_save_model("executioner", ArmoredKnightModel.new(JACKAL_FUR, DARK_RED_SKIN, BLOOD, 1.7))


func _save_shadow_models() -> void:
	_save_model("shadow_lantern", LanternModel.new(VOID, DARK_VOID, Color(0.8, 0.92, 1.0)))
	_save_model("void_crystal", CrystalClusterModel.new(RIFT, VOID, DEEP_ICE, DARK_VOID))
	_save_model("shadow_tree", DeadTreeModel.new(VOID, DARK_VOID))
	_save_model("shade", GhostModel.new(VOID, DARK_VOID, RIFT, 0.9))
	_save_model("shadow_hound", WolfModel.new(VOID, DARK_VOID, RIFT, 1.05))
	_save_model("void_spider", SpiderModel.new(VOID, DARK_VOID, RIFT, 1.05))
	_save_model("void_brute", DemonModel.new(VOID, DARK_VOID, RIFT, 1.05, 1.45, 0.0))
	_save_model("shadow_knight", ArmoredKnightModel.new(DARK_VOID, VOID, RIFT, 1.2))
	_save_model("soul_eater", GolemModel.new(DARK_VOID, VOID, RIFT, 1.85, 1.0))
	_save_model("rift_rim_violet", RiftRimModel.new(RIFT))
	_save_model("rift_core_violet", RiftCoreModel.new(RIFT, Color(0.4, 0.1, 0.7)))
	_save_model("rift_rim_cyan", RiftRimModel.new(CYAN))
	_save_model("rift_core_cyan", RiftCoreModel.new(CYAN, Color(0.05, 0.35, 0.6)))


func _save_pets() -> void:
	var fox := PetCanineModel.new(FOX_FUR, CREAM, FOX_SOCKS, SCARF_GREEN, 0.82, 1.25)
	_save_model("pet_fox", fox)
	var wolf := PetCanineModel.new(PET_WOLF_FUR, CREAM, PET_WOLF_FUR, SCARF_RED, 1.05, 0.9)
	_save_model("pet_wolf", wolf)


func _save_model(model_name: String, recipe: RefCounted) -> void:
	var builder := LowPolyBuilder.new()
	recipe.call("build", builder)
	var path := OUTPUT_PATTERN % model_name
	var error := ResourceSaver.save(builder.build(), path, ResourceSaver.FLAG_COMPRESS)
	if error != OK:
		push_error("build_models: cannot save %s, error %d" % [path, error])
		return
	print("built ", path)
