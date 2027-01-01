extends Node3D
class_name Turret

const SECONDS_BETWEEN_LOOKS := 0.2

var _definition: TurretDefinition
var _level: int
var _model: Node3D
var _until_shot: float = 0.0


func _init(definition: TurretDefinition, level: int) -> void:
	_definition = definition
	_level = level


func _ready() -> void:
	_model = _definition.model.instantiate() as Node3D
	add_child(_model)


func _physics_process(delta: float) -> void:
	_until_shot -= delta
	if _until_shot > 0.0 or not RunManager.run_active:
		return
	var enemy := EnemyTargeting.find_nearest(self, _definition.get_reach(_level))
	if enemy == null:
		_until_shot = SECONDS_BETWEEN_LOOKS
		return
	_until_shot = _definition.seconds_per_shot
	_shoot(enemy)


func _shoot(enemy: Node3D) -> void:
	if _definition.turns_to_target:
		_model.look_at(Vector3(enemy.global_position.x, global_position.y, enemy.global_position.z))
	var shot := DefenceShot.new(_definition.shot, _definition.get_damage(_level), enemy)
	shot.position = Vector3.UP * _definition.muzzle_height
	add_child(shot)
