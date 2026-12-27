extends Node3D
## Every offered Magic Bolt upgrade must have an effect, and Fortune must raise the rare-drop chance.

const EXPECTED_PASSIVE_BONUSES := {
	"arcane_power": [&"damage_mult", 0.15],
	"swift_hands": [&"attack_speed_mult", 0.12],
	"vitality": [&"max_health", 20.0],
	"quick_feet": [&"move_speed", 0.08],
	"magnetism": [&"pickup_radius", 0.25],
}

var _failures: int = 0


func _ready() -> void:
	RunManager.start_run()
	var player := Node3D.new()
	player.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(player)

	_verify_magic_bolt(player)
	_verify_passive_bonuses(player)
	await _verify_rare_drops(player)

	if _failures == 0:
		print("TEST_UPGRADE_EFFECTS OK")
	else:
		push_error("TEST_UPGRADE_EFFECTS FAILED: %d issue(s)" % _failures)


func _verify_magic_bolt(player: Node) -> void:
	var pivot: Node = load("res://scenes/weapons/weapon_pivot.tscn").instantiate()
	pivot.name = "WeaponPivot"
	player.add_child(pivot)
	var system := Node.new()
	system.set_script(load("res://scripts/progression/upgrade_system.gd"))
	add_child(system)

	var bolt: UpgradeDefinition = load("res://data/upgrades/magic_bolt.tres")
	var picks := 0
	while bolt in system.call("get_offers", 100) and picks < 20:
		var before: int = pivot.call("get_weapon_level")
		system.call("apply", bolt)
		picks += 1
		_check(int(pivot.call("get_weapon_level")) == before + 1, "bolt pick %d has no effect" % picks)
	_check(int(pivot.call("get_weapon_level")) == bolt.max_level, "bolt reaches max level")
	_check(picks == bolt.max_level - bolt.start_level, "bolt pick count is %d" % picks)


func _verify_passive_bonuses(player: Node) -> void:
	var system := Node.new()
	system.set_script(load("res://scripts/progression/upgrade_system.gd"))
	add_child(system)

	var bonuses: Array = player.get("bonuses")
	for id: String in EXPECTED_PASSIVE_BONUSES:
		bonuses.clear()
		system.call("apply", load("res://data/upgrades/%s.tres" % id))
		_check(bonuses == [EXPECTED_PASSIVE_BONUSES[id]], "%s applied %s" % [id, bonuses])
		_check(int(system.call("get_level", StringName(id))) == 1, "%s reaches level 1" % id)


func _verify_rare_drops(player: Node) -> void:
	var enemy := await _kill_enemy(player, 0.0, 1.0)
	_check(not enemy.is_rare and enemy.value == 1, "no rare drop at zero chance")
	enemy = await _kill_enemy(player, 0.0, 2.0)
	_check(enemy.is_rare and enemy.value == 3, "fortune bonus makes the drop rare and worth triple")

	var probe: Node = load("res://scenes/enemies/skeleton.tscn").instantiate()
	add_child(probe)
	player.set("rare_drop_mult", 1.0)
	_check(is_equal_approx(probe.call("_rare_drop_chance"), 0.02), "base chance is 2 %")
	player.set("rare_drop_mult", 1.2)
	_check(is_equal_approx(probe.call("_rare_drop_chance"), 0.22), "fortune 10 adds 20 points")
	probe.queue_free()


## Kills a one-XP enemy far from the player and returns the crystal it dropped.
func _kill_enemy(player: Node, chance: float, mult: float) -> Node:
	player.set("rare_drop_mult", mult)
	var enemy: Node3D = load("res://scenes/enemies/skeleton.tscn").instantiate()
	add_child(enemy)
	enemy.global_position = Vector3(30.0, 0.0, 0.0)
	enemy.set("xp_value", 1)
	enemy.set("rare_drop_chance", chance)
	enemy.call("take_damage", 100000.0)
	var crystal: Node = get_tree().get_nodes_in_group("pickups").back()
	await get_tree().physics_frame
	crystal.remove_from_group("pickups")
	return crystal


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("TEST_UPGRADE_EFFECTS: " + message)
