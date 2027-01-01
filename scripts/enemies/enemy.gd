extends CharacterBody3D

signal died
signal health_changed(current: float, maximum: float)

const XP_CRYSTAL_SCENE: PackedScene = preload("res://scenes/enemies/xp_crystal.tscn")
const HEALTH_ORB_SCENE: PackedScene = preload("res://scenes/enemies/health_orb.tscn")
const RARE_XP_MULTIPLIER: int = 3
const WORLD_LAYER := 1
const MIN_DIFFICULTY := 0.1
const MIN_CONTACT_INTERVAL := 0.1
const MAX_DAMAGE_REDUCTION := 0.9
const MIN_DIRECTION_LENGTH_SQUARED := 0.0001
const CONTACT_RANGE := 1.1
const SIEGE_RANGE := 0.9
const TURN_SPEED := 8.0
const SEPARATION_INTERVAL := 0.2
const SEPARATION_DISTANCE := 0.9
const MIN_SEPARATION_DISTANCE := 0.001
const SEPARATION_STRENGTH := 0.8
const FLASH_DURATION := 0.08
const HEALTH_BAR_MATERIAL: Material = preload("res://assets/materials/health_bar.tres")
const HEALTH_SHARE_PARAMETER := &"share"
const HEALTH_ORB_OFFSET := Vector3(0.6, 0.0, 0.0)
const PICKUP_SPAWN_HEIGHT := 0.55
const SLOW_PER_CHILL := 0.1

@export var definition: EnemyDefinition
@export var max_health: float = 30.0
@export var move_speed: float = 3.2
@export var contact_damage: float = 8.0
@export var contact_interval: float = 0.8
@export var xp_value: int = 1
@export var display_name: String = ""
@export var rare_drop_chance: float = 0.02
@export var health_drop_chance: float = 0.0

var health: float = 30.0
var dead: bool = false
var damage_reduction: float = 0.0

var _player: Node3D = null
var _contact_cooldown: float = 0.0
var _separation_timer: float = 0.0
var _separation: Vector3 = Vector3.ZERO
var _flash_time: float = 0.0
var _slow_factor: float = 1.0
var _slow_left: float = 0.0
var _burn := DamageOverTime.new()
var _poison := DamageOverTime.new()
var _chill: Chill = null
var _weak_spot := WeakSpot.new()
var _steering := ObstacleSteering.new()
var _choice := TargetChoice.new()

@onready var _body: CreatureBody = $Body
@onready var _health_bar: Node3D = $HealthBar
@onready var _health_mark: MeshInstance3D = $HealthBar/Bar


func _ready() -> void:
	_chill = Chill.new(SLOW_PER_CHILL, not is_in_group("miniboss"))
	_apply_definition()
	health = max_health
	_player = get_tree().get_first_node_in_group("player") as Node3D

	_health_mark.material_override = HEALTH_BAR_MATERIAL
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
	health_drop_chance = definition.health_drop_chance
	if definition.behavior == EnemyDefinition.BEHAVIOR_FLYER:
		_fly_over_world_geometry()


func _fly_over_world_geometry() -> void:
	set_collision_mask_value(WORLD_LAYER, false)


func is_alive() -> bool:
	return not dead and health > 0.0


func apply_burn(dps: float, duration: float) -> void:
	_burn.apply(dps, duration)


func apply_poison(dps: float, duration: float) -> void:
	_poison.apply(dps, duration)


func apply_chill(stacks: int) -> void:
	_chill.apply(stacks)


func slow_down(factor: float, duration: float) -> void:
	if get_collision_mask_value(WORLD_LAYER):
		_slow_factor = factor
		_slow_left = duration


func _recover_from_slow(delta: float) -> void:
	_slow_left -= delta
	if _slow_left <= 0.0:
		_slow_factor = 1.0


func expose(bonus: float, duration: float) -> void:
	_weak_spot.expose(bonus, duration)


func _physics_process(delta: float) -> void:
	if dead:
		return

	_recover_from_slow(delta)
	_contact_cooldown = maxf(0.0, _contact_cooldown - delta)
	_update_flash(delta)
	_suffer_damage_over_time(delta)
	_chill.tick(delta)
	_weak_spot.tick(delta)
	_body.show_frost(_chill.get_strength())
	if dead or _chill.is_frozen():
		return

	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
		if _player == null:
			return

	var target := _choice.choose(self, _player, delta)
	var to_target := TargetChoice.get_offset(self, target)
	_update_separation(delta)
	if target is DefenceTarget and to_target.length() <= SIEGE_RANGE:
		_stand_facing(to_target, delta)
	else:
		_move_along(_steering_towards(to_target), delta)
	_try_contact(target, to_target.length())


func _update_separation(delta: float) -> void:
	_separation_timer -= delta
	if _separation_timer <= 0.0:
		_separation_timer = SEPARATION_INTERVAL
		_separation = _compute_separation()


