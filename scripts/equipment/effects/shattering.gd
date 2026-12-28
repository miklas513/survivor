extends UniqueEffect

const LAUNCH_HEIGHT := 0.8

@export var splinter_scene: PackedScene
@export var chance: float = 0.25
@export var pause: float = 0.35
@export var splinter_count: int = 5
@export var enemies_per_splinter: int = 1
@export var damage: float = 14.0

var _pause_left: float = 0.0


func _ready() -> void:
	add_to_group("kill_listeners")


func _physics_process(delta: float) -> void:
	_pause_left = maxf(0.0, _pause_left - delta)


func on_enemy_killed(place: Vector3) -> void:
	if _pause_left > 0.0 or randf() >= chance:
		return
	_pause_left = pause
	_shatter.call_deferred(place)


func _shatter(place: Vector3) -> void:
	var turn := randf() * TAU
	for index in splinter_count:
		var angle := turn + TAU * float(index) / float(splinter_count)
		_launch_splinter(place, Vector3.FORWARD.rotated(Vector3.UP, angle))


func _launch_splinter(place: Vector3, direction: Vector3) -> void:
	var splinter := splinter_scene.instantiate() as PiercingProjectile
	splinter.damage = _scaled_damage(damage)
	splinter.hits_left = enemies_per_splinter
	_get_world().add_child(splinter)
	splinter.global_position = Vector3(place.x, LAUNCH_HEIGHT, place.z)
	splinter.launch(direction)
