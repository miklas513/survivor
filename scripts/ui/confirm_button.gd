extends Button
class_name ConfirmButton

signal confirmed

const DOUBLE_TAP_MSEC := 400
const RESET_SECONDS := 4.0

var question: String = "Sicher?"

var _caption: String = ""
var _asked_at: int = 0
var _reset_timer := Timer.new()


func _init() -> void:
	_reset_timer.one_shot = true
	_reset_timer.wait_time = RESET_SECONDS
	_reset_timer.timeout.connect(_withdraw)
	add_child(_reset_timer)
	pressed.connect(_on_pressed)


func is_asking() -> bool:
	return not _reset_timer.is_stopped()


func _on_pressed() -> void:
	if not is_asking():
		_ask()
	elif Time.get_ticks_msec() - _asked_at >= DOUBLE_TAP_MSEC:
		confirmed.emit()


func _ask() -> void:
	_caption = text
	text = question
	_asked_at = Time.get_ticks_msec()
	_reset_timer.start()


func _withdraw() -> void:
	text = _caption
