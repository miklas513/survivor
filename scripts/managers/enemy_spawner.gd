extends Node3D
## Spawns enemies in a ring around the player using the active wave parameters.

signal wave_changed(count: int)

const ENEMY_DIR := "res://data/enemies"
const MINIBOSS_ID: StringName = &"skeleton_warlord"

@export var skeleton_scene: PackedScene
@export var boss_scene: PackedScene
@export var spawn_radius_min: float = 16.0
@export var spawn_radius_max: float = 24.0
@export var initial_interval: float = 2.0
@export var min_interval: float = 0.55
@export var max_alive: int = 60
@export var elite_wave_weight_multiplier: float = 3.0

var alive_count: int = 0

var _spawn_timer: float = 0.5
var _wave_manager: Node = null
var _wave: WaveDefinition = null
var _boss: Node3D = null
var _miniboss: Node3D = null
var _definitions: Array[EnemyDefinition] = []
var _scene_cache: Dictionary = {}


func _ready() -> void:
	if skeleton_scene == null:
		skeleton_scene = load("res://scenes/enemies/skeleton.tscn")
	_load_definitions()
	_bind_wave_manager()
	if not RunManager.run_started.is_connected(_on_run_started):
		RunManager.run_started.connect(_on_run_started)


func _physics_process(delta: float) -> void:
	if not RunManager.run_active:
		return

	if _wave_manager == null:
		_bind_wave_manager()

	if _boss_active():
		return

	_spawn_timer -= delta
	if _spawn_timer > 0.0:
		return

	_spawn_timer = _current_interval()
	if alive_count >= _current_max_alive():
		return

	_spawn_enemy()


func _bind_wave_manager() -> void:
	_wave_manager = get_tree().get_first_node_in_group("wave_manager")
	if _wave_manager == null:
		return

	var on_wave := Callable(self, "_on_wave_started")
	if not _wave_manager.is_connected("wave_started", on_wave):
		_wave_manager.connect("wave_started", on_wave)

	var wave := _wave_manager.get("current_wave") as WaveDefinition
	if wave != null:
		_on_wave_started(wave, int(_wave_manager.get("current_index")))


func _on_wave_started(wave: WaveDefinition, _index: int) -> void:
	_wave = wave
	_spawn_timer = minf(_spawn_timer, 0.3)
	if wave.wave_kind == &"miniboss":
		_spawn_miniboss()
	elif wave.wave_kind == &"boss":
		_clear_miniboss()
		_spawn_boss()


func _on_run_started() -> void:
	_boss = null
	_miniboss = null


func get_boss() -> Node3D:
	return _boss


func get_miniboss() -> Node3D:
	return _miniboss


func _boss_active() -> bool:
	if _boss == null or not is_instance_valid(_boss) or _boss.is_queued_for_deletion():
		return false
	if _boss.has_method("is_alive"):
		return bool(_boss.call("is_alive"))
	return true


func _miniboss_active() -> bool:
	if _miniboss == null or not is_instance_valid(_miniboss) or _miniboss.is_queued_for_deletion():
		return false
	if _miniboss.has_method("is_alive"):
		return bool(_miniboss.call("is_alive"))
	return true


func _spawn_miniboss() -> void:
	if _miniboss_active():
		return

	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return

	var definition := _definition_by_id(MINIBOSS_ID)
	var scene := _scene_for_definition(definition) if definition != null else null
	if scene == null:
		return

	var miniboss := scene.instantiate() as Node3D
	if miniboss == null:
		return

	add_child(miniboss)
	miniboss.global_position = player.global_position + Vector3(0.0, 0.0, -10.0)
	if miniboss.has_signal("died"):
		miniboss.connect("died", Callable(self, "_on_miniboss_died"))
	if miniboss.has_method("setup"):
		miniboss.call("setup", _current_difficulty())
	_miniboss = miniboss
	wave_changed.emit(alive_count)


func _on_miniboss_died() -> void:
	QuestManager.register_kill(MINIBOSS_ID)
	RunManager.register_kill()
	_miniboss = null
	wave_changed.emit(alive_count)


func _clear_miniboss() -> void:
	if _miniboss != null and is_instance_valid(_miniboss):
		_miniboss.queue_free()
	_miniboss = null


func _definition_by_id(id: StringName) -> EnemyDefinition:
	for definition in _definitions:
		if definition.id == id:
			return definition
	return null


