extends Resource
class_name TownWalker

@export var texture: Texture2D
@export var from := 0.0
@export var to := 0.0
@export var feet := 0.0
@export var height := 0.0
@export var distance := 0.0
@export var speed := 0.0
@export var start := 0.0


func get_stretch(seconds: float) -> float:
	return pingpong(start + seconds * speed, absf(to - from))


func is_returning(seconds: float) -> bool:
	return fposmod(start + seconds * speed, absf(to - from) * 2.0) > absf(to - from)
