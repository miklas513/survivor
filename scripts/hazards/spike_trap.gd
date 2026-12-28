extends Node3D

enum Phase { ARMED, WARNING, OUT, RESTING }

const NEXT_PHASE := {
	Phase.ARMED: Phase.WARNING,
	Phase.WARNING: Phase.OUT,
	Phase.OUT: Phase.RESTING,
	Phase.RESTING: Phase.ARMED,
}
const HIDDEN_HEIGHT := -1.1
const WARNING_HEIGHT := -0.75
const MOVE_SECONDS := 0.08

@export var radius: float = 1.7
@export var warning_seconds: float = 0.8
@export var out_seconds: float = 0.7
@export var rest_seconds: float = 2.0

var _phase: Phase = Phase.ARMED
var _phase_left: float = 0.0

@onready var _spikes: Node3D = $Spikes
@onready var _warning: DangerCircle = $DangerCircle
@onready var _blast: Blast = $Blast


func _ready() -> void:
	_spikes.position.y = HIDDEN_HEIGHT


func _physics_process(delta: float) -> void:
	if _phase == Phase.ARMED:
		if _is_hero_inside():
			_begin(NEXT_PHASE[_phase])
		return
	_phase_left -= delta
	if _phase == Phase.WARNING:
		_warning.show_progress(1.0 - _phase_left / warning_seconds)
	if _phase_left <= 0.0:
		_begin(NEXT_PHASE[_phase])


func get_phase() -> Phase:
	return _phase


func _begin(phase: Phase) -> void:
	_phase = phase
	match phase:
		Phase.WARNING:
			_phase_left = warning_seconds
			_move_spikes(WARNING_HEIGHT)
		Phase.OUT:
			_phase_left = out_seconds
			_warning.hide()
			_move_spikes(0.0)
			_blast.explode()
		Phase.RESTING:
			_phase_left = rest_seconds
			_move_spikes(HIDDEN_HEIGHT)


func _move_spikes(height: float) -> void:
	create_tween().tween_property(_spikes, "position:y", height, MOVE_SECONDS)


func _is_hero_inside() -> bool:
	var hero := get_tree().get_first_node_in_group("player") as Node3D
	if hero == null:
		return false
	var offset := hero.global_position - global_position
	return Vector2(offset.x, offset.z).length() <= radius
