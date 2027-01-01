extends HazardStage

const TEST_SAVE := "user://test_gathering.cfg"
const FOREST: MapDefinition = preload("res://data/maps/cursed_forest.tres")
const NORMAL: DifficultyDefinition = preload("res://data/difficulties/normal.tres")
const NIGHTMARE: DifficultyDefinition = preload("res://data/difficulties/nightmare.tres")
const GOBLIN: EnemyDefinition = preload("res://data/enemies/goblin.tres")
const MANY_DRAWS := 4000
const MOST_FRAMES := 60

var _pouch: MaterialPouch
var _loot: MaterialLoot


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset_progress()
	RunManager.map = FOREST
	RunManager.start_run()
	_pouch = MaterialPouch.new()
	_loot = MaterialLoot.new()
	add_child(_pouch)
	add_child(_loot)
	_check_every_map_has_material()
	_check_rare_stays_rare()
	await _check_elite_drops(NORMAL, 1)
	await _check_elite_drops(NIGHTMARE, 2)
	await _check_normal_enemies_drop_sometimes()
	_check_victory_pays()
	_finish()


func _check_every_map_has_material() -> void:
	var materials := MaterialCatalog.new().definitions
	for map in MapCatalog.new().definitions:
		for material in materials:
			var weight: float = map.material_weights.get(material.id, 0.0)
			_expect(weight > 0.0, "%s can drop %s" % [map.id, material.id])


func _check_rare_stays_rare() -> void:
	var drawn := MaterialLoot.draw(MANY_DRAWS, FOREST.material_weights)
	_expect(drawn[&"wood"] > drawn[&"crystal"] * 5, "the forest has much wood, few crystals")
	_expect(MaterialLoot.draw(5, {}).is_empty(), "a map without material drops none")


func _check_elite_drops(difficulty: DifficultyDefinition, factor: int) -> void:
	await _open_stage()
	RunManager.difficulty = difficulty
	var before := _count_gathered()
	_kill_goblin(true)
	var expected := MaterialLoot.DEFINITION.elite_amount * factor
	await _wait_until(func() -> bool: return _count_gathered() >= before + expected)
	var gained := _count_gathered() - before
	_expect(gained == expected, "an elite drops %d, not %d" % [expected, gained])
	_expect(_count_saved() == _count_gathered(), "everything collected is kept")
	RunManager.difficulty = NORMAL


func _check_normal_enemies_drop_sometimes() -> void:
	await _open_stage()
	for number in 60:
		_kill_goblin(false)
	await get_tree().process_frame
	var dropped := get_tree().get_nodes_in_group("material_pickups").size()
	_expect(dropped > 0 and dropped < 60, "60 goblins drop some material: %d" % dropped)


func _check_victory_pays() -> void:
	var before := _count_gathered()
	RunManager.end_run(true)
	var gained := _count_gathered() - before
	_expect(gained == MaterialLoot.DEFINITION.boss_amount, "a victory pays %d" % gained)
	SaveManager.load_game()
	_expect(_count_saved() == _count_gathered(), "the reward is saved")


func _kill_goblin(is_elite: bool) -> void:
	var goblin := _place(load(GOBLIN.scene_path), Vector3(0.0, 0.0, -2.0))
	var definition := GOBLIN.duplicate() as EnemyDefinition
	definition.is_elite = is_elite
	goblin.definition = definition
	goblin.take_damage(1000.0)


func _count_gathered() -> int:
	return _sum(_pouch.get_gathered().values())


func _count_saved() -> int:
	return _sum(SaveManager.data["materials"].values())


func _sum(amounts: Array) -> int:
	return amounts.reduce(func(total: int, amount: int) -> int: return total + amount, 0)


func _wait_until(is_done: Callable) -> void:
	for frame in MOST_FRAMES:
		if is_done.call():
			return
		await get_tree().physics_frame


func _finish() -> void:
	RunManager.abort_run()
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	_report("GATHERING")
