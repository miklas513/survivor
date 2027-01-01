extends Node3D
class_name DefenceTarget

signal health_changed(current: float, maximum: float)
signal damaged
signal fallen

const GROUP := &"defence_targets"

@export var max_health: float = 100.0
@export var half_width: float = 0.0
@export var notice_distance: float = 1000.0

var health: float = 0.0


func _ready() -> void:
	add_to_group(GROUP)
	health = max_health


func is_alive() -> bool:
	return health > 0.0


func take_damage(amount: float) -> void:
	if not is_alive() or amount <= 0.0:
		return
	health = maxf(0.0, health - amount * RunManager.get_damage_factor())
	health_changed.emit(health, max_health)
	damaged.emit()
	if not is_alive():
		fallen.emit()


func restore() -> void:
	health = max_health
	health_changed.emit(health, max_health)


func get_nearest_point(from: Vector3) -> Vector3:
	var along := global_basis.x.normalized()
	var share := clampf((from - global_position).dot(along), -half_width, half_width)
	return global_position + along * share
