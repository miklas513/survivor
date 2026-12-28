extends Node3D
class_name HazardStage

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const SKELETON_SCENE := preload("res://scenes/enemies/skeleton.tscn")
const HAZARD_PATTERN := "res://scenes/hazards/%s.tscn"
const AHEAD := Vector3(0.0, 0.0, -2.5)
const STAGE_DISTANCE := 60.0

var _failures: Array[String] = []
var _stage: Node3D = null
var _hero: Node3D = null
var _stages: int = 0


func _open_stage() -> void:
	if _stage != null:
		_stage.free()
	_stages += 1
	_stage = Node3D.new()
	_stage.position.x = STAGE_DISTANCE * _stages
	add_child(_stage)
	_hero = _place(PLAYER_SCENE, Vector3.ZERO)
	await get_tree().physics_frame


func _hazard(id: String) -> PackedScene:
	return load(HAZARD_PATTERN % id)


func _place(scene: PackedScene, where: Vector3) -> Node3D:
	var node := scene.instantiate() as Node3D
	node.position = where
	_stage.add_child(node)
	return node


func _is_free(node: Node3D) -> bool:
	return Obstacles.is_free(get_world_3d(), node.global_position)


func _lost_share(enemy: Node3D) -> float:
	if not is_instance_valid(enemy):
		return 1.0
	return 1.0 - float(enemy.get("health")) / float(enemy.get("max_health"))


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


func _expect(condition: bool, description: String) -> void:
	if not condition and description not in _failures:
		_failures.append(description)


func _report(area: String) -> void:
	if _failures.is_empty():
		print("TEST_%s OK" % area)
	else:
		push_error("TEST_%s FAILED: %s" % [area, ", ".join(_failures)])
