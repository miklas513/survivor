extends CharacterBody3D

signal died
signal health_changed(current: float, maximum: float)

const XP_CRYSTAL_SCENE: PackedScene = preload("res://scenes/enemies/xp_crystal.tscn")
const RARE_XP_MULTIPLIER: int = 3
const WORLD_LAYER := 1
const MIN_DIFFICULTY := 0.1
const MIN_CONTACT_INTERVAL := 0.1
const MAX_DAMAGE_REDUCTION := 0.9
const MIN_DIRECTION_LENGTH_SQUARED := 0.0001
const CONTACT_RANGE := 1.1
const TURN_SPEED := 8.0
const SEPARATION_INTERVAL := 0.2
const SEPARATION_DISTANCE := 0.9
const MIN_SEPARATION_DISTANCE := 0.001
const SEPARATION_STRENGTH := 0.8
const FLASH_DURATION := 0.08
const BURN_TICK_INTERVAL := 0.5
const MIN_HEALTH_BAR_SCALE := 0.001
const CRYSTAL_SPAWN_HEIGHT := 0.55

@export var definition: EnemyDefinition
@export var max_health: float = 30.0
@export var move_speed: float = 3.2
@export var contact_damage: float = 8.0
@export var contact_interval: float = 0.8
@export var xp_value: int = 1
@export var display_name: String = ""
@export var rare_drop_chance: float = 0.02

var health: float = 30.0
var dead: bool = false
var damage_reduction: float = 0.0

var _player: Node3D = null
var _contact_cooldown: float = 0.0
var _separation_timer: float = 0.0
var _separation: Vector3 = Vector3.ZERO
var _flash_time: float = 0.0
var _flashing: bool = false
var _body_material: StandardMaterial3D = null
var _base_color: Color = Color(0.85, 0.83, 0.76)
var _burn_dps: float = 0.0
var _burn_time_left: float = 0.0
var _burn_tick: float = 0.0

@onready var _body: MeshInstance3D = $Body
@onready var _health_bar: Node3D = $HealthBar


func _ready() -> void:
	_apply_definition()
	health = max_health
	_player = get_tree().get_first_node_in_group("player") as Node3D

	var material := _body.get_active_material(0)
	if material is StandardMaterial3D:
		var duplicated := material.duplicate() as StandardMaterial3D
		if duplicated != null:
			_body_material = duplicated
			_base_color = duplicated.albedo_color
			_body.material_override = duplicated

	_update_health_bar()
	health_changed.emit(health, max_health)


func setup(difficulty: float) -> void:
	max_health *= maxf(MIN_DIFFICULTY, difficulty)
	health = max_health
	if is_node_ready():
		_update_health_bar()
		health_changed.emit(health, max_health)


func _apply_definition() -> void:
	if definition == null:
		return

	max_health = definition.max_health
	move_speed = definition.move_speed
	contact_damage = definition.contact_damage
	contact_interval = maxf(MIN_CONTACT_INTERVAL, definition.contact_interval)
	xp_value = definition.xp_value
	if display_name.is_empty():
		display_name = definition.display_name
	damage_reduction = clampf(definition.damage_reduction, 0.0, MAX_DAMAGE_REDUCTION)
	if definition.behavior == EnemyDefinition.BEHAVIOR_FLYER:
		_fly_over_world_geometry()


func _fly_over_world_geometry() -> void:
	set_collision_mask_value(WORLD_LAYER, false)


func is_alive() -> bool:
	return not dead and health > 0.0


func apply_burn(dps: float, duration: float) -> void:
	if dead or dps <= 0.0 or duration <= 0.0:
		return
	_burn_dps = maxf(_burn_dps, dps)
	_burn_time_left = maxf(_burn_time_left, duration)


func _physics_process(delta: float) -> void:
	if dead:
		return

	_contact_cooldown = maxf(0.0, _contact_cooldown - delta)
	_update_flash(delta)
	_update_burn(delta)
	if dead:
		return

	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
		if _player == null:
			return

	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	_update_separation(delta)
	_move_along(_steering_towards(to_player), delta)
	_try_contact(to_player.length())


func _update_separation(delta: float) -> void:
	_separation_timer -= delta
	if _separation_timer <= 0.0:
		_separation_timer = SEPARATION_INTERVAL
		_separation = _compute_separation()


