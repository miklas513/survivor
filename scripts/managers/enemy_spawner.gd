extends Node3D

signal wave_changed(count: int)

const MINIBOSS_SPAWN_OFFSET := Vector3(0.0, 0.0, -10.0)
const BOSS_SPAWN_OFFSET := Vector3(0.0, 0.0, -12.0)
const FIRST_SPAWN_DELAY := 0.3
const ENDLESS_MINIBOSS_INTERVAL := 120.0
const REINFORCEMENT_INTERVAL := 8.0
const FIRST_REINFORCEMENT_DELAY := 4.0
const REINFORCEMENT_COUNT := 6
const REINFORCEMENT_RADIUS := 3.0
const REINFORCEMENT_EXTRA_ROOM := 24
const FALLBACK_DIFFICULTY_DOUBLING_SECONDS := 120.0
const ENTRY_GROUP := &"enemy_entries"
const ENTRY_SPREAD := 2.5

@export_dir var enemy_directory: String = "res://data/enemies"
@export var miniboss_id: StringName = &"skeleton_warlord"
@export var boss_id: StringName = &"forest_king"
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
var _until_endless_miniboss: float = ENDLESS_MINIBOSS_INTERVAL
var _until_reinforcements: float = FIRST_REINFORCEMENT_DELAY
var _wave_manager: Node = null
var _wave: WaveDefinition = null
var _boss: Node3D = null
var _miniboss: Node3D = null
var _definitions: Array[EnemyDefinition] = []
var _scene_cache: Dictionary = {}


func _ready() -> void:
	if skeleton_scene == null:
		skeleton_scene = load("res://scenes/enemies/skeleton.tscn")
	_definitions.assign(ResourceDirectory.load_of_type(enemy_directory, EnemyDefinition))
	_bind_wave_manager()
	if not RunManager.run_started.is_connected(_on_run_started):
		RunManager.run_started.connect(_on_run_started)


func _physics_process(delta: float) -> void:
	if not RunManager.run_active:
		return

	if _wave_manager == null:
		_bind_wave_manager()

	if _is_calm():
		return

	if RunManager.endless:
		_send_endless_miniboss(delta)

	if EnemyTargeting.is_alive(_miniboss):
		_send_reinforcements(delta)

	_spawn_timer -= delta
	if _spawn_timer > 0.0:
		return

	_spawn_timer = _current_interval()
	if alive_count >= _current_max_alive():
		return

	_spawn_enemy(_arrive_from(_random_ring_offset()))


func _is_calm() -> bool:
	if _wave_manager != null and _wave_manager.call("is_resting"):
		return true
	return EnemyTargeting.is_alive(_boss) and not (_wave != null and _wave.has_boss_escort)


func _arrive_from(usual_offset: Vector3) -> Vector3:
	var entries := get_tree().get_nodes_in_group(ENTRY_GROUP)
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if entries.is_empty() or player == null:
		return usual_offset
	var entry := entries.pick_random() as Node3D
	var aside := Vector3.RIGHT * randf_range(-ENTRY_SPREAD, ENTRY_SPREAD)
	var offset := entry.global_position + aside - player.global_position
	return Vector3(offset.x, 0.0, offset.z)


func _send_endless_miniboss(delta: float) -> void:
	_until_endless_miniboss -= delta
	if _until_endless_miniboss <= 0.0:
		_until_endless_miniboss = ENDLESS_MINIBOSS_INTERVAL
		_spawn_miniboss()


func _send_reinforcements(delta: float) -> void:
	_until_reinforcements -= delta
	if _until_reinforcements > 0.0:
		return
	_until_reinforcements = REINFORCEMENT_INTERVAL
	if alive_count >= _current_max_alive() + REINFORCEMENT_EXTRA_ROOM:
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return
	var center := _miniboss.global_position - player.global_position
	for i in REINFORCEMENT_COUNT:
		var angle := TAU * float(i) / float(REINFORCEMENT_COUNT)
		_spawn_enemy(center + Vector3(cos(angle), 0.0, sin(angle)) * REINFORCEMENT_RADIUS)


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
	_spawn_timer = minf(_spawn_timer, FIRST_SPAWN_DELAY)
	if wave.wave_kind == WaveDefinition.KIND_MINIBOSS:
		_spawn_miniboss()
	elif wave.wave_kind == WaveDefinition.KIND_BOSS:
		_clear_miniboss()
		_spawn_boss()


func _on_run_started() -> void:
	_boss = null
	_miniboss = null
	_until_endless_miniboss = ENDLESS_MINIBOSS_INTERVAL


func get_boss() -> Node3D:
	return _boss


func get_miniboss() -> Node3D:
	return _miniboss


func _spawn_miniboss() -> void:
	if EnemyTargeting.is_alive(_miniboss):
		return

	var definition := _find_definition(miniboss_id)
	if definition == null:
		push_error("EnemySpawner: %s has no mini-boss '%s'" % [enemy_directory, miniboss_id])
		return
	var scene := _scene_for_definition(definition)
	var miniboss := _spawn_near_player(scene, _arrive_from(MINIBOSS_SPAWN_OFFSET), definition)
	if miniboss == null:
		return
	miniboss.connect("died", _on_miniboss_died)
	_miniboss = miniboss
	_until_reinforcements = FIRST_REINFORCEMENT_DELAY
	GameLog.write("mini-boss spawned", {"id": miniboss_id})
	wave_changed.emit(alive_count)


