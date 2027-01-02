extends CharacterBody3D

signal health_changed(current: float, maximum: float)
signal died
signal struck
signal revived
signal dash_state_changed(ready: bool)

const MAX_ARMOR := 0.6
const HIT_INVULNERABILITY := 0.5
const JOYSTICK_DEADZONE := 0.15
const MIN_DIRECTION_LENGTH_SQUARED := 0.0001
const TURN_SPEED := 12.0
const REGENERATION_INTERVAL := 1.0
const FIRM_GROUND_ACCELERATION := INF
const REVIVAL_INVULNERABILITY := 1.5

@export var move_speed: float = 6.0
@export var max_health: float = 100.0

@export_group("Dash")
@export var dash_speed: float = 18.0
@export var dash_duration: float = 0.15
@export var dash_cooldown: float = 1.2

var health: float = 100.0
var damage_mult: float = 1.0
var attack_speed_mult: float = 1.0
var pickup_radius_mult: float = 1.0
var rare_drop_mult: float = 1.0
var healing_mult: float = 1.0
var critical_chance: float = 0.0
var critical_damage_mult: float = 1.0
var poison_mult: float = 1.0
var armor: float = 0.0
var area_mult: float = 1.0
var health_regen: float = 0.0
var kill_heal: float = 0.0
var revival_health: float = 0.0

var joystick_input: Vector2 = Vector2.ZERO
var wind: Vector3 = Vector3.ZERO

var _alive: bool = true
var _facing: Vector3 = Vector3(0.0, 0.0, -1.0)
var _dash_ready: bool = true
var _dashing: bool = false
var _dash_time_left: float = 0.0
var _dash_cooldown_left: float = 0.0
var _dash_direction: Vector3 = Vector3(0.0, 0.0, -1.0)
var _invulnerable_left: float = 0.0
var _slow_factor: float = 1.0
var _slow_left: float = 0.0
var _acceleration: float = FIRM_GROUND_ACCELERATION
var _glide_left: float = 0.0
var _speed_growth: float = 1.0
var _start_speed_growth: float = 1.0
var _regeneration_left: float = REGENERATION_INTERVAL
var _own_weapon: StringName = &""

@onready var _body: CreatureBody = $Body


func _ready() -> void:
	health = max_health
	health_changed.emit(health, max_health)
	dash_state_changed.emit(_dash_ready)


func _physics_process(delta: float) -> void:
	if not _alive:
		return

	_invulnerable_left = maxf(0.0, _invulnerable_left - delta)

	_regenerate(delta)
	_recover_from_slow(delta)
	_regain_grip(delta)

	if Input.is_action_just_pressed("dash"):
		try_dash()

	if _dashing:
		_continue_dash(delta)
	else:
		_recharge_dash(delta)
		_walk(delta)

	_body.show_dash(_dashing)
	move_and_slide()
	if _dashing:
		Breakable.smash_touched_by(self)


func _regenerate(delta: float) -> void:
	_regeneration_left -= delta
	if _regeneration_left > 0.0:
		return
	_regeneration_left += REGENERATION_INTERVAL
	if health < max_health:
		heal(health_regen * REGENERATION_INTERVAL)


func _recover_from_slow(delta: float) -> void:
	_slow_left -= delta
	if _slow_left <= 0.0:
		_slow_factor = 1.0


func slow_down(factor: float, duration: float) -> void:
	_slow_factor = factor
	_slow_left = duration


func _regain_grip(delta: float) -> void:
	_glide_left -= delta
	if _glide_left <= 0.0:
		_acceleration = FIRM_GROUND_ACCELERATION


func glide(acceleration: float, duration: float) -> void:
	_acceleration = acceleration
	_glide_left = duration


func _continue_dash(delta: float) -> void:
	velocity = _dash_direction * dash_speed
	_dash_time_left -= delta
	if _dash_time_left <= 0.0:
		_dashing = false
		_dash_cooldown_left = dash_cooldown


func _recharge_dash(delta: float) -> void:
	if _dash_cooldown_left <= 0.0:
		return
	_dash_cooldown_left -= delta
	if _dash_cooldown_left <= 0.0:
		_dash_ready = true
		dash_state_changed.emit(true)


func _walk(delta: float) -> void:
	var direction := _read_move_direction()
	var wanted := direction * move_speed * _slow_factor + wind
	velocity = velocity.move_toward(wanted, _acceleration * delta)
	if direction.length_squared() > MIN_DIRECTION_LENGTH_SQUARED:
		_facing = direction.normalized()
		_body.walk(move_speed * _slow_factor * delta)
	else:
		_body.stand_still(delta)
	_turn_body(delta)


