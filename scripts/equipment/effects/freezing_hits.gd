extends UniqueEffect

@export var chance: float = 0.08
@export var pause: float = 0.5

var _pause_left: float = 0.0


func _ready() -> void:
	add_to_group("hit_listeners")


func _physics_process(delta: float) -> void:
	_pause_left = maxf(0.0, _pause_left - delta)


func on_enemy_hit(enemy: Node3D) -> void:
	if _pause_left > 0.0 or randf() >= chance:
		return
	_pause_left = pause
	enemy.call("apply_chill", Chill.STACKS_TO_FREEZE)
