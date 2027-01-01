extends Node3D
class_name TurretSite

const GROUP := &"turret_sites"
const COLOR_PARAMETER := &"ring_color"
const RING_COLOR := Color(1.0, 0.78, 0.36)

@export var id: StringName = &""
@export var build_reach: float = 3.0

var _yard := TurretYard.new()
var _turret: Turret = null

@onready var _ring: MeshInstance3D = $Ring
@onready var _sign: Label3D = $Sign


func _ready() -> void:
	add_to_group(GROUP)
	_ring.set_instance_shader_parameter(COLOR_PARAMETER, RING_COLOR)
	show_turret()


func _process(_delta: float) -> void:
	var is_shown := is_open()
	_ring.visible = is_shown
	_sign.visible = is_shown


func show_turret() -> void:
	if _turret != null:
		_turret.queue_free()
		_turret = null
	var definition := _yard.get_turret(id)
	_sign.text = "Bauplatz"
	if definition == null:
		return
	_sign.text = "%s %d" % [definition.display_name, _yard.get_level(id)]
	_turret = Turret.new(definition, _yard.get_level(id))
	add_child(_turret)


func get_turret() -> Turret:
	return _turret


func is_open() -> bool:
	var waves := get_tree().get_first_node_in_group("wave_manager")
	if waves == null or not RunManager.run_active or not _yard.is_known(id):
		return false
	return waves.call("is_resting")


func is_in_reach(place: Vector3) -> bool:
	var offset := place - global_position
	offset.y = 0.0
	return offset.length() <= build_reach
