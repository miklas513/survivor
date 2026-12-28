extends Node

const SERVANT_SCENE: PackedScene = preload("res://scenes/heroes/traits/bone_servant.tscn")
const MAX_SERVANTS := 6

@export var raise_chance: float = 0.12

var _servants: Array[Node3D] = []


func on_enemy_killed(place: Vector3) -> void:
	if randf() < raise_chance:
		_raise_at.call_deferred(place)


func get_servant_count() -> int:
	return _servants.filter(is_instance_valid).size()


func _raise_at(place: Vector3) -> void:
	if get_servant_count() >= MAX_SERVANTS:
		return
	_servants = _servants.filter(is_instance_valid)
	var servant := SERVANT_SCENE.instantiate() as Node3D
	servant.set("master", get_parent())
	get_parent().get_parent().add_child(servant)
	servant.global_position = Vector3(place.x, 0.0, place.z)
	_servants.append(servant)
