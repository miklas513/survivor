extends Node3D
## Headless test for the Forest King: spawn, telegraphs, HP bar and victory.

var _player: Node3D = null
var _failures: int = 0
var _run_won: bool = false
var _boss_died: bool = false
var _telegraphs: Array[StringName] = []
var _health_events: Array = []


func _ready() -> void:
	_build_world()
	await get_tree().process_frame

	RunManager.start_run()
	RunManager.run_won.connect(func(_stats: Dictionary) -> void: _run_won = true)

	await _verify_boss_spawn()
	await _verify_boss_fight()
	_finish()


func _build_world() -> void:
	_player = Node3D.new()
	_player.name = "DummyPlayer"
	_player.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(_player)


func _verify_boss_spawn() -> void:
	var wave_manager: Variant = load("res://scripts/managers/wave_manager.gd").new()
	add_child(wave_manager)
	await get_tree().process_frame

	var spawner: Node = load("res://scenes/enemies/enemy_spawner.tscn").instantiate()
	add_child(spawner)
	await get_tree().process_frame
	spawner.set_physics_process(false)

	RunManager.elapsed = 601.0
	wave_manager.refresh()
	await get_tree().physics_frame
	await get_tree().physics_frame

	var boss := spawner.get_boss() as Node3D
	_check(boss != null, "boss should spawn on the 10:00 wave")
	if boss != null:
		_check(boss.is_in_group("boss"), "boss must be in group boss")
		_check(boss.is_in_group("enemies"), "boss must be targetable via group enemies")
		_check(float(boss.get("max_health")) > 0.0, "boss needs health")
		boss.set_physics_process(false)
		boss.queue_free()
		await get_tree().physics_frame

	spawner.queue_free()
	wave_manager.queue_free()
	await get_tree().physics_frame


func _verify_boss_fight() -> void:
	var scene := load("res://scenes/bosses/forest_king.tscn") as PackedScene
	_check(scene != null, "forest_king scene must load")
	if scene == null:
		return

	var boss := scene.instantiate() as Node3D
	_check(boss != null, "forest_king scene must instantiate")
	if boss == null:
		return

	boss.set("auto_attack", false)
	boss.connect("attack_telegraphed", func(kind: StringName, _delay: float) -> void: _telegraphs.append(kind))
	boss.connect("health_changed", func(current: float, maximum: float) -> void: _health_events.append([current, maximum]))
	boss.connect("boss_died", func() -> void: _boss_died = true)
	add_child(boss)
	boss.global_position = _player.global_position + Vector3(0.0, 0.0, -5.0)
	await get_tree().physics_frame

	_check(absf(float(boss.get("health")) - 2500.0) < 0.01, "boss starts at 2500 HP")
	_check(not _health_events.is_empty(), "boss should emit health_changed")

	var hud: CanvasLayer = load("res://scenes/ui/hud.tscn").instantiate()
	add_child(hud)
	await get_tree().process_frame

	var boss_box := hud.get_node_or_null("BossBox") as Control
	var boss_bar := hud.get_node_or_null("BossBox/BossBar") as ProgressBar
	_check(boss_box != null and boss_box.visible, "HUD boss bar should appear while a boss exists")
	_check(boss_bar != null and absf(boss_bar.max_value - 2500.0) < 0.01, "boss HP bar max should match boss health")

	boss.call("take_damage", 100.0)
	await get_tree().process_frame
	_check(absf(float(boss.get("health")) - 2415.0) < 0.01, "boss armor should reduce damage by 15%")
	_check(boss_bar != null and absf(boss_bar.value - 2415.0) < 0.01, "boss HP bar should react to damage")
	_check(_health_events.size() >= 2, "boss should emit health_changed on damage")

	await _verify_rage(boss)
	await _verify_spikes(boss)
	await _verify_charge(boss)
	await _verify_summon(boss)

	var kills_before: int = RunManager.kills
	boss.call("take_damage", 100000.0)
	_check(_boss_died, "boss should emit boss_died")
	_check(RunManager.kills == kills_before + 1, "boss death should count as a kill")
	_check(_run_won, "defeating the boss should end the run as a victory")
	_check(RunManager.victory, "RunManager should flag the run as victory")
	_check(not RunManager.run_active, "run should be inactive after boss death")
	_check(boss_bar != null and boss_bar.value <= 0.01, "boss HP bar should be empty after death")

	get_tree().paused = false


func _verify_rage(boss: Node3D) -> void:
	boss.call("take_damage", 2000.0)
	await get_tree().physics_frame
	await _wait_frames(60)

	_check(_telegraphs.has(&"rage"), "low health should telegraph rage")
	_check(bool(boss.call("is_enraged")), "boss should be enraged below 40% health")
	_check(boss.get_node_or_null("RageAura") != null, "rage should add a visible aura")


func _verify_spikes(boss: Node3D) -> void:
	var damage_before: float = _player.get("damage_taken")
	_telegraphs.clear()
	boss.call("force_attack", &"spikes")
	await get_tree().physics_frame
	_check(_telegraphs.has(&"spikes"), "spikes should be telegraphed before impact")
	_check(_marker_count(boss) > 0, "spikes need visible warning markers")
	await _wait_frames(60)
	_check(float(_player.get("damage_taken")) > damage_before, "standing in a spike marker should hurt")


func _verify_charge(boss: Node3D) -> void:
	_telegraphs.clear()
	var start := boss.global_position
	boss.call("force_attack", &"charge")
	await get_tree().physics_frame
	_check(_telegraphs.has(&"charge"), "charge should be telegraphed before moving")
	_check(_marker_count(boss) > 0, "charge needs a visible warning marker")
	await _wait_frames(58)
	_check(boss.global_position.distance_to(start) > 1.0, "charge should move the boss")


func _verify_summon(boss: Node3D) -> void:
	_telegraphs.clear()
	boss.call("force_attack", &"summon")
	await get_tree().physics_frame
	_check(_telegraphs.has(&"summon"), "summon should be telegraphed")
	await _wait_frames(52)

	var live_enemies := 0
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Node3D
		if enemy == null or not is_instance_valid(enemy):
			continue
		if enemy.has_method("is_alive") and not bool(enemy.call("is_alive")):
			continue
		if enemy != boss:
			live_enemies += 1
	_check(live_enemies >= 3, "summon should create minions")


func _marker_count(boss: Node3D) -> int:
	var root := boss.get_node_or_null("Telegraphs")
	if root == null:
		return 0
	return root.get_child_count()


func _wait_frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _finish() -> void:
	if _failures == 0:
		print("TEST_BOSS OK")
	else:
		push_error("TEST_BOSS FAILED: %d issue(s)" % _failures)


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("TEST_BOSS: " + message)
