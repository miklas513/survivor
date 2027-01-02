extends Node3D

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const SKELETON_SCENE := preload("res://scenes/enemies/skeleton.tscn")
const BOSS_SCENE := preload("res://scenes/bosses/forest_king.tscn")
const TOUGH_HEALTH := 100000.0
const CROWD_SIZE := 70

var _failures: Array[String] = []
var _player: Node3D = null
var _effect: Node3D = null
var _direct_hits: int = 0


func _ready() -> void:
	seed(5)
	add_to_group("hit_listeners")
	RunManager.start_run()
	await _check_thorns()
	await _check_shattering()
	await _check_freezing()
	await _check_fire_trail()
	await _check_venom()
	await _check_harmless_spit()
	_check_venom_text()
	await _check_second_sun()
	await _check_life_drain()
	await _check_shadow()
	await _check_crowd()
	if _failures.is_empty():
		print("TEST_BOSS_ITEM_EFFECTS OK")
	else:
		push_error("TEST_BOSS_ITEM_EFFECTS FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)


func on_enemy_hit(_enemy: Node3D) -> void:
	_direct_hits += 1


func _check_thorns() -> void:
	_equip(&"forest_crown")
	var near := _add_enemy(2.5)
	var far := _add_enemy(8.0)
	_player.take_damage(10.0)
	_expect(_is_hurt(near) and not _is_hurt(far), "thorns hit near enemies only")
	near.health = TOUGH_HEALTH
	_player.take_damage(10.0)
	_expect(not _is_hurt(near), "a blocked hit grows no thorns")
	await _clean_up()


func _check_shattering() -> void:
	_equip(&"crystal_grip")
	_effect.chance = 1.0
	_effect.splinter_count = 24
	var witness := _add_enemy(9.5)
	var victim := _add_enemy(7.5)
	victim.take_damage(TOUGH_HEALTH * 2.0)
	await _wait(20)
	_expect(_is_hurt(witness), "splinters hit the neighbours")
	await _clean_up()


func _check_freezing() -> void:
	_equip(&"frost_fang")
	_effect.chance = 1.0
	var enemy := _add_enemy(6.0)
	enemy.apply_burn(10.0, 1.0)
	await _wait(3)
	_expect(not enemy._chill.is_frozen(), "burning alone does not freeze")
	enemy.take_damage(1.0)
	_expect(enemy._chill.is_frozen(), "a hit freezes")
	var other := _add_enemy(7.0)
	other.take_damage(1.0)
	_expect(not other._chill.is_frozen(), "but not everybody at once")
	await _wait(35)
	var boss := BOSS_SCENE.instantiate() as Node3D
	boss.position = Vector3(12.0, 0.0, 0.0)
	add_child(boss)
	boss.take_damage(1.0)
	_expect(not boss._chill.is_frozen(), "a boss never freezes")
	_expect(boss._chill.get_speed_factor() < 1.0, "it only gets slower")
	boss.free()
	await _clean_up()


func _check_fire_trail() -> void:
	_equip(&"hell_treads")
	var enemy := _add_enemy(0.0)
	enemy.global_position = Vector3(0.0, 0.0, -1.5)
	_player.try_dash()
	await _wait(12)
	var places: Array = _effect.get_burning_places()
	_expect(places.size() in [3, 4], "the dash lays a trail: %d" % places.size())
	await _wait(35)
	_expect(_is_hurt(enemy), "the trail burns enemies")
	_expect(_effect.get_burning_places().size() == places.size(), "walking lays no fire")
	_effect._places.clear()
	await _clean_up()


func _check_venom() -> void:
	_equip(&"hydra_claws")
	_effect._until_spit = 0.0
	var enemies := _add_scattered_enemies()
	var direct_hits := _direct_hits
	await _wait(35)
	_expect(_is_poisoned(enemies[0]) and _is_poisoned(enemies[1]), "two heads poison two enemies")
	_expect(not _is_poisoned(enemies[2]), "the third enemy is spared")
	_expect(_is_hurt(enemies[0]) and _is_hurt(enemies[1]), "the poison hurts")
	_expect(_direct_hits == direct_hits, "venom triggers no hit effects")
	await _clean_up()


func _check_harmless_spit() -> void:
	_equip(&"hydra_claws")
	_effect._until_spit = 0.0
	_effect.poison_damage_per_second = 0.0
	var enemies := _add_scattered_enemies()
	await _wait(35)
	_expect(not enemies.any(_is_hurt), "the spit itself deals no damage")
	_expect(_effect._until_spit > 5.0, "the heads spit rarely")
	await _clean_up()


func _check_venom_text() -> void:
	var claws := EquipmentCatalog.new().get_unique(&"hydra_claws")
	var heads := claws.effect_scene.instantiate()
	_expect("Alle %d Sekunden" % heads.interval in claws.effect_text, "the text names the interval")
	_expect("%d Sekunden lang" % heads.poison_duration in claws.effect_text, "and the poison time")
	_expect(heads.head_count == 2 and "zwei Giftschläuche" in claws.effect_text, "and the heads")
	heads.free()


func _add_scattered_enemies() -> Array[Node3D]:
	var enemies: Array[Node3D] = []
	for distance: float in [4.0, 5.0, 6.0]:
		enemies.append(_add_enemy(distance))
		enemies[-1].position = enemies[-1].position.rotated(Vector3.UP, distance * 2.0)
	return enemies


func _check_second_sun() -> void:
	_equip(&"sun_plate")
	var enemy := _add_enemy(3.0)
	_player.take_damage(5000.0)
	_expect(_player.is_alive() and is_equal_approx(_player.health, 35.0), "the first death fails")
	_expect(_is_hurt(enemy), "the sun burns enemies")
	_player.take_damage(5000.0)
	_expect(_player.is_alive(), "a short protection follows")
	_player._invulnerable_left = 0.0
	_player.take_damage(5000.0)
	_expect(not _player.is_alive(), "the second death is real")
	RunManager.start_run()
	await _clean_up()


func _check_life_drain() -> void:
	_equip(&"blood_ruby")
	_player.health = 80.0
	await _wait(2)
	_expect(is_equal_approx(_player.health, 80.0), "without victims there is no blood")
	var enemy := _add_enemy(3.0)
	await _wait(2)
	_expect(_is_hurt(enemy) and is_equal_approx(_player.health, 81.0), "it drains and heals")
	_expect(_effect._until_bite > 1.5, "a healthy hero drinks slowly")
	_player.health = 20.0
	_effect._until_bite = 0.0
	await _wait(2)
	_expect(_effect._until_bite < 1.0, "a wounded hero drinks faster")
	await _clean_up()


func _check_shadow() -> void:
	_equip(&"night_blade")
	var enemy := _add_enemy(5.0)
	_player.try_dash()
	await _wait(45)
	_expect(find_children("ShadowTwin*", "", false, false).size() == 1, "a dash calls one shadow")
	_expect(_is_hurt(enemy), "the shadow fights")
	for twin in find_children("ShadowTwin*", "", false, false):
		twin.free()
	await _clean_up()


func _check_crowd() -> void:
	_player = PLAYER_SCENE.instantiate()
	add_child(_player)
	for unique in EquipmentCatalog.new().uniques:
		_player.add_child(unique.effect_scene.instantiate())
	for i in CROWD_SIZE:
		var enemy := _add_enemy(2.0 + i * 0.1)
		enemy.position = enemy.position.rotated(Vector3.UP, i * 0.7)
	_player.max_health = TOUGH_HEALTH
	_player.health = TOUGH_HEALTH
	_player.try_dash()
	await _wait(10)
	_expect(_player.is_alive(), "all effects together work in a crowd")


func _equip(unique_id: StringName) -> void:
	_player = PLAYER_SCENE.instantiate()
	add_child(_player)
	_effect = EquipmentCatalog.new().get_unique(unique_id).effect_scene.instantiate()
	_player.add_child(_effect)


func _add_enemy(distance: float) -> Node3D:
	var enemy := SKELETON_SCENE.instantiate() as Node3D
	enemy.position = Vector3(distance, 0.0, 0.0)
	add_child(enemy)
	enemy.max_health = TOUGH_HEALTH
	enemy.health = TOUGH_HEALTH
	enemy.contact_damage = 0.0
	return enemy


func _is_hurt(enemy: Node3D) -> bool:
	return enemy.health < TOUGH_HEALTH


func _is_poisoned(enemy: Node3D) -> bool:
	return enemy._poison._time_left > 0.0


func _clean_up() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.free()
	_player.free()
	await _wait(1)


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