func _spawn_near_player(
	scene: PackedScene, offset: Vector3, definition: EnemyDefinition = null
) -> Node3D:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null or scene == null:
		return null

	var free_offset := Obstacles.find_free_offset(get_world_3d(), player.global_position, offset)
	return _spawn_at(scene, player.global_position + free_offset, definition)


func _spawn_at(scene: PackedScene, place: Vector3, definition: EnemyDefinition = null) -> Node3D:
	var enemy := scene.instantiate() as Node3D
	if definition != null:
		enemy.set("definition", definition)
	enemy.position = place
	add_child(enemy)
	if enemy.has_method("setup"):
		enemy.call("setup", _current_difficulty())
	return enemy


func _on_miniboss_died() -> void:
	GameLog.write("mini-boss killed", {"id": miniboss_id})
	QuestManager.register_kill(miniboss_id)
	RunManager.register_kill()
	get_tree().call_group("boss_loot", "drop_from_miniboss")
	RunManager.grant_boss_reward()
	_miniboss = null
	wave_changed.emit(alive_count)


func _clear_miniboss() -> void:
	if _miniboss != null and is_instance_valid(_miniboss):
		_miniboss.queue_free()
	_miniboss = null


func _find_definition(id: StringName) -> EnemyDefinition:
	for definition in _definitions:
		if definition.id == id:
			return definition
	return null


func _spawn_boss() -> void:
	if EnemyTargeting.is_alive(_boss):
		return

	var scene := boss_scene
	if _wave != null and _wave.enemy_scene != null:
		scene = _wave.enemy_scene
	var boss := _spawn_near_player(scene, _arrive_from(BOSS_SPAWN_OFFSET))
	if boss == null:
		return
	if boss.has_method("strengthen"):
		boss.call("strengthen", RunManager.get_health_factor())
	boss.connect("boss_died", _on_boss_died)
	_boss = boss
	GameLog.write("boss spawned", {"id": boss_id})
	wave_changed.emit(alive_count)


func _on_boss_died() -> void:
	GameLog.write("boss killed", {"id": boss_id})
	QuestManager.register_kill(boss_id)
	QuestManager.register_boss_defeated(boss_id)
	get_tree().call_group("boss_loot", "drop_from_boss")
	_boss = null
	wave_changed.emit(alive_count)


func _current_interval() -> float:
	if _wave != null:
		return _wave.spawn_interval
	var ramp := clampf(RunManager.elapsed / RunManager.RUN_DURATION, 0.0, 1.0)
	return lerpf(initial_interval, min_interval, ramp)


func _current_max_alive() -> int:
	if _wave != null:
		return _wave.max_alive
	return max_alive


func _current_difficulty() -> float:
	if _wave != null:
		return _wave.difficulty * RunManager.get_health_factor()
	var growth := RunManager.elapsed / FALLBACK_DIFFICULTY_DOUBLING_SECONDS
	return (1.0 + growth) * RunManager.get_health_factor()


func get_definitions() -> Array[EnemyDefinition]:
	var result: Array[EnemyDefinition] = []
	result.assign(_definitions)
	return result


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


func get_spawn_weight(definition: EnemyDefinition) -> float:
	var weight := definition.spawn_weight
	if definition.is_elite and _wave != null and _wave.wave_kind == WaveDefinition.KIND_ELITE:
		weight *= elite_wave_weight_multiplier
	return weight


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


func _spawn_enemy(offset: Vector3) -> void:
	var definition := pick_definition_for_time(RunManager.elapsed)
	var scene := _scene_for_definition(definition) if definition != null else null
	var enemy_id := definition.id if scene != null else &""
	if scene == null:
		scene = _fallback_enemy_scene()

	var enemy := _spawn_near_player(scene, offset, definition)
	if enemy == null:
		return
	if enemy.has_signal("died"):
		enemy.connect("died", _on_enemy_died.bind(enemy_id))
	_set_alive_count(alive_count + 1)


func spawn_guard(place: Vector3, health_mult: float) -> Node3D:
	var definition := _toughest_common_definition()
	var guard := _spawn_at(_scene_for_definition(definition), place, definition)
	guard.call("setup", health_mult)
	guard.connect("died", _on_enemy_died.bind(definition.id))
	_set_alive_count(alive_count + 1)
	return guard


func dismiss(enemy: Node3D) -> void:
	enemy.queue_free()
	_set_alive_count(maxi(0, alive_count - 1))


func _toughest_common_definition() -> EnemyDefinition:
	var toughest: EnemyDefinition = null
	for definition in get_available_definitions():
		if definition.is_elite:
			continue
		if toughest == null or definition.max_health > toughest.max_health:
			toughest = definition
	return toughest


func _fallback_enemy_scene() -> PackedScene:
	if _wave != null and _wave.enemy_scene != null:
		return _wave.enemy_scene
	return skeleton_scene


func _random_ring_offset() -> Vector3:
	var angle := randf() * TAU
	var radius := randf_range(spawn_radius_min, spawn_radius_max)
	return Vector3(cos(angle), 0.0, sin(angle)) * radius


func _on_enemy_died(enemy_id: StringName) -> void:
	QuestManager.register_kill(enemy_id)
	RunManager.register_kill()
	_set_alive_count(maxi(0, alive_count - 1))


func _set_alive_count(value: int) -> void:
	alive_count = value
	wave_changed.emit(alive_count)
