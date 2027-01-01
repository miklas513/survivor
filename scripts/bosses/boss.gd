extends CharacterBody3D

signal health_changed(current: float, maximum: float)
signal attack_telegraphed(kind: StringName, delay: float)
signal attack_started(kind: StringName)
signal boss_died

enum State { CHASE, TELEGRAPH, CHARGE, RECOVERY }

const ATTACK_SPIKES := &"spikes"
const ATTACK_CHARGE := &"charge"
const ATTACK_SUMMON := &"summon"
const ATTACK_RAGE := &"rage"
const ATTACK_SHARDS := &"shards"
const ATTACK_NOVA := &"nova"
const ATTACK_RAIN := &"rain"
const ATTACKS: Array[StringName] = [
	ATTACK_SPIKES,
	ATTACK_CHARGE,
	ATTACK_SUMMON,
	ATTACK_RAGE,
	ATTACK_SHARDS,
	ATTACK_NOVA,
	ATTACK_RAIN,
]

const MIN_DIRECTION_LENGTH_SQUARED := 0.0001
const CONTACT_RANGE := 2.0
const CHARGE_HIT_RANGE := 1.8
const SIEGE_RANGE := 1.2
const CHASE_TURN_SPEED := 5.0
const TELEGRAPH_TURN_SPEED := 4.0
const RECOVERY_DURATION := 0.55
const FLASH_DURATION := 0.08
const SLOW_PER_CHILL := 0.04

const SPIKE_RING_RADIUS := 2.4
const SHARD_SPACING := 1.2
const SHARD_HALF_WIDTH := 0.9
const NOVA_RINGS: Array[float] = [0.45, 0.9]
const NOVA_SPIKES_PER_RING := 14
const SUMMON_RING_RADIUS := 2.6
const SUMMON_DIFFICULTY := 2.5

const RAGE_ATTACK_INTERVAL_MULT := 0.55
const RAGE_MOVE_SPEED_MULT := 1.4
const RAGE_CONTACT_DAMAGE_MULT := 1.25
const RAGE_CHARGE_SPEED_MULT := 1.15

const SPIKE_MARKER_COLOR := Color(1.0, 0.16, 0.1, 0.35)
const CHARGE_MARKER_COLOR := Color(1.0, 0.25, 0.05, 0.32)
const SUMMON_MARKER_RADIUS := 2.4
const RAGE_MARKER_COLOR := Color(1.0, 0.35, 0.05, 0.4)
const RAGE_MARKER_RADIUS := 2.8
const RAGE_AURA_RADIUS := 2.2

@export var display_name: String = "Der Waldkönig"
@export var max_health: float = 4000.0
@export var move_speed: float = 3.25
@export var contact_damage: float = 25.0
@export var contact_interval: float = 1.0
@export var damage_reduction: float = 0.15
@export var auto_attack: bool = true
@export var attack_interval: float = 3.2
@export var attack_rotation: Array[StringName] = [ATTACK_SPIKES, ATTACK_CHARGE, ATTACK_SUMMON]

@export_group("Ground Spikes")
@export var spike_count: int = 4
@export var spike_radius: float = 1.35
@export var spike_damage: float = 27.5
@export var spike_telegraph: float = 0.9

@export_group("Summon")
@export var summoned_scene: PackedScene
@export var summoned_id: StringName = &"skeleton"
@export var summon_count: int = 3
@export var summon_telegraph: float = 0.75

@export_group("Shards")
@export var shard_count: int = 8
@export var shard_length: float = 11.0
@export var shard_damage: float = 25.0
@export var shard_telegraph: float = 1.0

@export_group("Nova")
@export var nova_radius: float = 5.5
@export var nova_damage: float = 32.0
@export var nova_telegraph: float = 1.25

@export_group("Rain")
@export var rain_count: int = 12
@export var rain_spread: float = 7.0
@export var rain_telegraph: float = 1.1

@export_group("Charge")
@export var charge_telegraph: float = 0.85
@export var charge_speed: float = 13.0
@export var charge_duration: float = 0.45
@export var charge_damage: float = 30.0

@export_group("Rage")
@export var rage_threshold: float = 0.5
@export var rage_telegraph: float = 0.8

var health: float = 4000.0
var _dead: bool = false
var _enraged: bool = false
var _rage_pending: bool = false
var _state: State = State.CHASE
var _state_timer: float = 0.0
var _attack_kind: StringName = &""
var _attack_cycle: int = 0
var _attack_cooldown: float = 2.0
var _contact_cooldown: float = 0.0
var _charge_direction: Vector3 = Vector3.ZERO
var _charge_victims: Array[Node3D] = []
var _strike_positions: Array[Vector3] = []
var _shard_directions: Array[Vector3] = []
var _player: Node3D = null
var _target: Node3D = null
var _flash_time: float = 0.0
var _burn := DamageOverTime.new()
var _poison := DamageOverTime.new()
var _chill := Chill.new(SLOW_PER_CHILL, false)
var _weak_spot := WeakSpot.new()
var _steering := ObstacleSteering.new()
var _choice := TargetChoice.new()