func _steering_towards(to_player: Vector3) -> Vector3:
	var direction := Vector3.ZERO
	if to_player.length_squared() > MIN_DIRECTION_LENGTH_SQUARED:
		direction = to_player.normalized()

	var steering := direction + _separation * SEPARATION_STRENGTH
	if steering.length_squared() > MIN_DIRECTION_LENGTH_SQUARED:
		return steering.normalized()
	return steering


func _move_along(steering: Vector3, delta: float) -> void:
	velocity = steering * move_speed
	move_and_slide()
	if steering.length_squared() > MIN_DIRECTION_LENGTH_SQUARED:
		var target_yaw := atan2(steering.x, steering.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, clampf(delta * TURN_SPEED, 0.0, 1.0))


func _try_contact(distance_before_move: float) -> void:
	if distance_before_move >= CONTACT_RANGE or _contact_cooldown > 0.0:
		return
	if _player.has_method("take_damage"):
		_player.call("take_damage", contact_damage)
		_contact_cooldown = contact_interval


func take_damage(amount: float) -> void:
	if dead:
		return

	health -= maxf(0.0, amount) * (1.0 - damage_reduction)
	_flash_time = FLASH_DURATION
	_flashing = true
	if _body_material != null:
		_body_material.albedo_color = Color.WHITE

	if health <= 0.0:
		_die()
	else:
		_update_health_bar()
		health_changed.emit(health, max_health)
		AudioManager.play_sfx(&"enemy_hit", -7.0, 0.08)


func _compute_separation() -> Vector3:
	var repel := Vector3.ZERO
	for other in get_tree().get_nodes_in_group("enemies"):
		if other == self or not is_instance_valid(other):
			continue
		var offset := global_position - (other as Node3D).global_position
		offset.y = 0.0
		var distance := offset.length()
		if distance > MIN_SEPARATION_DISTANCE and distance < SEPARATION_DISTANCE:
			var closeness := (SEPARATION_DISTANCE - distance) / SEPARATION_DISTANCE
			repel += offset.normalized() * closeness
	return repel


func _update_flash(delta: float) -> void:
	if not _flashing:
		return
	_flash_time -= delta
	if _flash_time <= 0.0:
		_flashing = false
		if _body_material != null:
			_body_material.albedo_color = _base_color


func _update_burn(delta: float) -> void:
	if _burn_time_left <= 0.0:
		_burn_dps = 0.0
		_burn_tick = 0.0
		return

	_burn_time_left -= delta
	_burn_tick -= delta
	if _burn_tick <= 0.0:
		_burn_tick = BURN_TICK_INTERVAL
		take_damage(_burn_dps * BURN_TICK_INTERVAL)


func _update_health_bar() -> void:
	if not is_instance_valid(_health_bar):
		return
	var ratio := clampf(health / maxf(1.0, max_health), 0.0, 1.0)
	_health_bar.scale.x = maxf(ratio, MIN_HEALTH_BAR_SCALE)


func _die() -> void:
	dead = true
	velocity = Vector3.ZERO
	if is_in_group("miniboss"):
		AudioManager.play_sfx(&"boss_die", -2.0)
	else:
		AudioManager.play_sfx(&"enemy_die", -5.0, 0.08)
	_spawn_crystal()
	died.emit()
	queue_free()


func _spawn_crystal() -> void:
	var parent := get_parent()
	if parent == null:
		return
	var crystal := XP_CRYSTAL_SCENE.instantiate() as Node3D
	if crystal == null:
		return
	parent.add_child(crystal)
	crystal.global_position = Vector3(global_position.x, CRYSTAL_SPAWN_HEIGHT, global_position.z)
	if randf() < _rare_drop_chance():
		crystal.set("value", xp_value * RARE_XP_MULTIPLIER)
		crystal.call("make_rare")
	else:
		crystal.set("value", xp_value)


func _rare_drop_chance() -> float:
	var bonus := 0.0
	if is_instance_valid(_player):
		var mult: Variant = _player.get("rare_drop_mult")
		if mult is float:
			bonus = mult - 1.0
	return clampf(rare_drop_chance + bonus, 0.0, 1.0)
