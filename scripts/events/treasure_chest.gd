extends Node3D
class_name TreasureChest

signal opened

const LID_OPEN_ANGLE := deg_to_rad(-110.0)
const OPENING_SECONDS := 0.5
const REMAIN_SECONDS := 1.5
const GUARDED_COLOR := Color(0.60, 0.58, 0.55)

var definition: TreasureDefinition

var _guards: Array[ChestGuard] = []
var _guard_total: int = 0

@onready var _circle: ChargeCircle = $ChargeCircle
@onready var _beacon: GoalBeacon = $GoalBeacon
@onready var _lid: Node3D = $Lid
@onready var _guard_label: Label3D = $GuardLabel


func _ready() -> void:
	_beacon.show_as(definition.goal.icon, definition.goal.color)
	_circle.set_color(GUARDED_COLOR)
	_circle.set_physics_process(false)
	_circle.charged.connect(_open)


func _physics_process(_delta: float) -> void:
	var hero := get_tree().get_first_node_in_group("player") as Node3D
	if hero == null:
		return
	var distance := hero.global_position.distance_to(global_position)
	if distance <= definition.wake_distance:
		_wake_guards()
	elif distance > definition.give_up_distance:
		_send_guards_back()


func add_guard(enemy: Node3D) -> void:
	var guard := ChestGuard.new(enemy)
	enemy.add_child(guard)
	guard.disturbed.connect(_wake_guards)
	enemy.connect("died", _on_guard_died.bind(guard))
	_guards.append(guard)
	_guard_total += 1
	_show_guard_count()


func get_guards() -> Array[Node3D]:
	var enemies: Array[Node3D] = []
	for guard in _guards:
		enemies.append(guard.get_enemy())
	return enemies


func _wake_guards() -> void:
	for guard in _guards:
		if not guard.is_awake():
			guard.wake()


func _send_guards_back() -> void:
	for guard in _guards:
		if guard.is_awake() and not guard.is_in_view():
			guard.return_to_post()


func _on_guard_died(guard: ChestGuard) -> void:
	_guards.erase(guard)
	_show_guard_count()
	_wake_guards()
	if _guards.is_empty():
		_unlock()


func _show_guard_count() -> void:
	_guard_label.text = "Wächter %d/%d" % [_guard_total - _guards.size(), _guard_total]


func _unlock() -> void:
	_guard_label.text = "Öffnen"
	_guard_label.modulate = definition.goal.color
	_circle.set_color(definition.goal.color)
	_circle.set_physics_process(true)
	AudioManager.play_sfx(&"level_up", -6.0)


func _open() -> void:
	set_physics_process(false)
	remove_from_group("treasure_chests")
	_beacon.queue_free()
	_circle.queue_free()
	_guard_label.hide()
	var tween := create_tween()
	(
		tween
		. tween_property(_lid, "rotation:x", LID_OPEN_ANGLE, OPENING_SECONDS)
		. set_trans(Tween.TRANS_BACK)
		. set_ease(Tween.EASE_OUT)
	)
	tween.tween_interval(REMAIN_SECONDS)
	tween.tween_callback(queue_free)
	opened.emit()
