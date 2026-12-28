extends UniqueEffect

const HEART_HEIGHT := Vector3(0.0, 0.9, 0.0)
const HUNGRY_BELOW := 0.5
const SHOW_SECONDS := 0.45

@export var interval: float = 2.0
@export var hungry_interval: float = 1.0
@export var reach: float = 4.5
@export var damage: float = 16.0
@export var healing: float = 1.0
@export var blood_color: Color = Color(1.0, 0.12, 0.22, 0.95)

var _until_bite: float = 0.0


func _physics_process(delta: float) -> void:
	if not RunManager.run_active:
		return
	_until_bite -= delta
	if _until_bite <= 0.0:
		_try_bite()


func _try_bite() -> void:
	var victim := EnemyTargeting.find_nearest(self, _area(reach))
	if victim == null:
		return
	_until_bite = hungry_interval if _is_hungry() else interval
	var path := PackedVector3Array(
		[victim.global_position + HEART_HEIGHT, global_position + HEART_HEIGHT]
	)
	victim.call("take_damage", _scaled_damage(damage))
	_hero.call("heal", healing)
	var beam := WeaponEffects.lightning(path, blood_color)
	beam.duration = SHOW_SECONDS
	_get_world().add_child(beam)


func _is_hungry() -> bool:
	return float(_hero.get("health")) < float(_hero.get("max_health")) * HUNGRY_BELOW
