extends CanvasLayer
## On-screen joystick and dash button. Works with touch and emulated mouse input.

const JOYSTICK_SIZE := 180.0
const KNOB_SIZE := 70.0
const KNOB_RADIUS := 55.0

@onready var _joystick: Control = $Root/Joystick
@onready var _knob: Panel = $Root/Joystick/Knob
@onready var _dash_button: Button = $Root/DashButton

## Normalized Vector2 (screen space, down is positive). Read by the player.
var joystick_output: Vector2 = Vector2.ZERO

var _active_touch: int = -1
var _center: Vector2 = Vector2.ZERO
var _home_position: Vector2 = Vector2.ZERO
var _home_captured: bool = false


func _ready() -> void:
	# Desktop plays with the keyboard unless the overlay is switched on in the settings.
	var enabled := is_mobile() or SaveManager.is_touch_controls_on_desktop()
	visible = enabled
	set_process_unhandled_input(enabled)

	_dash_button.pressed.connect(_on_dash_pressed)
	get_viewport().size_changed.connect(_capture_home)
	RunManager.leveled_up.connect(_on_run_interrupted)
	RunManager.run_ended.connect(_on_run_interrupted)
	call_deferred("_capture_home")


static func is_mobile() -> bool:
	# DisplayServer.is_touchscreen_available() is always true with emulate_touch_from_mouse.
	return OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")


func _process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player != null:
		player.set("joystick_input", joystick_output)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_begin_touch(touch.index, touch.position)
		elif touch.index == _active_touch:
			_end_touch()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _active_touch:
			_update_touch(drag.position)


func _capture_home() -> void:
	_home_position = _joystick.global_position
	_center = _home_position + Vector2(JOYSTICK_SIZE, JOYSTICK_SIZE) * 0.5
	_home_captured = true
	if _active_touch == -1:
		_reset_knob()


func _begin_touch(index: int, position: Vector2) -> void:
	if _active_touch != -1:
		return
	var half_width := get_viewport().get_visible_rect().size.x * 0.5
	if position.x >= half_width:
		return

	_active_touch = index
	_center = _clamped_center(position)
	_joystick.global_position = _center - Vector2(JOYSTICK_SIZE, JOYSTICK_SIZE) * 0.5
	_update_touch(position)


func _clamped_center(position: Vector2) -> Vector2:
	var half := JOYSTICK_SIZE * 0.5
	var visible := get_viewport().get_visible_rect().size
	return Vector2(
		clampf(position.x, half, maxf(half, visible.x * 0.5 - half)),
		clampf(position.y, half, maxf(half, visible.y - half))
	)


func _update_touch(position: Vector2) -> void:
	var offset := position - _center
	if offset.length() > KNOB_RADIUS:
		offset = offset.normalized() * KNOB_RADIUS

	joystick_output = offset / KNOB_RADIUS
	_knob.position = Vector2(JOYSTICK_SIZE - KNOB_SIZE, JOYSTICK_SIZE - KNOB_SIZE) * 0.5 + offset


func _end_touch() -> void:
	_active_touch = -1
	joystick_output = Vector2.ZERO
	if _home_captured:
		_joystick.global_position = _home_position
		_center = _home_position + Vector2(JOYSTICK_SIZE, JOYSTICK_SIZE) * 0.5
	_reset_knob()


func _reset_knob() -> void:
	_knob.position = Vector2(JOYSTICK_SIZE - KNOB_SIZE, JOYSTICK_SIZE - KNOB_SIZE) * 0.5


func _on_dash_pressed() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("try_dash"):
		player.call("try_dash")


func release() -> void:
	_end_touch()


func _on_run_interrupted(_arg: Variant) -> void:
	_end_touch()