@onready var _body: CreatureBody = $Body
@onready var _telegraphs: Node3D = $Telegraphs


func _ready() -> void:
	_telegraphs.top_level = true
	health = max_health
	_player = get_tree().get_first_node_in_group("player") as Node3D
	_target = _player

	health_changed.emit(health, max_health)


func setup(_difficulty: float) -> void:
	health = max_health
	if is_node_ready():
		health_changed.emit(health, max_health)


func strengthen(factor: float) -> void:
	max_health *= factor
	setup(factor)


func is_alive() -> bool:
	return not _dead and health > 0.0


func is_enraged() -> bool:
	return _enraged


func apply_burn(dps: float, duration: float) -> void:
	_burn.apply(dps, duration)


func apply_poison(dps: float, duration: float) -> void:
	_poison.apply(dps, duration)


func apply_chill(stacks: int) -> void:
	_chill.apply(stacks)


func expose(bonus: float, duration: float) -> void:
	_weak_spot.expose(bonus, duration)


func _physics_process(delta: float) -> void:
	if _dead:
		return

	_contact_cooldown = maxf(0.0, _contact_cooldown - delta)
	_update_flash(delta)
	_suffer_damage_over_time(delta)
	_chill.tick(delta)
	_weak_spot.tick(delta)
	_body.show_frost(_chill.get_strength())
	if _dead:
		return

	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
		if _player == null:
			return

	_target = _choice.choose(self, _player, delta)
	match _state:
		State.CHASE:
			_update_chase(delta)
		State.TELEGRAPH:
			_update_telegraph(delta)
		State.CHARGE:
			_update_charge(delta)
		State.RECOVERY:
			_update_recovery(delta)


func _update_chase(delta: float) -> void:
	if _rage_pending and not _enraged:
		_begin_attack(ATTACK_RAGE)
		return

	_move_towards_target(delta)
	if not auto_attack:
		return

	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	if _attack_cooldown <= 0.0:
		_begin_next_attack()


func _move_towards_target(delta: float) -> void:
	var to_target := _get_target_offset()
	if _is_close_enough(to_target.length()):
		velocity = Vector3.ZERO
		_turn_towards(to_target, CHASE_TURN_SPEED * delta)
		_try_contact()
		return

	velocity = _steering.steer(self, to_target.normalized(), delta) * get_walk_speed()
	move_and_slide()
	_body.walk(get_walk_speed() * delta)
	_turn_towards(to_target, CHASE_TURN_SPEED * delta)
	_try_contact()


func _is_close_enough(distance: float) -> bool:
	if distance * distance <= MIN_DIRECTION_LENGTH_SQUARED:
		return true
	return _target is DefenceTarget and distance <= SIEGE_RANGE


func _get_target_offset() -> Vector3:
	return TargetChoice.get_offset(self, _target)


func _get_aim() -> Vector3:
	var place := TargetChoice.get_place(self, _target)
	return Vector3(place.x, 0.0, place.z)


func get_walk_speed() -> float:
	return move_speed * HeroPace.get_run_growth(_player) * _chill.get_speed_factor()


func _turn_towards(direction: Vector3, weight: float) -> void:
	if direction.length_squared() <= MIN_DIRECTION_LENGTH_SQUARED:
		return
	var target_yaw := atan2(direction.x, direction.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, clampf(weight, 0.0, 1.0))


func _update_telegraph(delta: float) -> void:
	velocity = Vector3.ZERO
	if _attack_kind != ATTACK_CHARGE:
		_turn_towards(_get_target_offset(), TELEGRAPH_TURN_SPEED * delta)

	_state_timer -= delta
	if _state_timer <= 0.0:
		_execute_attack()


func _update_charge(delta: float) -> void:
	_state_timer -= delta
	velocity = _charge_direction * charge_speed
	move_and_slide()
	Breakable.smash_touched_by(self)
	_body.walk(charge_speed * delta)

	_hit_in_passing()

	if _state_timer <= 0.0:
		velocity = Vector3.ZERO
		_begin_recovery()


func _hit_in_passing() -> void:
	for victim in _get_victims():
		if victim not in _charge_victims and _distance_to(victim) <= CHARGE_HIT_RANGE:
			_charge_victims.append(victim)
			_damage(victim, charge_damage)


func _begin_recovery() -> void:
	_state = State.RECOVERY
	_state_timer = RECOVERY_DURATION
	_attack_kind = &""
	_attack_cooldown = _current_attack_interval()