func _spawn_boss() -> void:
	if _boss_active():
		return

	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return

	var scene := boss_scene
	if _wave != null and _wave.enemy_scene != null:
		scene = _wave.enemy_scene
	if scene == null:
		return

	var boss := scene.instantiate() as Node3D
	if boss == null:
		return

	add_child(boss)
	boss.global_position = player.global_position + Vector3(0.0, 0.0, -12.0)
	if boss.has_signal("boss_died"):
		boss.connect("boss_died", Callable(self, "_on_boss_died"))
	if boss.has_method("setup"):
		boss.call("setup", _current_difficulty())
	_boss = boss
	wave_changed.emit(alive_count)


func _on_boss_died() -> void:
	QuestManager.register_kill(&"forest_king")
	QuestManager.register_boss_defeated(&"forest_king")
	_boss = null
	wave_changed.emit(alive_count)


func _current_interval() -> float:
	if _wave != null:
		return _wave.spawn_interval
	var ramp := clampf(RunManager.elapsed / 600.0, 0.0, 1.0)
	return lerpf(initial_interval, min_interval, ramp)


func _current_max_alive() -> int:
	if _wave != null:
		return _wave.max_alive
	return max_alive


func _current_difficulty() -> float:
	if _wave != null:
		return _wave.difficulty
	return 1.0 + RunManager.elapsed / 120.0


func _current_definition() -> EnemyDefinition:
	if _definitions.is_empty():
		return null
	return pick_definition_for_time(RunManager.elapsed)


func get_definitions() -> Array[EnemyDefinition]:
	var result: Array[EnemyDefinition] = []
	result.assign(_definitions)
	return result


## Definitions whose unlock time has been reached, weighted by spawn_weight.
func get_available_definitions(seconds: float = -1.0) -> Array[EnemyDefinition]:
	var time: float = RunManager.elapsed if seconds < 0.0 else seconds
	var result: Array[EnemyDefinition] = []
	for definition in _definitions:
		if definition.spawn_weight <= 0.0 or definition.unlock_time > time:
			continue
		result.append(definition)
	return result


func pick_definition_for_time(seconds: float) -> EnemyDefinition:
	var available := get_available_definitions(seconds)
	if available.is_empty():
		return null

	var total := 0.0
	for definition in available:
		total += get_spawn_weight(definition)
	if total <= 0.0:
		return available[0]

	var roll := randf() * total
	for definition in available:
		roll -= get_spawn_weight(definition)
		if roll <= 0.0:
			return definition
	return available[available.size() - 1]


## Effective weight; elites become more common during elite waves.
func get_spawn_weight(definition: EnemyDefinition) -> float:
	var weight := definition.spawn_weight
	if definition.is_elite and _wave != null and _wave.wave_kind == &"elite":
		weight *= elite_wave_weight_multiplier
	return weight


func _load_definitions() -> void:
	_definitions.clear()
	# list_directory() also works in exported builds, where .tres files are remapped.
	var files := ResourceLoader.list_directory(ENEMY_DIR)
	files.sort()
	for file in files:
		if not file.ends_with(".tres"):
			continue
		var resource := load(ENEMY_DIR.path_join(file))
		if resource is EnemyDefinition:
			_definitions.append(resource)


func _scene_for_definition(definition: EnemyDefinition) -> PackedScene:
	var cached: Variant = _scene_cache.get(definition.id)
	if cached is PackedScene:
		return cached
	if definition.scene_path.is_empty():
		return null

	var scene := load(definition.scene_path) as PackedScene
	if scene != null:
		_scene_cache[definition.id] = scene
	return scene


func _spawn_enemy() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var definition := _current_definition()
	var scene := _scene_for_definition(definition) if definition != null else null
	var enemy_id := definition.id if scene != null else &""
	if scene == null and _wave != null:
		scene = _wave.enemy_scene
	if scene == null:
		scene = skeleton_scene
	if player == null or scene == null:
		return

	var angle := randf() * TAU
	var radius := randf_range(spawn_radius_min, spawn_radius_max)
	var enemy := scene.instantiate() as Node3D
	if enemy == null:
		return

	add_child(enemy)
	enemy.global_position = player.global_position + Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)

	if enemy.has_signal("died"):
		enemy.connect("died", Callable(self, "_on_enemy_died").bind(enemy_id))
	if enemy.has_method("setup"):
		enemy.call("setup", _current_difficulty())

	_set_alive_count(alive_count + 1)


func _on_enemy_died(enemy_id: StringName) -> void:
	QuestManager.register_kill(enemy_id)
	RunManager.register_kill()
	_set_alive_count(maxi(0, alive_count - 1))


func _set_alive_count(value: int) -> void:
	alive_count = value
	wave_changed.emit(alive_count)
