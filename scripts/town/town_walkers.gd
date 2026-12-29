extends Node2D

const SCENE_DEPTH := 160.0
const STEPS_PER_PIXEL := 0.32
const BOB_SHARE := 0.028

@export var walkers: Array[TownWalker]

var _seconds := 0.0


func _process(delta: float) -> void:
	_seconds += delta
	queue_redraw()


func _draw() -> void:
	for walker in walkers:
		_draw_walker(walker)


func _draw_walker(walker: TownWalker) -> void:
	var stretch := walker.get_stretch(_seconds)
	var turn := -1.0 if walker.is_returning(_seconds) else 1.0
	var width := walker.height * walker.texture.get_width() / walker.texture.get_height()
	var bob := absf(sin(stretch * STEPS_PER_PIXEL)) * walker.height * BOB_SHARE
	var corner := Vector2(walker.from + stretch - width * 0.5, walker.feet - walker.height - bob)
	var depth := walker.distance / SCENE_DEPTH
	draw_texture_rect(
		walker.texture,
		Rect2(corner, Vector2(width * turn, walker.height)),
		false,
		Color(depth, depth, depth).linear_to_srgb()
	)
