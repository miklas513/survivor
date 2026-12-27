extends CharacterBody3D
## Top-down player: movement, dash, health and stat bonuses.

signal health_changed(current: float, maximum: float)
signal died
signal dash_state_changed(ready: bool)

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
var armor: float = 0.0

## Written by TouchControls every frame; Vector2 in screen space (down is positive).
var joystick_input: Vector2 = Vector2.ZERO

var _alive: bool = true
var _facing: Vector3 = Vector3(0.0, 0.0, -1.0)
var _dash_ready: bool = true
var _dashing: bool = false
var _dash_time_left: float = 0.0
var _dash_cooldown_left: float = 0.0
var _dash_direction: Vector3 = Vector3(0.0, 0.0, -1.0)
var _invulnerable_left: float = 0.0

@onready var _visuals: Array[Node3D] = [$Body, $Head, $Hat]


func _ready() -> void:
	health = max_health
	health_changed.emit(health, max_health)
	dash_state_changed.emit(_dash_ready)


func _physics_process(delta: float) -> void:
	if not _alive:
		return

	_invulnerable_left = maxf(0.0, _invulnerable_left - delta)

	if Input.is_action_just_pressed("dash"):
		try_dash()

	var move_input := _read_move_input()

	if _dashing:
		velocity = _dash_direction * dash_speed
		_dash_time_left -= delta
		if _dash_time_left <= 0.0:
			_dashing = false
			_dash_cooldown_left = dash_cooldown
	else:
		if _dash_cooldown_left > 0.0:
			_dash_cooldown_left -= delta
			if _dash_cooldown_left <= 0.0:
				_dash_ready = true
				dash_state_changed.emit(true)

		velocity = Vector3(move_input.x, 0.0, move_input.y) * move_speed
		if move_input.length_squared() > 0.0001:
			_facing = Vector3(move_input.x, 0.0, move_input.y).normalized()
		_rotate_visuals(delta)

	move_and_slide()


func try_dash() -> void:
	if not _alive or not _dash_ready or _dashing:
		return

	var move_input := _read_move_input()
	if move_input.length_squared() > 0.0001:
		_dash_direction = Vector3(move_input.x, 0.0, move_input.y).normalized()
	else:
		_dash_direction = _facing

	_dashing = true
	_dash_ready = false
	_dash_time_left = dash_duration
	dash_state_changed.emit(false)
	AudioManager.play_sfx(&"dash", -4.0, 0.06)


func take_damage(amount: float) -> void:
	if not _alive or _dashing or _invulnerable_left > 0.0:
		return

	_invulnerable_left = 0.5
	var reduction := clampf(armor, 0.0, 0.6)
	health = maxf(0.0, health - maxf(0.0, amount) * (1.0 - reduction))
	health_changed.emit(health, max_health)
	AudioManager.play_sfx(&"player_hit", -2.0, 0.04)

	if health <= 0.0:
		_die()


func heal(amount: float) -> void:
	if not _alive or amount <= 0.0:
		return
	health = minf(max_health, health + amount * healing_mult)
	health_changed.emit(health, max_health)


func apply_stat_bonus(stat: StringName, value: float) -> void:
	match stat:
		&"max_health":
			max_health += value
			health = minf(max_health, health + value)
			health_changed.emit(health, max_health)
		&"move_speed":
			move_speed *= 1.0 + value
		&"damage_mult":
			damage_mult += value
		&"attack_speed_mult":
			attack_speed_mult += value
		&"pickup_radius":
			pickup_radius_mult += value
		&"rare_drop":
			rare_drop_mult += value
		&"armor":
			armor = clampf(armor + value, 0.0, 0.6)


func is_alive() -> bool:
	return _alive


func _read_move_input() -> Vector2:
	# WASD (move_*) plus arrow keys / gamepad (built-in ui_*).
	var wasd := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var arrows := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var keyboard := (wasd + arrows).limit_length(1.0)
	var touch := joystick_input
	if touch.length() < 0.15:
		touch = Vector2.ZERO
	if keyboard.length_squared() >= touch.length_squared():
		return keyboard
	return touch


func _rotate_visuals(delta: float) -> void:
	if _facing.length_squared() < 0.0001:
		return
	var target_yaw := atan2(_facing.x, _facing.z)
	var weight := clampf(delta * 12.0, 0.0, 1.0)
	for part in _visuals:
		part.rotation.y = lerp_angle(part.rotation.y, target_yaw, weight)


func _die() -> void:
	_alive = false
	_dashing = false
	velocity = Vector3.ZERO
	died.emit()
	RunManager.end_run()
