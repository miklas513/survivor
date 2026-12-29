extends Node2D

const STEPS_PER_PIXEL := 0.7
const BOB_SHARE := 0.035
const FEET_SHARE := 0.88
const TINT := Color(1.15, 1.15, 1.2)

@export var walkers: Array[TownWalker]

var _seconds := 0.0


func _process(delta: float) -> void:
	_seconds += delta
	queue_redraw()


func _draw() -> void:
	for walker in walkers:
		_draw_walker(walker)


func _draw_walker(walker: TownWalker) -> void:
	var feet := walker.get_feet(_seconds)
	var turn := -1.0 if walker.faces_left(_seconds) else 1.0
	var width := walker.height * walker.texture.get_width() / walker.texture.get_height()
	var bob := absf(sin((feet.x + feet.y) * STEPS_PER_PIXEL)) * walker.height * BOB_SHARE
	var corner := feet - Vector2(width * 0.5, walker.height * FEET_SHARE + bob)
	draw_texture_rect(
		walker.texture, Rect2(corner, Vector2(width * turn, walker.height)), false, TINT
	)
