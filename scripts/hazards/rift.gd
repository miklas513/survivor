extends Node3D

const RECHARGE_SPIN := 0.25
const FLASH_RADIUS := 2.2
const FLASH_HEIGHT := 0.12
const FLASH_SECONDS := 0.45
const FLASH_START_SCALE := 0.35
const FLASH_STRENGTH := 1.0
const FLASH_MATERIAL: ShaderMaterial = preload("res://assets/materials/aura_miniboss.tres")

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
	_flash()


func _flash() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * FLASH_RADIUS * 2.0
	var material := FLASH_MATERIAL.duplicate() as ShaderMaterial
	material.set_shader_parameter(&"color", color)
	material.set_shader_parameter(&"strength", FLASH_STRENGTH)
	var ring := MeshInstance3D.new()
	ring.mesh = plane
	ring.material_override = material
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.scale = Vector3.ONE * FLASH_START_SCALE
	add_child(ring)
	ring.position.y = FLASH_HEIGHT
	var tween := ring.create_tween().set_parallel(true)
	tween.tween_property(ring, "scale", Vector3.ONE, FLASH_SECONDS)
	tween.tween_property(material, "shader_parameter/strength", 0.0, FLASH_SECONDS)
	tween.chain().tween_callback(ring.queue_free)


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
