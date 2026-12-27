extends Control
class_name DashIndicator

const RING_WIDTH := 6.0
const RING_POINTS := 48
const ICON_RATIO := 0.62
const FULL_CHARGE := 1.0
const BACK_COLOR := Color(0.05, 0.047, 0.075, 0.75)
const SHADE_COLOR := Color(0.02, 0.02, 0.04, 0.65)
const RING_BACK_COLOR := Color(0.24, 0.23, 0.31, 0.9)
const CHARGING_COLOR := Color(0.37, 0.72, 0.85)
const READY_COLOR := Color(1.0, 0.86, 0.45)
const PULSE_SCALE := 1.2
const PULSE_SECONDS := 0.25

@export var icon: Texture2D = null

var _charge: float = FULL_CHARGE


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("get_dash_charge"):
		show_charge(player.call("get_dash_charge"))


func show_charge(charge: float) -> void:
	if is_equal_approx(charge, _charge):
		return
	_charge = charge
	if is_ready():
		_pulse()
	queue_redraw()


func is_ready() -> bool:
	return _charge >= FULL_CHARGE


func _draw() -> void:
	var center := size * 0.5
	var radius := minf(center.x, center.y) - RING_WIDTH * 0.5
	if icon != null:
		var icon_size := size * ICON_RATIO
		draw_circle(center, radius, BACK_COLOR)
		draw_texture_rect(icon, Rect2(center - icon_size * 0.5, icon_size), false)
	if is_ready():
		draw_arc(center, radius, 0.0, TAU, RING_POINTS, READY_COLOR, RING_WIDTH, true)
		return
	var start := -PI * 0.5
	var end := start + TAU * _charge
	draw_circle(center, radius, SHADE_COLOR)
	draw_arc(center, radius, 0.0, TAU, RING_POINTS, RING_BACK_COLOR, RING_WIDTH, true)
	if _charge > 0.0:
		draw_arc(center, radius, start, end, RING_POINTS, CHARGING_COLOR, RING_WIDTH, true)


func _pulse() -> void:
	pivot_offset = size * 0.5
	scale = Vector2.ONE * PULSE_SCALE
	create_tween().tween_property(self, "scale", Vector2.ONE, PULSE_SECONDS)
