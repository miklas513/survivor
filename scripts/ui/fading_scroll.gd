extends ScrollContainer
class_name FadingScroll

const FADE_LENGTH := 34.0


func _ready() -> void:
	follow_focus = true
	clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	var bar := get_v_scroll_bar()
	bar.value_changed.connect(queue_redraw.unbind(1))
	bar.changed.connect(queue_redraw)
	get_tree().node_added.connect(_let_drags_through)
	for node in find_children("*", "PanelContainer", true, false):
		_let_drags_through(node)


func _draw() -> void:
	var bar := get_v_scroll_bar()
	var top := get_fade(bar.value)
	var bottom := get_fade(bar.max_value - bar.page - bar.value)
	_draw_band(0.0, top, 0.0, 1.0)
	_draw_band(top, size.y - bottom, 1.0, 1.0)
	_draw_band(size.y - bottom, size.y, 1.0, 0.0)


static func get_fade(hidden_length: float) -> float:
	return clampf(hidden_length, 0.0, FADE_LENGTH)


func _let_drags_through(node: Node) -> void:
	if node is PanelContainer and is_ancestor_of(node):
		(node as PanelContainer).mouse_filter = Control.MOUSE_FILTER_PASS


func _draw_band(from: float, to: float, from_alpha: float, to_alpha: float) -> void:
	if to <= from:
		return
	var upper := Color(Color.WHITE, from_alpha)
	var lower := Color(Color.WHITE, to_alpha)
	draw_polygon(
		[Vector2(0.0, from), Vector2(size.x, from), Vector2(size.x, to), Vector2(0.0, to)],
		[upper, upper, lower, lower]
	)
