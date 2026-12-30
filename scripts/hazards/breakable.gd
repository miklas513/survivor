extends MeshInstance3D
class_name Breakable

signal broken

const GROUP := &"breakables"
const WORLD_LAYER := 1
const RESERVED_LAYER := 6
const FLASH_PARAMETER := &"flash"
const FLASH_SECONDS := 0.1
const PICKUP_HEIGHT := 0.55
const HEALTH_ORB_OFFSET := Vector3(0.6, 0.0, 0.0)
const XP_CRYSTAL_SCENE: PackedScene = preload("res://scenes/enemies/xp_crystal.tscn")
const HEALTH_ORB_SCENE: PackedScene = preload("res://scenes/enemies/health_orb.tscn")
const RUBBLE_SCENE: PackedScene = preload("res://scenes/hazards/rubble.tscn")

@export var hits: int = 3
@export var reach: float = 1.0
@export var half_length: float = 0.0
@export var xp_value: int = 0
@export var gold: int = 0
@export var health_orb_chance: float = 0.0
@export var rubble_color: Color = Color(0.5, 0.5, 0.5)
@export var rubble_mesh: Mesh

var _hits_left: int = 0
var _is_broken: bool = false

@onready var _solid: StaticBody3D = $Solid


static func find_near(tree: SceneTree, center: Vector3, radius: float) -> Array[Breakable]:
	var found: Array[Breakable] = []
	for breakable: Breakable in tree.get_nodes_in_group(GROUP):
		if not breakable.is_broken() and breakable.is_near(center, radius):
			found.append(breakable)
	return found


static func hit_all_near(tree: SceneTree, center: Vector3, radius: float) -> void:
	for breakable in find_near(tree, center, radius):
		breakable.take_hit()


static func smash_touched_by(walker: CharacterBody3D) -> void:
	for index in walker.get_slide_collision_count():
		var obstacle := walker.get_slide_collision(index).get_collider() as Node
		var breakable := obstacle.get_parent() as Breakable if obstacle != null else null
		if breakable != null:
			breakable.smash()


func _ready() -> void:
	_hits_left = hits
	add_to_group(GROUP)
	$HitArea.area_entered.connect(func(_projectile: Area3D) -> void: take_hit(), CONNECT_DEFERRED)


func is_broken() -> bool:
	return _is_broken


func is_near(center: Vector3, radius: float) -> bool:
	var place := to_local(center)
	var beyond_end := maxf(0.0, absf(place.x) - half_length)
	return Vector2(beyond_end, place.z).length() <= radius + reach


func take_hit() -> void:
	if _is_broken:
		return
	_hits_left -= 1
	if _hits_left <= 0:
		smash()
		return
	_flash()
	AudioManager.play_sfx(&"enemy_hit", -9.0, 0.1)


func smash() -> void:
	if _is_broken:
		return
	_is_broken = true
	hide()
	_block_way(false)
	AudioManager.play_sfx(&"enemy_die", -4.0, 0.15)
	_scatter_rubble()
	_drop_loot()
	broken.emit()


func restore() -> void:
	_is_broken = false
	_hits_left = hits
	show()
	_block_way(true)


func _block_way(is_blocked: bool) -> void:
	_solid.set_collision_layer_value(WORLD_LAYER, is_blocked)
	_solid.set_collision_layer_value(RESERVED_LAYER, not is_blocked)


func _flash() -> void:
	set_instance_shader_parameter(FLASH_PARAMETER, 1.0)
	var calm := set_instance_shader_parameter.bind(FLASH_PARAMETER, 0.0)
	create_tween().tween_callback(calm).set_delay(FLASH_SECONDS)


func _scatter_rubble() -> void:
	var rubble := RUBBLE_SCENE.instantiate() as CPUParticles3D
	rubble.color = rubble_color
	if rubble_mesh != null:
		rubble.mesh = rubble_mesh
		rubble.particle_flag_rotate_y = true
		rubble.angle_max = 360.0
	rubble.emission_box_extents = Vector3(half_length + reach, reach, reach) * 0.6
	rubble.finished.connect(rubble.queue_free)
	get_parent().add_child(rubble)
	rubble.global_transform = global_transform
	rubble.emitting = true


func _drop_loot() -> void:
	if gold > 0:
		RunManager.add_bonus_gold(gold)
	if xp_value > 0:
		_drop(XP_CRYSTAL_SCENE, Vector3.ZERO).set("value", xp_value)
	if randf() < health_orb_chance:
		_drop(HEALTH_ORB_SCENE, HEALTH_ORB_OFFSET)


func _drop(scene: PackedScene, offset: Vector3) -> Node3D:
	var pickup := scene.instantiate() as Node3D
	get_parent().add_child(pickup)
	pickup.global_position = global_position + offset + Vector3.UP * PICKUP_HEIGHT
	return pickup
