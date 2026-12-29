extends PanelContainer
class_name CountBadge

const COLOR := Color(0.86, 0.2, 0.22)
const CORNER_RADIUS := 14
const SIDE_MARGIN := 10.0
const FONT_SIZE := 16

var _label := CardBuilder.create_label("", FONT_SIZE)


func _init() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = COLOR
	style.set_corner_radius_all(CORNER_RADIUS)
	style.content_margin_left = SIDE_MARGIN
	style.content_margin_right = SIDE_MARGIN
	add_theme_stylebox_override("panel", style)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)


func show_count(count: int) -> void:
	show_text("%d neu" % count)
	visible = count > 0


func show_text(text: String) -> void:
	_label.text = text


func get_text() -> String:
	return _label.text
