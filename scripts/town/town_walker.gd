extends Resource
class_name TownWalker

@export var texture: Texture2D
@export var from := Vector2.ZERO
@export var to := Vector2.ZERO
@export var height := 0.0
@export var speed := 0.0
@export var start := 0.0


func get_feet(seconds: float) -> Vector2:
	return from.move_toward(to, pingpong(start + seconds * speed, _get_length()))


func faces_left(seconds: float) -> bool:
	var is_returning := fposmod(start + seconds * speed, _get_length() * 2.0) > _get_length()
	return is_returning != (to.x < from.x)


func _get_length() -> float:
	return from.distance_to(to)