func _steering_towards(to_target: Vector3) -> Vector3:
	var direction := Vector3.ZERO
	if to_target.length_squared() > MIN_DIRECTION_LENGTH_SQUARED:
		direction = to_target.normalized()

	var steering := direction + _separation * SEPARATION_STRENGTH
	if steering.length_squared() > MIN_DIRECTION_LENGTH_SQUARED:
		return steering.normalized()
	return steering


func _move_along(steering: Vector3, delta: float) -> void:
	velocity = _steering.steer(self, steering, delta) * get_walk_speed()
	move_and_slide()
	_body.walk(get_walk_speed() * delta)
	_turn_towards(steering, delta)


func _stand_facing(direction: Vector3, delta: float) -> void:
	velocity = Vector3.ZERO
	_body.stand_still(delta)
	_turn_towards(direction, delta)


func _turn_towards(direction: Vector3, delta: float) -> void:
	if direction.length_squared() > MIN_DIRECTION_LENGTH_SQUARED:
		var target_yaw := atan2(direction.x, direction.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, clampf(delta * TURN_SPEED, 0.0, 1.0))


func get_walk_speed() -> float:
	return move_speed * _hero_pace() * _chill.get_speed_factor() * _slow_factor


func _hero_pace() -> float:
	if is_in_group("miniboss"):
		return HeroPace.get_full_growth(_player)
	return HeroPace.get_run_growth(_player)


func _try_contact(target: Node3D, distance_before_move: float) -> void:
	if distance_before_move >= CONTACT_RANGE or _contact_cooldown > 0.0:
		return
	if target.has_method("take_damage"):
		target.call("take_damage", contact_damage)
		_contact_cooldown = contact_interval


func take_damage(amount: float) -> void:
	if dead:
		return
	_lose_health(amount)
	if not dead:
		get_tree().call_group("hit_listeners", "on_enemy_hit", self)


func _lose_health(amount: float) -> void:
	var damage_factor := _chill.get_damage_factor() * _weak_spot.get_damage_factor()
	health -= maxf(0.0, amount) * (1.0 - damage_reduction) * damage_factor
	_flash_time = FLASH_DURATION
	_body.start_flash()

	if health <= 0.0:
		_die()
	else:
		_update_health_bar()
		health_changed.emit(health, max_health)
		AudioManager.play_sfx(&"enemy_hit", -7.0, 0.08)


func _compute_separation() -> Vector3:
	var repel := Vector3.ZERO
	var here := global_position
	for other_position in EnemyCrowd.get_positions(get_tree()):
		var offset := here - other_position
		offset.y = 0.0
		var distance := offset.length()
		if distance > MIN_SEPARATION_DISTANCE and distance < SEPARATION_DISTANCE:
			var closeness := (SEPARATION_DISTANCE - distance) / SEPARATION_DISTANCE
			repel += offset.normalized() * closeness
	return repel


func _update_flash(delta: float) -> void:
	if not _body.is_flashing():
		return
	_flash_time -= delta
	if _flash_time <= 0.0:
		_body.stop_flash()
	else:
		_body.fade_flash(_flash_time / FLASH_DURATION)


func _suffer_damage_over_time(delta: float) -> void:
	var damage := _burn.tick(delta) + _poison.tick(delta)
	if damage > 0.0:
		_lose_health(damage)


func _update_health_bar() -> void:
	if not is_instance_valid(_health_bar):
		return
	var ratio := clampf(health / maxf(1.0, max_health), 0.0, 1.0)
	_health_bar.visible = ratio < 1.0
	_health_mark.set_instance_shader_parameter(HEALTH_SHARE_PARAMETER, ratio)


func _die() -> void:
	dead = true
	velocity = Vector3.ZERO
	if is_in_group("miniboss"):
		AudioManager.play_sfx(&"boss_die", -2.0)
	else:
		AudioManager.play_sfx(&"enemy_die", -5.0, 0.08)
	_spawn_crystal()
	if randf() < health_drop_chance:
		_drop(HEALTH_ORB_SCENE, HEALTH_ORB_OFFSET)
	_drop_material()
	died.emit()
	get_tree().call_group("kill_listeners", "on_enemy_killed", global_position)
	queue_free()


func _drop(scene: PackedScene, offset: Vector3) -> Node3D:
	var pickup := scene.instantiate() as Node3D
	get_parent().add_child(pickup)
	var ground := Vector3(global_position.x, PICKUP_SPAWN_HEIGHT, global_position.z)
	pickup.global_position = ground + offset
	return pickup


func _drop_material() -> void:
	if definition == null or definition.dropped_material == null:
		return
	if randf() < definition.material_drop_chance:
		MaterialPickup.drop(self, definition.dropped_material, 1)


func _spawn_crystal() -> void:
	var crystal := _drop(XP_CRYSTAL_SCENE, Vector3.ZERO)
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
