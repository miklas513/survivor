extends ProgressBar
class_name HealthBar

const LOW_SHARE := 0.3
const BEATS_PER_SECOND := 1.6
const HEART_GROWTH := 0.22
const ALARM_COLOR := Color(2.6, 0.75, 0.6)

@onready var _label: Label = $HPLabel
@onready var _heart: Control = $Heart


func _ready() -> void:
	set_process(false)


func _process(_delta: float) -> void:
	var seconds := Time.get_ticks_msec() / 1000.0
	_show_beat(absf(sin(seconds * PI * BEATS_PER_SECOND)))


func show_health(current: float, maximum: float) -> void:
	max_value = maximum
	value = current
	_label.text = "%d / %d" % [ceili(current), ceili(maximum)]
	set_process(is_low())
	if not is_low():
		_show_beat(0.0)


func is_low() -> bool:
	return value < max_value * LOW_SHARE


func _show_beat(strength: float) -> void:
	_heart.scale = Vector2.ONE * (1.0 + HEART_GROWTH * strength)
	self_modulate = Color.WHITE.lerp(ALARM_COLOR, strength)
