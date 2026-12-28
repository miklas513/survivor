extends Node
class_name ChestGuard

signal disturbed

var _enemy: Node3D = null
var _post: Transform3D
var _awake: bool = false


func _init(enemy: Node3D) -> void:
	_enemy = enemy
	_post = enemy.global_transform
	_enemy.add_to_group("anchored")
	_enemy.connect("health_changed", _on_health_changed)
	_enemy.set_physics_process(false)


func is_awake() -> bool:
	return _awake


func wake() -> void:
	_awake = true
	_enemy.set_physics_process(true)


func return_to_post() -> void:
	_awake = false
	_enemy.global_transform = _post
	_enemy.set_physics_process(false)


func is_in_view() -> bool:
	var camera := get_viewport().get_camera_3d()
	return camera != null and camera.is_position_in_frustum(_enemy.global_position)


func get_enemy() -> Node3D:
	return _enemy


func _on_health_changed(_current: float, _maximum: float) -> void:
	if not _awake:
		disturbed.emit()
