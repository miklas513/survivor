extends Node

const TOUCH_CONTROLS_SCENE := preload("res://scenes/ui/touch_controls.tscn")

var _controls: CanvasLayer = null


func _ready() -> void:
	SaveManager.data["touch_controls_on_desktop"] = false
	add_child(TOUCH_CONTROLS_SCENE.instantiate())
	await get_tree().process_frame
	await get_tree().process_frame

	_controls = get_tree().get_first_node_in_group("touch_controls") as CanvasLayer
	if _controls == null:
		_fail("touch controls were not added")
		return

	var is_mobile := OS.has_feature("mobile")
	_check(_controls.visible == is_mobile, "overlay is only visible on mobile")
	_check(
		_controls.is_processing_unhandled_input() == is_mobile, "overlay only takes input on mobile"
	)

	SaveManager.data["touch_controls_on_desktop"] = true
	var enabled: CanvasLayer = TOUCH_CONTROLS_SCENE.instantiate()
	add_child(enabled)
	_check(enabled.visible, "setting shows the overlay on desktop")
	_check(enabled.is_processing_unhandled_input(), "setting enables overlay input on desktop")
	enabled.free()

	_check_safe_area()
	var visible := get_viewport().get_visible_rect().size
	_send_touch(0, true, Vector2(4.0, 4.0))
	var joystick := _controls.get_node("Root/Joystick") as Control
	var rect := joystick.get_global_rect()
	_check(
		rect.position.x >= -0.5 and rect.position.y >= -0.5, "joystick clamps to the top-left edge"
	)
	_check(
		rect.end.x <= visible.x + 0.5 and rect.end.y <= visible.y + 0.5, "joystick stays on screen"
	)
	_send_touch(0, false, Vector2(4.0, 4.0))

	_send_touch(0, true, Vector2(300.0, 300.0))
	_send_drag(0, Vector2(520.0, 300.0))
	var output: Vector2 = _controls.get("joystick_output")
	_check(output.x > 0.95 and absf(output.y) < 0.05, "drag maps to horizontal output")
	_check(output.length() <= 1.0001, "joystick output is normalized")
	_send_drag(0, Vector2(900.0, 900.0))
	_check(
		absf(_controls.get("joystick_output").length() - 1.0) < 0.001, "output clamps at full tilt"
	)
	_send_touch(0, false, Vector2(900.0, 900.0))
	_check(_controls.get("joystick_output") == Vector2.ZERO, "release resets output")

	_send_touch(0, true, Vector2(visible.x * 0.75, visible.y * 0.5))
	_check(
		_controls.get("joystick_output") == Vector2.ZERO,
		"right-half touches do not start the joystick"
	)
	_send_touch(0, false, Vector2(visible.x * 0.75, visible.y * 0.5))

	print("TEST_TOUCH_CONTROLS OK")
	get_tree().quit()


func _check_safe_area() -> void:
	_check(
		ProjectSettings.get_setting("display/window/stretch/aspect", "") == "expand",
		"project uses expand stretch"
	)
	var full := SafeArea.calculate_insets(
		Rect2i(0, 0, 1280, 720), Vector2i(1280, 720), Vector2(1280, 720)
	)
	_check(full == Vector4.ZERO, "full-screen safe area has no insets")

	var side_notch := (
		SafeArea
		. calculate_insets(
			Rect2i(80, 0, 1200, 720),
			Vector2i(1280, 720),
			Vector2(640, 360),
		)
	)
	_check(is_equal_approx(side_notch.x, 40.0), "side notch scales to viewport pixels")
	_check(is_equal_approx(side_notch.z, 0.0), "side notch keeps the right edge")

	var bottom_bar := (
		SafeArea
		. calculate_insets(
			Rect2i(0, 0, 1280, 680),
			Vector2i(1280, 720),
			Vector2(1280, 720),
		)
	)
	_check(is_equal_approx(bottom_bar.w, 40.0), "bottom inset is reported")

	var invalid := SafeArea.calculate_insets(Rect2i(), Vector2i.ZERO, Vector2(1280, 720))
	_check(invalid == Vector4.ZERO, "invalid safe area is ignored")


func _send_touch(index: int, pressed: bool, position: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.pressed = pressed
	event.position = position
	_controls.call("_unhandled_input", event)


func _send_drag(index: int, position: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = position
	_controls.call("_unhandled_input", event)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	push_error("TEST_TOUCH_CONTROLS FAILED: " + message)
	get_tree().quit(1)