func try_dash() -> void:
	if not _alive or not _dash_ready or _dashing:
		return

	var direction := _read_move_direction()
	if direction.length_squared() > MIN_DIRECTION_LENGTH_SQUARED:
		_dash_direction = direction.normalized()
	else:
		_dash_direction = _facing

	_dashing = true
	_dash_ready = false
	_dash_time_left = dash_duration
	dash_state_changed.emit(false)
	AudioManager.play_sfx(&"dash", -4.0, 0.06)


func get_speed_growth() -> float:
	return _speed_growth


func get_run_speed_growth() -> float:
	return _speed_growth / _start_speed_growth


func remember_start_speed() -> void:
	_start_speed_growth = _speed_growth


func get_dash_charge() -> float:
	if _dash_ready:
		return 1.0
	if _dashing:
		return 0.0
	return clampf(1.0 - _dash_cooldown_left / dash_cooldown, 0.0, 1.0)


func take_damage(amount: float) -> void:
	if not _alive or _dashing or _invulnerable_left > 0.0:
		return

	_invulnerable_left = HIT_INVULNERABILITY
	var reduction := clampf(armor, 0.0, MAX_ARMOR)
	AudioManager.play_sfx(&"player_hit", -2.0, 0.04)
	_lose_health(maxf(0.0, amount) * (1.0 - reduction) * RunManager.get_damage_factor())
	if _alive:
		struck.emit()


func suffer(amount: float) -> void:
	if _alive and not _dashing:
		_lose_health(amount)


func _lose_health(amount: float) -> void:
	health = maxf(0.0, health - amount)
	if health <= 0.0 and revival_health > 0.0:
		_revive()
	health_changed.emit(health, max_health)
	if health <= 0.0:
		_die()


func _revive() -> void:
	health = minf(max_health, revival_health)
	revival_health = 0.0
	_invulnerable_left = REVIVAL_INVULNERABILITY
	revived.emit()


func heal(amount: float) -> void:
	if not _alive or amount <= 0.0:
		return
	health = minf(max_health, health + amount * healing_mult)
	health_changed.emit(health, max_health)


func on_enemy_killed(_place: Vector3) -> void:
	heal(kill_heal)


func show_model(model: Mesh, own_weapon: StringName = &"") -> void:
	_body.mesh = model
	_own_weapon = own_weapon


func show_attack(weapon: StringName) -> void:
	if weapon == _own_weapon:
		_body.swing()


func apply_stat_bonus(stat: StringName, value: float) -> void:
	match stat:
		&"max_health":
			max_health += value
			health = minf(max_health, health + value)
			health_changed.emit(health, max_health)
		&"move_speed":
			move_speed *= 1.0 + value
			_speed_growth *= 1.0 + value
		&"damage_mult":
			damage_mult += value
		&"attack_speed_mult":
			attack_speed_mult += value
		&"pickup_radius":
			pickup_radius_mult += value
		&"rare_drop":
			rare_drop_mult += value
		&"critical_chance":
			critical_chance += value
		&"critical_damage_mult":
			critical_damage_mult += value
		&"area_mult":
			area_mult += value
		&"health_regen":
			health_regen += value
		&"kill_heal":
			kill_heal += value
		&"dash_recharge":
			dash_cooldown *= 1.0 - value
		&"armor":
			armor = clampf(armor + value, 0.0, MAX_ARMOR)


func is_alive() -> bool:
	return _alive


func _read_move_direction() -> Vector3:
	var wasd := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var arrows_or_gamepad := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var buttons := (wasd + arrows_or_gamepad).limit_length(1.0)
	var touch := joystick_input
	if touch.length() < JOYSTICK_DEADZONE:
		touch = Vector2.ZERO
	var strongest := buttons if buttons.length_squared() >= touch.length_squared() else touch
	return Vector3(strongest.x, 0.0, strongest.y)


func _turn_body(delta: float) -> void:
	var target_yaw := atan2(_facing.x, _facing.z)
	var weight := clampf(delta * TURN_SPEED, 0.0, 1.0)
	_body.rotation.y = lerp_angle(_body.rotation.y, target_yaw, weight)


func _die() -> void:
	_alive = false
	_dashing = false
	velocity = Vector3.ZERO
	died.emit()
	RunManager.end_run()
