extends Node3D

const TEST_SAVE := "user://test_turrets.cfg"
const META := SaveManager.META_SECTION
const MATERIALS: Array[StringName] = [&"wood", &"stone", &"ore"]
const PLENTY := 100000
const SITE := &"gate_left"
const OTHER_SITE := &"gate_right"
const SKELETON_SCENE := preload("res://scenes/enemies/skeleton.tscn")
const FRAMES_FOR_A_HIT := 90

var _failures: Array[String] = []
var _saves: int = 0


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.game_saved.connect(func() -> void: _saves += 1)
	_check_poor_hero()
	_check_building()
	_check_last_level()
	_check_change_of_kind()
	_check_change_with_small_purse()
	_check_unknown_turret()
	_check_broken_save()
	for turret in TurretYard.new().definitions:
		await _check_shooting(turret)
	_finish()


func _start(amount: int) -> TurretYard:
	SaveManager.reset_progress()
	for id in MATERIALS:
		SavedMaterials.stage(id, amount)
	SaveManager.add_gold(amount)
	return TurretYard.new()


func _find(yard: TurretYard, id: StringName) -> TurretDefinition:
	for turret in yard.definitions:
		if turret.id == id:
			return turret
	return null


func _check_poor_hero() -> void:
	var yard := _start(0)
	_expect(yard.definitions.size() == 3, "there are three kinds of turrets")
	for turret in yard.definitions:
		_expect(not yard.build(SITE, turret), "%s is not free" % turret.id)
	_expect(yard.get_turret(SITE) == null, "a refused order builds nothing")


func _check_building() -> void:
	var yard := _start(PLENTY)
	var tower := _find(yard, &"arrow_tower")
	var price := yard.get_price(SITE, tower)
	_saves = 0
	_expect(yard.build(SITE, tower), "a turret is built")
	_expect(_saves == 1, "building saves once, not %d times" % _saves)
	_expect(SaveManager.get_gold() == PLENTY - price.gold, "the gold is paid")
	for id in price.materials:
		var left := PLENTY - price.materials[id]
		_expect(SavedMaterials.get_amount(id) == left, "%s is paid" % id)
	SaveManager.load_game()
	_expect(TurretYard.new().get_turret(SITE).id == &"arrow_tower", "the turret stays")
	_expect(TurretYard.new().get_level(SITE) == 1, "a new turret has level 1")
	_expect(yard.get_turret(OTHER_SITE) == null, "other sites stay empty")
	var next := yard.get_price(SITE, tower)
	_expect(next.gold > price.gold, "the next level costs more")


func _check_last_level() -> void:
	var yard := _start(PLENTY)
	var tower := _find(yard, &"catapult")
	for level in tower.max_level:
		_expect(yard.build(SITE, tower), "level %d is built" % (level + 1))
	_expect(yard.is_complete(SITE, tower), "the last level is reached")
	_expect(not yard.build(SITE, tower), "nothing follows the last level")
	_expect(yard.get_level(SITE) == tower.max_level, "the level stays at the last one")


func _check_change_of_kind() -> void:
	var yard := _start(PLENTY)
	var old := _find(yard, &"arrow_tower")
	var new := _find(yard, &"frost_tower")
	for level in 3:
		yard.build(SITE, old)
	var price := yard.get_price(SITE, new)
	_saves = 0
	_expect(yard.build(SITE, new), "the kind changes")
	_expect(_saves == 1, "a change saves once, not %d times" % _saves)
	_expect(yard.get_turret(SITE) == new and yard.get_level(SITE) == 1, "it starts at level 1")
	_expect(SaveManager.get_gold() == PLENTY - price.gold, "the old gold comes back")
	for id in MATERIALS:
		var left: int = PLENTY - price.materials.get(id, 0)
		_expect(SavedMaterials.get_amount(id) == left, "the old %s comes back" % id)


func _check_change_with_small_purse() -> void:
	var yard := _start(0)
	var old := _find(yard, &"arrow_tower")
	var new := _find(yard, &"frost_tower")
	SavedTurrets.stage(SITE, old.id, 1)
	_expect(not yard.build(SITE, new), "a refund alone does not pay for everything")
	_expect(yard.get_turret(SITE) == old, "a refused change keeps the turret")
	var price := yard.get_price(SITE, new)
	var refund := yard.get_refund(SITE, new)
	SaveManager.add_gold(price.gold - refund.gold)
	for id in price.materials:
		SavedMaterials.stage(id, maxi(0, price.materials[id] - refund.materials.get(id, 0)))
	_expect(yard.build(SITE, new), "the refund counts towards the price")
	_expect(SaveManager.get_gold() == 0, "nothing is paid twice")


func _check_unknown_turret() -> void:
	_start(PLENTY)
	var future := {"kind": "dragon_perch", "level": 2, "extra": "x"}
	_store({String(SITE): future})
	SaveManager.load_game()
	var yard := TurretYard.new()
	_expect(yard.get_turret(SITE) == null and yard.get_level(SITE) == 0, "it is not shown")
	_expect(not yard.build(SITE, yard.definitions[0]), "an unknown turret is not overwritten")
	_expect(yard.build(OTHER_SITE, yard.definitions[0]), "other sites can be used")
	SaveManager.load_game()
	_expect(SaveManager.data["turrets"].get(String(SITE)) == future, "an unknown turret is kept")


func _check_broken_save() -> void:
	for wrong: Variant in [5, [], {"a": 5}, {"a": {}}, {"a": {"kind": 3, "level": "x"}}]:
		_start(PLENTY)
		_store(wrong)
		SaveManager.load_game()
		_expect(SaveManager.data["turrets"].is_empty(), "%s becomes no turret" % [wrong])
		_expect(SaveManager.get_gold() == PLENTY, "the gold stays with %s" % [wrong])


func _store(turrets: Variant) -> void:
	var file := ConfigFile.new()
	file.load(TEST_SAVE)
	file.set_value(META, "turrets", turrets)
	file.save(TEST_SAVE)


func _check_shooting(definition: TurretDefinition) -> void:
	RunManager.start_run()
	var turret := Turret.new(definition, 1)
	add_child(turret)
	var enemy := SKELETON_SCENE.instantiate() as Node3D
	enemy.position = Vector3(0.0, 0.0, definition.get_reach(1) - 2.0)
	var far_enemy := SKELETON_SCENE.instantiate() as Node3D
	far_enemy.position = Vector3(0.0, 0.0, definition.get_reach(1) + 4.0)
	for target: Node3D in [enemy, far_enemy]:
		add_child(target)
		target.set("health", float(PLENTY))
		target.set("max_health", float(PLENTY))
	for frame in FRAMES_FOR_A_HIT:
		await get_tree().physics_frame
	_expect(enemy.get("health") < PLENTY, "%s hits" % definition.id)
	_expect(is_equal_approx(far_enemy.get("health"), PLENTY), "%s has a reach" % definition.id)
	var is_cold: bool = enemy.get("_chill").get_speed_factor() < 1.0
	_expect(is_cold == (definition.shot.chill_stacks > 0), "%s chills as described" % definition.id)
	for node: Node in [turret, enemy, far_enemy]:
		node.free()


func _finish() -> void:
	RunManager.abort_run()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if _failures.is_empty():
		print("TEST_TURRETS OK")
	else:
		push_error("TEST_TURRETS FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
