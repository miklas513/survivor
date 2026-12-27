extends CharacterBody3D
## The Forest King: final boss with telegraphed, avoidable attacks.

signal health_changed(current: float, maximum: float)
signal attack_telegraphed(kind: StringName, delay: float)
signal attack_started(kind: StringName)
signal boss_died

const SKELETON_SCENE: PackedScene = preload("res://scenes/enemies/skeleton.tscn")

enum State { CHASE, TELEGRAPH, CHARGE, RECOVERY }

@export var display_name: String = "Der Waldkönig"
@export var max_health: float = 2500.0
@export var move_speed: float = 2.6
@export var contact_damage: float = 20.0
@export var contact_interval: float = 1.0
@export var damage_reduction: float = 0.15
@export var auto_attack: bool = true
@export var attack_interval: float = 3.2

@export_group("Ground Spikes")
@export var spike_count: int = 4
@export var spike_radius: float = 1.35
@export var spike_damage: float = 22.0
@export var spike_telegraph: float = 0.9

@export_group("Summon")
@export var summon_count: int = 3
@export var summon_telegraph: float = 0.75

@export_group("Charge")
@export var charge_telegraph: float = 0.85
@export var charge_speed: float = 13.0
@export var charge_duration: float = 0.45
@export var charge_damage: float = 24.0

@export_group("Rage")
@export var rage_threshold: float = 0.4
@export var rage_telegraph: float = 0.8

var health: float = 2500.0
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
var _charge_hit: bool = false
var _strike_positions: Array[Vector3] = []
var _player: Node3D = null
var _flash_time: float = 0.0
var _flashing: bool = false
var _body_material: StandardMaterial3D = null
var _base_color: Color = Color(0.16, 0.12, 0.09)
var _burn_dps: float = 0.0
var _burn_time_left: float = 0.0
var _burn_tick: float = 0.0

@onready var _body: MeshInstance3D = $Body
@onready var _telegraph_root: Node3D = $Telegraphs


func _ready() -> void:
	_telegraph_root.top_level = true
	health = max_health
	_player = get_tree().get_first_node_in_group("player") as Node3D

	var material := _body.get_active_material(0)
	if material is StandardMaterial3D:
		var duplicated := material.duplicate() as StandardMaterial3D
		if duplicated != null:
			_body_material = duplicated
			_base_color = duplicated.albedo_color
			_body.material_override = duplicated

	health_changed.emit(health, max_health)


## The boss uses fixed balance values; the signature matches regular enemies.
func setup(_difficulty: float) -> void:
	health = max_health
	if is_node_ready():
		health_changed.emit(health, max_health)


func is_alive() -> bool:
	return not _dead and health > 0.0


func is_enraged() -> bool:
	return _enraged


func apply_burn(dps: float, duration: float) -> void:
	if _dead or dps <= 0.0 or duration <= 0.0:
		return
	_burn_dps = maxf(_burn_dps, dps)
	_burn_time_left = maxf(_burn_time_left, duration)


func _physics_process(delta: float) -> void:
	if _dead:
		return

	_contact_cooldown = maxf(0.0, _contact_cooldown - delta)
	_update_flash(delta)
	_update_burn(delta)
	if _dead:
		return

	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
		if _player == null:
			return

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
		_begin_attack(&"rage")
		return

	var to_player := _horizontal_offset(_player.global_position)
	if to_player.length_squared() > 0.0001:
		var direction := to_player.normalized()
		velocity = direction * move_speed
		move_and_slide()
		rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), clampf(delta * 5.0, 0.0, 1.0))
		_try_contact(contact_damage)
	else:
		velocity = Vector3.ZERO

	if not auto_attack:
		return

	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	if _attack_cooldown <= 0.0:
		_begin_next_attack()


func _update_telegraph(delta: float) -> void:
	velocity = Vector3.ZERO
	var to_player := _horizontal_offset(_player.global_position)
	if to_player.length_squared() > 0.0001 and _attack_kind != &"charge":
		rotation.y = lerp_angle(
			rotation.y,
			atan2(to_player.x, to_player.z),
			clampf(delta * 4.0, 0.0, 1.0)
		)

	_state_timer -= delta
	if _state_timer <= 0.0:
		_execute_attack()


