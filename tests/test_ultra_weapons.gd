extends Node3D

const DummyPlayer := preload("res://tests/helpers/dummy_player.gd")
const DummyTarget := preload("res://tests/helpers/dummy_target.gd")
const UPGRADE_SYSTEM := preload("res://scripts/progression/upgrade_system.gd")
const WEAPON_HEIGHT := Vector3(0.0, 1.2, 0.0)
const TARGET_HEALTH := 1000000.0
const ARENA_DISTANCE := 200.0
const ATTACK_FRAMES := 260
const MIN_DAMAGE_GAIN := 1.8
const TARGET_PLACES: Array[Vector3] = [
	Vector3(0.0, 0.0, -2.4), Vector3(3.0, 0.0, 0.0), Vector3(-2.0, 0.0, 2.0), Vector3(0.0, 0.0, 6.0)
]

var _failures: Array[String] = []
var _arena_count := 0


func _ready() -> void:
	seed(4)
	RunManager.start_run()
	_check_data()
	_check_unlocking()
	_check_hints()
	_check_offers_help()
	await _check_damage()
	if _failures.is_empty():
		print("TEST_ULTRA_WEAPONS OK")
	else:
		push_error("TEST_ULTRA_WEAPONS FAILED: " + ", ".join(_failures))


func _check_data() -> void:
	var system := _add_system()
	var used := {}
	for ultra: UltraWeaponDefinition in system.ultras:
		for id in [ultra.weapon, ultra.passive]:
			_expect(system.get_definition(id) != null, "%s needs %s" % [ultra.id, id])
			_expect(not used.has(id), "%s is used once" % id)
			used[id] = true
		_expect(ultra.icon != null, "%s has an icon" % ultra.id)
	_expect(used.size() == system.definitions.size(), "every upgrade has a partner")
	system.free()


func _check_unlocking() -> void:
	var player := _add_player()
	var system := _add_system()
	var unlocked: Array[UltraWeaponDefinition] = []
	system.ultra_unlocked.connect(
		func(ultra: UltraWeaponDefinition) -> void: unlocked.append(ultra)
	)
	for ultra: UltraWeaponDefinition in system.ultras:
		var weapon := _add_weapon(player, system.get_definition(ultra.weapon))
		_grant(system, ultra.weapon, 5)
		_grant(system, ultra.passive, 4)
		_expect(not weapon.is_ultra(), "%s waits for the full passive" % ultra.id)
		_grant(system, ultra.passive, 1)
		_expect(weapon.is_ultra() and unlocked.back() == ultra, "%s unlocks" % ultra.id)
	_expect(unlocked.size() == system.ultras.size(), "every ultra weapon unlocks once")
	player.free()
	system.free()


func _check_hints() -> void:
	SaveManager.data["discovered"] = []
	var player := _add_player()
	var system := _add_system()
	var fireball: UpgradeDefinition = system.get_definition(&"fireball")
	_expect(system.describe_ultra(fireball) == "", "an unknown pair stays secret")
	SaveManager.discover(&"inferno")
	_expect(system.describe_ultra(fireball) == "Ultra mit Flame Tome", "partner is shown")
	_add_weapon(player, fireball)
	_grant(system, &"flame_tome", 5)
	_grant(system, &"fireball", 4)
	_expect(system.describe_ultra(fireball) == "Ultra: Inferno!", "last step is shown")
	SaveManager.data["discovered"] = []
	_grant(system, &"fireball", 1)
	_expect(SaveManager.is_discovered(&"inferno"), "forming the ultra reveals the pair")
	_expect(SaveManager.is_discovered(&"fireball"), "picking a weapon reveals it")
	player.free()
	system.free()


func _check_offers_help() -> void:
	var system := _add_system()
	_grant(system, &"fireball", 3)
	_grant(system, &"vitality", 1)
	var helpful := 0
	for i in 200:
		var ids: Array = system.get_offers(3).map(
			func(offer: UpgradeDefinition) -> StringName: return offer.id
		)
		if &"fireball" in ids or &"flame_tome" in ids:
			helpful += 1
	_expect(helpful > 100, "the closest pair is offered often: %d of 200" % helpful)
	system.free()


func _check_damage() -> void:
	var system := _add_system()
	var arenas := {}
	for ultra: UltraWeaponDefinition in system.ultras:
		var definition: UpgradeDefinition = system.get_definition(ultra.weapon)
		arenas[ultra] = [_add_arena(definition), _add_arena(definition)]
		arenas[ultra][1].get_child(0).evolve(ultra)
	for i in ATTACK_FRAMES:
		await get_tree().physics_frame
	for ultra: UltraWeaponDefinition in arenas:
		var normal := _damage_in(arenas[ultra][0])
		var stronger := _damage_in(arenas[ultra][1])
		print("%s: %.0f -> %.0f, x%.1f" % [ultra.id, normal, stronger, stronger / normal])
		_expect(stronger > normal * MIN_DAMAGE_GAIN, "%s is much stronger" % ultra.id)


func _add_arena(definition: UpgradeDefinition) -> Node3D:
	_arena_count += 1
	var player := _add_player()
	player.position.x = ARENA_DISTANCE * _arena_count
	var weapon := _add_weapon(player, definition)
	weapon.unlock()
	for i in definition.max_level - 1:
		weapon.upgrade_weapon()
	for place in TARGET_PLACES:
		player.add_child(_create_target(place))
	return player


func _damage_in(arena: Node3D) -> float:
	var damage := 0.0
	for child in arena.get_children():
		if child.get_script() == DummyTarget:
			damage += TARGET_HEALTH - child.health
	return damage


func _create_target(place: Vector3) -> Node3D:
	var target := StaticBody3D.new()
	target.collision_layer = 4
	target.set_script(DummyTarget)
	target.set("health", TARGET_HEALTH)
	var shape := CollisionShape3D.new()
	shape.shape = CapsuleShape3D.new()
	shape.position = Vector3.UP
	target.add_child(shape)
	target.position = place
	return target


func _add_player() -> Node3D:
	var player := Node3D.new()
	player.set_script(DummyPlayer)
	add_child(player)
	return player


func _add_weapon(player: Node3D, definition: UpgradeDefinition) -> AutoWeapon:
	var player_scene: Node = load("res://scenes/player/player.tscn").instantiate()
	var weapon := player_scene.get_node(definition.weapon_node_name).duplicate() as AutoWeapon
	player_scene.free()
	weapon.position = WEAPON_HEIGHT
	player.add_child(weapon)
	return weapon


func _add_system() -> Node:
	var system := Node.new()
	system.set_script(UPGRADE_SYSTEM)
	add_child(system)
	return system


func _grant(system: Node, id: StringName, count: int) -> void:
	for i in count:
		system.grant(id)


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