func _update_recovery(delta: float) -> void:
	velocity = Vector3.ZERO
	_state_timer -= delta
	if _state_timer <= 0.0:
		_state = State.CHASE


func _try_contact() -> void:
	if _contact_cooldown > 0.0 or _get_target_offset().length() > CONTACT_RANGE:
		return
	_contact_cooldown = contact_interval
	_damage(_target, contact_damage)


func _damage(victim: Node3D, amount: float) -> void:
	if is_instance_valid(victim) and victim.has_method("take_damage"):
		victim.call("take_damage", amount)


func _get_victims() -> Array[Node3D]:
	var victims: Array[Node3D] = [_player]
	victims.append_array(TargetChoice.get_living_targets(get_tree()))
	return victims


func _damage_where(is_hit: Callable, amount: float) -> void:
	for victim in _get_victims():
		if is_hit.call(TargetChoice.get_offset(self, victim)):
			_damage(victim, amount)


func _current_attack_interval() -> float:
	if _enraged:
		return attack_interval * RAGE_ATTACK_INTERVAL_MULT
	return attack_interval


func _begin_next_attack() -> void:
	var kind := attack_rotation[_attack_cycle % attack_rotation.size()]
	_attack_cycle += 1
	_begin_attack(kind)


func force_attack(kind: StringName) -> void:
	if _dead:
		return
	if kind not in ATTACKS:
		push_error("Boss: unknown attack %s" % kind)
		return
	_telegraphs.clear()
	velocity = Vector3.ZERO
	_begin_attack(kind)


func _begin_attack(kind: StringName) -> void:
	_attack_kind = kind
	_state = State.TELEGRAPH
	velocity = Vector3.ZERO

	match kind:
		ATTACK_SPIKES:
			_state_timer = spike_telegraph
			_telegraph_spikes()
		ATTACK_SHARDS:
			_state_timer = shard_telegraph
			_telegraph_shards()
		ATTACK_NOVA:
			_state_timer = nova_telegraph
			_telegraphs.add_disc(global_position, nova_radius, SPIKE_MARKER_COLOR, _state_timer)
		ATTACK_RAIN:
			_state_timer = rain_telegraph
			_telegraph_rain()
		ATTACK_CHARGE:
			_state_timer = charge_telegraph
			_telegraph_charge()
		ATTACK_SUMMON:
			_state_timer = summon_telegraph
			_telegraphs.add_summon_circle(global_position, SUMMON_MARKER_RADIUS, _state_timer)
		ATTACK_RAGE:
			_state_timer = rage_telegraph
			_telegraphs.add_disc(
				global_position, RAGE_MARKER_RADIUS, RAGE_MARKER_COLOR, _state_timer
			)

	attack_telegraphed.emit(kind, _state_timer)


func _execute_attack() -> void:
	var kind := _attack_kind
	_telegraphs.clear()

	match kind:
		ATTACK_SPIKES, ATTACK_RAIN:
			_execute_spikes()
		ATTACK_NOVA:
			_execute_nova()
		ATTACK_SHARDS:
			_execute_shards()
		ATTACK_SUMMON:
			_execute_summon()
		ATTACK_RAGE:
			_execute_rage()

	attack_started.emit(kind)

	if kind == ATTACK_CHARGE:
		_begin_charge()
	else:
		_begin_recovery()


func _begin_charge() -> void:
	_state = State.CHARGE
	_state_timer = charge_duration
	_charge_victims.clear()


func _telegraph_spikes() -> void:
	_strike_positions.clear()
	var center := _get_aim()
	_strike_positions.append(center)
	for i in range(1, spike_count):
		_strike_positions.append(center + _ring_offset(i, spike_count) * SPIKE_RING_RADIUS)
	_mark_strike_positions()


func _telegraph_rain() -> void:
	_strike_positions.clear()
	var center := _get_aim()
	_strike_positions.append(center)
	for i in range(1, rain_count):
		var distance := rain_spread * sqrt(randf())
		_strike_positions.append(center + _ring_offset(i, rain_count) * distance)
	_mark_strike_positions()


func _mark_strike_positions() -> void:
	for strike_position in _strike_positions:
		_telegraphs.add_disc(strike_position, spike_radius, SPIKE_MARKER_COLOR, _state_timer)


func _execute_spikes() -> void:
	for strike_position in _strike_positions:
		_telegraphs.add_spike(strike_position)
	_damage_where(_is_on_spikes, spike_damage)
	_strike_positions.clear()


func _is_on_spikes(offset: Vector3) -> bool:
	return _strike_positions.any(
		func(strike_position: Vector3) -> bool:
			return offset.distance_to(_horizontal_offset(strike_position)) <= spike_radius
	)


