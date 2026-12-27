extends Node3D

var _failures: int = 0
var _spawner: Node = null
var _wave_manager: Node = null
var _hud: CanvasLayer = null
var _upgrades: Node = null


func _ready() -> void:
	_build_world()
	await get_tree().process_frame

	RunManager.start_run()
	_wave_manager = load("res://scripts/managers/wave_manager.gd").new()
	add_child(_wave_manager)
	await get_tree().process_frame

	_spawner = load("res://scenes/enemies/enemy_spawner.tscn").instantiate()
	add_child(_spawner)
	await get_tree().process_frame

	RunManager.elapsed = 480.0
	_wave_manager.call("refresh")
	await get_tree().process_frame

	var miniboss := _spawner.call("get_miniboss") as Node3D
	_check(miniboss != null, "mini-boss should spawn on the 08:00 wave")
	if miniboss == null:
		_finish()
		return

	_check(miniboss.is_in_group("enemies"), "mini-boss must be targetable via group enemies")
	_check(miniboss.is_in_group("miniboss"), "mini-boss must be in group miniboss")
	_check(miniboss.is_in_group("boss"), "mini-boss must bind the boss HP bar")
	_check(
		str(miniboss.get("display_name")) == "Skelett-Kriegsherr",
		"mini-boss should expose its display name"
	)
	_check(
		absf(float(miniboss.get("health")) - 1960.0) < 0.1,
		"mini-boss health should scale with wave difficulty"
	)
	_check(
		not _has_available_definition(&"skeleton_warlord"),
		"mini-boss must not enter the regular spawn pool"
	)

	_hud = load("res://scenes/ui/hud.tscn").instantiate() as CanvasLayer
	add_child(_hud)
	await get_tree().process_frame

	var boss_box := _hud.get_node_or_null("BossBox") as Control
	var boss_name := _hud.get_node_or_null("BossBox/BossName") as Label
	var boss_bar := _hud.get_node_or_null("BossBox/BossBar") as ProgressBar
	_check(boss_box != null and boss_box.visible, "HUD boss bar should show the mini-boss")
	_check(
		boss_name != null and boss_name.text == "Skelett-Kriegsherr",
		"HUD should name the mini-boss"
	)
	_check(
		boss_bar != null and absf(boss_bar.max_value - 1960.0) < 0.1,
		"mini-boss HP bar should use scaled health"
	)

	miniboss.set_physics_process(false)
	for i in 90:
		await get_tree().physics_frame
	_check(
		int(_spawner.get("alive_count")) > 0, "regular enemies should keep spawning during the wave"
	)

	var reward_screen := _open_reward_screen()
	miniboss.call("take_damage", 100000.0)
	await get_tree().process_frame
	await get_tree().process_frame

	_check(reward_screen.visible, "a defeated mini-boss should grant an upgrade")
	var title := reward_screen.get_node("Center/Panel/VBox/Title") as Label
	_check(title.text == "Mini-Boss besiegt!", "the reward should name its reason")
	reward_screen.call("_on_offer_selected", _upgrades.definitions[0])
	_check(not reward_screen.visible, "one mini-boss should grant one upgrade")
	_check(not get_tree().paused, "the run should go on after the reward")
	_check(_spawner.call("get_miniboss") == null, "mini-boss should clear after death")
	_check(RunManager.kills == 1, "mini-boss death should count as a run kill")
	_check(
		boss_box != null and not boss_box.visible,
		"HUD boss bar should hide after the mini-boss dies"
	)

	_finish()


func _open_reward_screen() -> CanvasLayer:
	_upgrades = load("res://scripts/progression/upgrade_system.gd").new()
	add_child(_upgrades)
	var screen := load("res://scenes/ui/level_up_screen.tscn").instantiate() as CanvasLayer
	add_child(screen)
	return screen


func _has_available_definition(id: StringName) -> bool:
	var available: Array[EnemyDefinition] = []
	available.assign(_spawner.call("get_available_definitions", 480.0))
	for definition in available:
		if definition.id == id:
			return true
	return false


func _build_world() -> void:
	var ground := StaticBody3D.new()
	ground.collision_layer = 1
	ground.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(80, 1, 80)
	shape.shape = box
	shape.position = Vector3(0, -0.5, 0)
	ground.add_child(shape)
	add_child(ground)

	var player := Node3D.new()
	player.name = "DummyPlayer"
	player.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(player)


func _finish() -> void:
	RunManager.abort_run()
	get_tree().paused = false
	if _hud != null:
		_hud.queue_free()
	if _spawner != null:
		_spawner.queue_free()
	if _wave_manager != null:
		_wave_manager.queue_free()

	if _failures == 0:
		print("TEST_MINIBOSS OK")
	else:
		push_error("TEST_MINIBOSS FAILED (%d checks)" % _failures)


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("TEST_MINIBOSS: " + message)
