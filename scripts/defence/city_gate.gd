extends DefenceTarget
class_name CityGate

const GATE_GROUP := &"city_gate"
const DEFEAT_TITLE := "Das Tor ist gefallen"
const BEACON_SCENE := preload("res://scenes/events/goal_beacon.tscn")
const ALARM_SECONDS := 4.0

@export var alarm_icon: Texture2D
@export var alarm_color: Color = Color(1.0, 0.55, 0.2)

var _beacon: GoalBeacon = null
var _alarm_left: float = 0.0


func _ready() -> void:
	super()
	add_to_group(GATE_GROUP)
	damaged.connect(_raise_alarm)
	fallen.connect(_lose)


func _process(delta: float) -> void:
	_alarm_left -= delta
	if _beacon != null and _alarm_left <= 0.0:
		_beacon.queue_free()
		_beacon = null


func _raise_alarm() -> void:
	_alarm_left = ALARM_SECONDS
	if _beacon != null:
		return
	_beacon = BEACON_SCENE.instantiate() as GoalBeacon
	_beacon.icon = alarm_icon
	_beacon.color = alarm_color
	add_child(_beacon)
	AudioManager.play_sfx(&"enemy_die", -2.0)


func _lose() -> void:
	if not RunManager.run_active:
		return
	RunManager.defeat_title = DEFEAT_TITLE
	RunManager.end_run(false)