func _execute_nova() -> void:
	for ring in NOVA_RINGS:
		for i in NOVA_SPIKES_PER_RING:
			var offset := _ring_offset(i, NOVA_SPIKES_PER_RING) * nova_radius * ring
			_telegraphs.add_spike(global_position + offset)
	_damage_where(
		func(offset: Vector3) -> bool: return offset.length() <= nova_radius, nova_damage
	)


func _telegraph_shards() -> void:
	_shard_directions.clear()
	var turn := randf() * TAU / shard_count
	for i in shard_count:
		var direction := _ring_offset(i, shard_count).rotated(Vector3.UP, turn)
		_shard_directions.append(direction)
		_telegraphs.add_line(
			global_position, direction * shard_length, SPIKE_MARKER_COLOR, _state_timer
		)


func _execute_shards() -> void:
	for direction in _shard_directions:
		for step in floori(shard_length / SHARD_SPACING):
			_telegraphs.add_spike(global_position + direction * SHARD_SPACING * (step + 1))
	_damage_where(_is_on_shards, shard_damage)


func _is_on_shards(offset: Vector3) -> bool:
	for direction in _shard_directions:
		var along := offset.dot(direction)
		var beside := (offset - direction * along).length()
		if along > 0.0 and along <= shard_length and beside <= SHARD_HALF_WIDTH:
			return true
	return false


func _telegraph_charge() -> void:
	var to_target := _get_target_offset()
	if to_target.length_squared() < MIN_DIRECTION_LENGTH_SQUARED:
		to_target = Vector3.FORWARD
	_charge_direction = to_target.normalized()
	rotation.y = atan2(_charge_direction.x, _charge_direction.z)
	var charge_path := _charge_direction * charge_speed * charge_duration
	_telegraphs.add_line(global_position, charge_path, CHARGE_MARKER_COLOR, _state_timer)


func _execute_summon() -> void:
	for i in summon_count:
		_summon_helper(global_position + _ring_offset(i, summon_count) * SUMMON_RING_RADIUS)


func _summon_helper(spawn_position: Vector3) -> void:
	var helper := summoned_scene.instantiate() as Node3D
	get_parent().add_child(helper)
	var offset := spawn_position - global_position
	var free_offset := Obstacles.find_free_offset(get_world_3d(), global_position, offset)
	helper.global_position = global_position + free_offset
	helper.connect("died", _on_summoned_died)
	helper.call("setup", SUMMON_DIFFICULTY * RunManager.get_health_factor())


func _ring_offset(index: int, count: int) -> Vector3:
	var angle := TAU * float(index) / float(count)
	return Vector3(cos(angle), 0.0, sin(angle))


func _execute_rage() -> void:
	_rage_pending = false
	if _enraged:
		return

	_enraged = true
	move_speed *= RAGE_MOVE_SPEED_MULT
	contact_damage *= RAGE_CONTACT_DAMAGE_MULT
	charge_speed *= RAGE_CHARGE_SPEED_MULT
	_add_rage_aura()


func _on_summoned_died() -> void:
	QuestManager.register_kill(summoned_id)
	RunManager.register_kill()


func take_damage(amount: float) -> void:
	if _dead:
		return
	_lose_health(amount)
	if not _dead:
		get_tree().call_group("hit_listeners", "on_enemy_hit", self)


func _lose_health(amount: float) -> void:
	var damage := maxf(0.0, amount) * (1.0 - damage_reduction) * _weak_spot.get_damage_factor()
	health = maxf(0.0, health - damage)
	_flash_time = FLASH_DURATION
	_body.start_flash()

	health_changed.emit(health, max_health)

	if health <= 0.0:
		_die()
	elif not _enraged and not _rage_pending and health <= max_health * rage_threshold:
		_rage_pending = true


func _die() -> void:
	_dead = true
	velocity = Vector3.ZERO
	_telegraphs.clear()
	AudioManager.play_sfx(&"boss_die", -2.0)
	RunManager.register_kill()
	boss_died.emit()
	RunManager.end_run(true)
	queue_free()


func _update_flash(delta: float) -> void:
	if not _body.is_flashing():
		return
	_flash_time -= delta
	if _flash_time <= 0.0:
		_body.stop_flash()


func _suffer_damage_over_time(delta: float) -> void:
	var damage := _burn.tick(delta) + _poison.tick(delta)
	if damage > 0.0:
		_lose_health(damage)


func _distance_to(victim: Node3D) -> float:
	return TargetChoice.get_offset(self, victim).length()


func _horizontal_offset(target: Vector3) -> Vector3:
	var offset := target - global_position
	offset.y = 0.0
	return offset


func _add_rage_aura() -> void:
	var aura: MeshInstance3D = _telegraphs.create_aura(RAGE_AURA_RADIUS)
	aura.name = "RageAura"
	add_child(aura)
	aura.position = Vector3(0.0, 0.05, 0.0)
