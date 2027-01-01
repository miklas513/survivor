extends HazardStage

const TEST_SAVE := "user://test_gathering.cfg"
const FOREST: MapDefinition = preload("res://data/maps/cursed_forest.tres")
const NORMAL: DifficultyDefinition = preload("res://data/difficulties/normal.tres")
const NIGHTMARE: DifficultyDefinition = preload("res://data/difficulties/nightmare.tres")
const NODE_PATTERN := "res://scenes/gathering/%s.tscn"
const NODES := {
	"timber": &"wood",
	"stone_block": &"stone",
	"ore_rock": &"ore",
	"herb_patch": &"herbs",
	"crystal_vein": &"crystal",
}
const WILD_DOG: EnemyDefinition = preload("res://data/enemies/valley/wild_dog.tres")
const MOST_FRAMES := 40
const TOO_MUCH_XP_TO_LEVEL_UP := 100000.0

var _pouch: MaterialPouch


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset_progress()
	RunManager.map = FOREST
	RunManager.start_run()
	RunManager.xp_to_next = TOO_MUCH_XP_TO_LEVEL_UP
	_pouch = MaterialPouch.new()
	add_child(_pouch)
	await _check_standing_close_harvests()
	await _check_distance_matters()
	await _check_difficulty_pays()
	await _check_regrowth()
	await _check_leather(1.0)
	await _check_leather(0.0)
	_finish()


func _check_standing_close_harvests() -> void:
	await _open_stage()
	var nodes: Dictionary[String, ResourceNode] = {}
	for id: String in NODES:
		var angle := TAU * nodes.size() / NODES.size()
		var node := _place_node(id, Vector3(0.0, 0.0, -1.8).rotated(Vector3.UP, angle))
		node.hits = 2
		node.restore()
		node.seconds_per_hit = 0.05
		_expect(node.is_in_group(&"resource_" + NODES[id]), "%s is on the minimap" % id)
		nodes[id] = node
	await _wait(60)
	for id in nodes:
		_check_harvested(id, nodes[id])


func _check_harvested(id: String, node: ResourceNode) -> void:
	_expect(node.is_broken(), "standing next to %s harvests it" % id)
	_expect(not node.is_in_group(&"resource_" + NODES[id]), "%s leaves the minimap" % id)
	_expect(_pouch.get_amount(NODES[id]) == node.amount, "%s is collected" % id)
	_expect(SavedMaterials.get_amount(NODES[id]) == node.amount, "%s is kept" % id)


func _check_distance_matters() -> void:
	await _open_stage()
	var node := _place_node("ore_rock", Vector3(0.0, 0.0, -6.0))
	node.hits = 1
	node.restore()
	node.seconds_per_hit = 0.05
	await _wait(20)
	_expect(not node.is_broken(), "a node far away is not harvested")


func _check_difficulty_pays() -> void:
	await _open_stage()
	RunManager.difficulty = NIGHTMARE
	var before := _pouch.get_amount(&"ore")
	var node := _place_node("ore_rock", Vector3(0.0, 0.0, -1.8))
	node.smash()
	node.smash()
	await _wait(40)
	_expect(_pouch.get_amount(&"ore") == before + node.amount * 2, "nightmare pays double, once")
	RunManager.difficulty = NORMAL


func _check_regrowth() -> void:
	await _open_stage()
	var node := _place_node("timber", Vector3(0.0, 0.0, -9.0))
	node.smash()
	node.restore()
	_expect(not node.is_broken() and node.visible, "a node grows back")
	_expect(node.is_in_group(&"resource_wood"), "a regrown node is on the minimap again")


func _check_leather(chance: float) -> void:
	await _open_stage()
	var before := _pouch.get_amount(&"leather")
	var dog := _place(load(WILD_DOG.scene_path), Vector3(0.0, 0.0, -2.5))
	var definition := WILD_DOG.duplicate() as EnemyDefinition
	definition.material_drop_chance = chance
	dog.definition = definition
	dog.take_damage(1000.0)
	await _wait_until(func() -> bool: return _pouch.get_amount(&"leather") > before)
	_expect(_pouch.get_amount(&"leather") == before + int(chance), "leather at chance %s" % chance)


func _wait_until(is_done: Callable) -> void:
	for frame in MOST_FRAMES:
		if is_done.call():
			return
		await get_tree().physics_frame


func _place_node(id: String, where: Vector3) -> ResourceNode:
	return _place(load(NODE_PATTERN % id), where) as ResourceNode


func _finish() -> void:
	RunManager.abort_run()
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	_report("GATHERING")
