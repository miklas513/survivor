extends RefCounted
class_name LayoutCheck

const SMALLEST_TOUCH_TARGET := Vector2(46.0, 40.0)
const VIEW_SIZES: Array[Vector2i] = [
	Vector2i(1280, 720),
	Vector2i(1600, 720),
	Vector2i(1680, 720),
	Vector2i(1280, 960),
]
const PIECE_TYPES: Array[String] = ["Label", "BaseButton", "HSlider", "ProgressBar"]


static func find_problems(page: Node, view_size: Vector2i) -> Array[String]:
	var problems: Array[String] = []
	problems.append_array(_find_small_buttons(page))
	problems.append_array(_find_cut_labels(page, view_size))
	problems.append_array(find_overlaps(_get_pieces(page)))
	return problems


static func find_overlaps(pieces: Array[Control]) -> Array[String]:
	var problems: Array[String] = []
	for index in pieces.size():
		var area := pieces[index].get_global_rect().grow(-1.0)
		for other: Control in pieces.slice(index + 1):
			var is_same_page := _get_scroll(pieces[index]) == _get_scroll(other)
			if _belong_together(pieces[index], other) or not is_same_page:
				continue
			if area.intersects(other.get_global_rect().grow(-1.0)):
				problems.append("%s covers %s" % [pieces[index], other])
	return problems


static func _belong_together(piece: Control, other: Control) -> bool:
	if piece.is_ancestor_of(other) or other.is_ancestor_of(piece):
		return true
	return piece.get_parent() is BoxContainer and piece.get_parent() == other.get_parent()


static func _find_small_buttons(page: Node) -> Array[String]:
	var problems: Array[String] = []
	for button: Button in page.find_children("*", "Button", true, false):
		var target := button.size
		var is_big := target.x >= SMALLEST_TOUCH_TARGET.x and target.y >= SMALLEST_TOUCH_TARGET.y
		if button.is_visible_in_tree() and not is_big:
			problems.append("%s is hard to touch" % button.name)
	return problems


static func _find_cut_labels(page: Node, view_size: Vector2i) -> Array[String]:
	var problems: Array[String] = []
	for label: Label in page.find_children("*", "Label", true, false):
		var area := label.get_global_rect()
		var is_inside := area.position.x >= 0.0 and area.end.x <= view_size.x
		if label.is_visible_in_tree() and not is_inside:
			problems.append("'%s' is cut off" % label.text)
	return problems


static func _get_pieces(page: Node) -> Array[Control]:
	var pieces: Array[Control] = []
	for type in PIECE_TYPES:
		for piece: Control in page.find_children("*", type, true, false):
			if piece.is_visible_in_tree():
				pieces.append(piece)
	return pieces


static func _get_scroll(piece: Node) -> Node:
	while piece != null and not piece is ScrollContainer:
		piece = piece.get_parent()
	return piece