func _update_charge(delta: float) -> void:
	_state_timer -= delta
	velocity = _charge_direction * charge_speed
	move_and_slide()

	if not _charge_hit and _horizontal_offset(_player.global_position).length() <= 1.8:
		_charge_hit = true
		_damage_player(charge_damage)

	if _state_timer <= 0.0:
		velocity = Vector3.ZERO
		_attack_kind = &""
		_attack_cooldown = _current_attack_interval()
		_state = State.RECOVERY
		_state_timer = 0.55


func _update_recovery(delta: float) -> void:
	velocity = Vector3.ZERO
	_state_timer -= delta
	if _state_timer <= 0.0:
		_state = State.CHASE


func _try_contact(damage: float) -> void:
	if _contact_cooldown > 0.0:
		return
	if _horizontal_offset(_player.global_position).length() > 2.0:
		return
	_contact_cooldown = contact_interval
	_damage_player(damage)


func _damage_player(amount: float) -> void:
	if is_instance_valid(_player) and _player.has_method("take_damage"):
		_player.call("take_damage", amount)


func _current_attack_interval() -> float:
	if _enraged:
		return attack_interval * 0.65
	return attack_interval


func _begin_next_attack() -> void:
	if _rage_pending and not _enraged:
		_begin_attack(&"rage")
		return

	var kinds: Array[StringName] = [&"spikes", &"charge", &"summon"]
	var kind := kinds[_attack_cycle % kinds.size()]
	_attack_cycle += 1
	_begin_attack(kind)


## Deterministic hook for tests and scripted encounters.
func force_attack(kind: StringName) -> void:
	if _dead:
		return
	if kind != &"spikes" and kind != &"charge" and kind != &"summon" and kind != &"rage":
		return
	_clear_telegraphs()
	velocity = Vector3.ZERO
	_begin_attack(kind)


func _begin_attack(kind: StringName) -> void:
	_attack_kind = kind
	_state = State.TELEGRAPH
	velocity = Vector3.ZERO

	match kind:
		&"spikes":
			_state_timer = spike_telegraph
			_telegraph_spikes()
		&"charge":
			_state_timer = charge_telegraph
			_telegraph_charge()
		&"summon":
			_state_timer = summon_telegraph
			_telegraph_summon()
		&"rage":
			_state_timer = rage_telegraph
			_telegraph_rage()

	attack_telegraphed.emit(kind, _state_timer)


func _execute_attack() -> void:
	var kind := _attack_kind

	match kind:
		&"spikes":
			_execute_spikes()
		&"charge":
			_clear_telegraphs()
		&"summon":
			_execute_summon()
		&"rage":
			_execute_rage()

	attack_started.emit(kind)

	if kind == &"charge":
		_state = State.CHARGE
		_state_timer = charge_duration
		_charge_hit = false
	else:
		_state = State.RECOVERY
		_state_timer = 0.55
		_attack_kind = &""
		_attack_cooldown = _current_attack_interval()


func _telegraph_spikes() -> void:
	_strike_positions.clear()
	var origin := _horizontal_offset(_player.global_position) + global_position
	origin.y = 0.0
	_strike_positions.append(origin)

	var count := maxi(1, spike_count)
	for i in range(1, count):
		var angle := TAU * float(i) / float(count)
		_strike_positions.append(origin + Vector3(cos(angle), 0.0, sin(angle)) * 2.4)

	for position in _strike_positions:
		_add_disc_marker(position, spike_radius, Color(1.0, 0.16, 0.1, 0.35))


func _execute_spikes() -> void:
	var strikes: Array[Vector3] = _strike_positions.duplicate()
	_strike_positions.clear()
	_clear_telegraphs()

	for position: Vector3 in strikes:
		_spawn_spike_effect(position)
		var offset: Vector3 = _player.global_position - position
		offset.y = 0.0
		if offset.length() <= spike_radius:
			_damage_player(spike_damage)


func _telegraph_charge() -> void:
	var to_player := _horizontal_offset(_player.global_position)
	if to_player.length_squared() < 0.0001:
		to_player = Vector3(0.0, 0.0, -1.0)
	_charge_direction = to_player.normalized()
	rotation.y = atan2(_charge_direction.x, _charge_direction.z)
	_add_line_marker(global_position, _charge_direction, charge_speed * charge_duration, Color(1.0, 0.25, 0.05, 0.32))


func _telegraph_summon() -> void:
	_add_disc_marker(global_position, 2.4, Color(0.35, 1.0, 0.35, 0.28))


func _telegraph_rage() -> void:
	_add_disc_marker(global_position, 2.8, Color(1.0, 0.35, 0.05, 0.4))


