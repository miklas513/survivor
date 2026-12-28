extends Node3D

const RECHARGE_SPIN := 0.25
const FLASH_RADIUS := 2.2

@export var partner_path: NodePath
@export var radius: float = 1.2
@export var recharge_seconds: float = 8.0
@export var color: Color = Color(0.82, 0.38, 1.0, 0.6)
@export var spin_speed: float = 1.6

var _recharge_left: float = 0.0
var _hero_must_leave: bool = false

@onready var _core: Node3D = $Core


func _process(delta: float) -> void:
	_core.rotation.y += delta * spin_speed * (1.0 if is_open() else RECHARGE_SPIN)


func _physics_process(delta: float) -> void:
	_recharge_left = maxf(0.0, _recharge_left - delta)
	_core.visible = is_open()
	var hero := get_tree().get_first_node_in_group("player") as Node3D
	if hero == null or not _holds(hero):
		_hero_must_leave = false
	elif is_open() and not _hero_must_leave:
		_send(hero)


func is_open() -> bool:
	return _recharge_left <= 0.0


func close_behind(hero: Node3D) -> void:
	_recharge_left = recharge_seconds
	_hero_must_leave = _holds(hero)
	get_tree().root.add_child(WeaponEffects.blast(global_position, FLASH_RADIUS, color))


func _send(hero: Node3D) -> void:
	var partner := get_node(partner_path)
	hero.global_position.x = partner.global_position.x
	hero.global_position.z = partner.global_position.z
	get_tree().call_group("camera_rig", "jump_to_target")
	close_behind(hero)
	partner.close_behind(hero)
	AudioManager.play_sfx(&"dash", -2.0)


func _holds(hero: Node3D) -> bool:
	var offset := hero.global_position - global_position
	return Vector2(offset.x, offset.z).length() <= radius
