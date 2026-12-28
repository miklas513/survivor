extends Node

const TEST_SAVE := "user://test_enemy_speed.cfg"
const GAME_SCENE := preload("res://scenes/game/game.tscn")
const MINIBOSS_TIME := 481.0
const MIN_MINIBOSS_SHARE := 0.85
const FRAMES_UNTIL_CALL := 260

var _failures: Array[String] = []
var _player: Node3D = null


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset_progress()
	SaveManager.unlock_character(&"rogue")
	SaveManager.set_selected_character(&"rogue")
	SaveManager.data["permanent_upgrades"]["agility"] = 10
	var game := GAME_SCENE.instantiate()
	add_child(game)
	_player = get_tree().get_first_node_in_group("player")
	_player.max_health = 100000.0
	_player.health = _player.max_health
	_check_growth()
	await _check_reinforcements(game.get_node("EnemySpawner"))
	_check_minibosses()
	RunManager.abort_run()
	game.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if _failures.is_empty():
		print("TEST_ENEMY_SPEED OK")
	else:
		push_error("TEST_ENEMY_SPEED FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)


func _check_growth() -> void:
	var walkers: Array[Node] = [
		load("res://scenes/enemies/skeleton.tscn").instantiate(),
		load("res://scenes/bosses/forest_king.tscn").instantiate(),
	]
	for walker in walkers:
		add_child(walker)
		_expect_speed(walker, walker.move_speed, "%s keeps its speed at the start" % walker.name)
	_player.apply_stat_bonus(&"move_speed", 0.5)
	var miniboss: Node = load("res://scenes/enemies/skeleton_warlord.tscn").instantiate()
	add_child(miniboss)
	_expect_speed(miniboss, miniboss.move_speed * 1.2 * 1.5, "mini-boss follows the full speed")
	miniboss.free()
	for walker in walkers:
		_expect_speed(walker, walker.move_speed * 1.5, "%s grows with the hero" % walker.name)
		walker.free()


func _check_reinforcements(spawner: Node) -> void:
	RunManager.elapsed = MINIBOSS_TIME
	await get_tree().process_frame
	await get_tree().process_frame
	var miniboss: Node3D = spawner.get_miniboss()
	_expect(miniboss != null, "mini-boss is there")
	miniboss.set_physics_process(false)
	spawner.set("_spawn_timer", 1000.0)
	var before: int = spawner.alive_count
	for i in FRAMES_UNTIL_CALL:
		await get_tree().physics_frame
	var called: int = spawner.alive_count - before
	_expect(called == spawner.REINFORCEMENT_COUNT, "%d enemies called" % called)


func _check_minibosses() -> void:
	for map in MapCatalog.new().definitions:
		var folder: String = map.enemy_directory
		var miniboss: EnemyDefinition = load("%s/%s.tres" % [folder, map.miniboss_id])
		var share := miniboss.move_speed / 6.0
		_expect(share >= MIN_MINIBOSS_SHARE and share < 1.0, "%s: %.2f" % [miniboss.id, share])


func _expect_speed(walker: Node, speed: float, message: String) -> void:
	var actual: float = walker.get_walk_speed()
	_expect(is_equal_approx(actual, speed), "%s: %.2f, not %.2f" % [message, actual, speed])


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