func _execute_summon() -> void:
	_clear_telegraphs()
	var parent := get_parent()
	if parent == null:
		return

	for i in summon_count:
		var angle := TAU * float(i) / float(maxi(1, summon_count))
		var enemy := SKELETON_SCENE.instantiate() as Node3D
		if enemy == null:
			continue
		parent.add_child(enemy)
		enemy.global_position = global_position + Vector3(cos(angle), 0.0, sin(angle)) * 2.6
		if enemy.has_signal("died"):
			enemy.connect("died", Callable(self, "_on_summoned_died"))
		if enemy.has_method("setup"):
			enemy.call("setup", 2.5)


func _execute_rage() -> void:
	_clear_telegraphs()
	_rage_pending = false
	if _enraged:
		return

	_enraged = true
	move_speed *= 1.3
	contact_damage *= 1.25
	charge_speed *= 1.15
	_add_rage_aura()


func _on_summoned_died() -> void:
	QuestManager.register_kill(&"skeleton")
	RunManager.register_kill()


func take_damage(amount: float) -> void:
	if _dead:
		return

	health = maxf(0.0, health - maxf(0.0, amount) * (1.0 - damage_reduction))
	_flash_time = 0.08
	_flashing = true
	if _body_material != null:
		_body_material.albedo_color = Color.WHITE

	health_changed.emit(health, max_health)

	if health <= 0.0:
		_die()
	elif not _enraged and not _rage_pending and health <= max_health * rage_threshold:
		_rage_pending = true


func _die() -> void:
	_dead = true
	velocity = Vector3.ZERO
	_clear_telegraphs()
	AudioManager.play_sfx(&"boss_die", -2.0)
	RunManager.register_kill()
	boss_died.emit()
	RunManager.end_run(true)
	queue_free()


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
		_burn_tick = 0.5
		take_damage(_burn_dps * 0.5)


func _horizontal_offset(target: Vector3) -> Vector3:
	var offset := target - global_position
	offset.y = 0.0
	return offset


func _add_disc_marker(position: Vector3, radius: float, color: Color) -> void:
	var material := _make_telegraph_material(color)
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = 0.04
	mesh.radial_segments = 32
	mesh.rings = 1
	mesh.material = material

	var marker := MeshInstance3D.new()
	marker.mesh = mesh
	_telegraph_root.add_child(marker)
	marker.global_position = Vector3(position.x, 0.04, position.z)


func _add_line_marker(origin: Vector3, direction: Vector3, length: float, color: Color) -> void:
	var material := _make_telegraph_material(color)
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.2, 0.04, length)
	mesh.material = material

	var marker := Node3D.new()
	marker.rotation.y = atan2(direction.x, direction.z)
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.position = Vector3(0.0, 0.0, length * 0.5)
	marker.add_child(visual)
	_telegraph_root.add_child(marker)
	marker.global_position = Vector3(origin.x, 0.04, origin.z)


func _make_telegraph_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = Color(color.r, color.g, color.b)
	material.emission_energy_multiplier = 2.0
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return material


func _spawn_spike_effect(position: Vector3) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.45, 0.08, 0.06, 1.0)
	material.emission_enabled = true
	material.emission = Color(0.9, 0.25, 0.1)
	material.emission_energy_multiplier = 1.2
	material.roughness = 0.7

	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = 0.16
	mesh.height = 1.2
	mesh.radial_segments = 8
	mesh.rings = 1
	mesh.material = material

	var spike := MeshInstance3D.new()
	spike.mesh = mesh
	_telegraph_root.add_child(spike)
	spike.global_position = Vector3(position.x, 0.6, position.z)

	var tween := spike.create_tween()
	tween.tween_interval(0.35)
	tween.tween_callback(spike.queue_free)


func _add_rage_aura() -> void:
	if get_node_or_null("RageAura") != null:
		return

	var material := _make_telegraph_material(Color(1.0, 0.4, 0.05, 0.3))
	var mesh := CylinderMesh.new()
	mesh.top_radius = 2.2
	mesh.bottom_radius = 2.2
	mesh.height = 0.06
	mesh.radial_segments = 32
	mesh.rings = 1
	mesh.material = material

	var aura := MeshInstance3D.new()
	aura.name = "RageAura"
	aura.mesh = mesh
	add_child(aura)
	aura.position = Vector3(0.0, 0.05, 0.0)


func _clear_telegraphs() -> void:
	for child in _telegraph_root.get_children():
		child.queue_free()
