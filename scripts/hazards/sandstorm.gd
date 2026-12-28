extends CanvasLayer

enum Phase { CALM, WARNING, STORM }

const FADE_SECONDS := 0.8
const WARNING_STRENGTH := 0.35
const STRENGTH_PARAMETER := &"shader_parameter/strength"

@export var calm_seconds: float = 35.0
@export var warning_seconds: float = 3.0
@export var storm_seconds: float = 10.0
@export var wind_speed: float = 2.6

var _phase: Phase = Phase.CALM
var _phase_left: float = 0.0
var _direction: Vector3 = Vector3.RIGHT

@onready var _sand: ColorRect = $Sand
@onready var _warning: Label = $Warning


func _ready() -> void:
	_phase_left = calm_seconds
	_warning.hide()
	_sand.material.set(STRENGTH_PARAMETER, 0.0)


func _physics_process(delta: float) -> void:
	if not RunManager.run_active:
		return
	_phase_left -= delta
	if _phase_left <= 0.0:
		_begin_next_phase()


func get_phase() -> Phase:
	return _phase


func _begin_next_phase() -> void:
	match _phase:
		Phase.CALM:
			_begin(Phase.WARNING, warning_seconds)
			_direction = Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
			_sand.material.set("shader_parameter/direction", Vector2(_direction.x, _direction.z))
			_fade_to(WARNING_STRENGTH)
		Phase.WARNING:
			_begin(Phase.STORM, storm_seconds)
			_blow(_direction * wind_speed)
			_fade_to(1.0)
		Phase.STORM:
			_begin(Phase.CALM, calm_seconds)
			_blow(Vector3.ZERO)
			_fade_to(0.0)


func _begin(phase: Phase, seconds: float) -> void:
	_phase = phase
	_phase_left = seconds
	_warning.visible = phase == Phase.WARNING


func _blow(wind: Vector3) -> void:
	var hero := get_tree().get_first_node_in_group("player")
	if hero != null:
		hero.set("wind", wind)


func _fade_to(strength: float) -> void:
	create_tween().tween_property(
		_sand.material, NodePath(STRENGTH_PARAMETER), strength, FADE_SECONDS
	)
