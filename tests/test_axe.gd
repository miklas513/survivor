extends Node3D

const AXE_SCENES: Array[PackedScene] = [
	preload("res://scenes/weapons/axe_projectile.tscn"),
	preload("res://scenes/weapons/ultra/giant_axe.tscn"),
]
const HERO_SPEEDS: Array[float] = [0.0, 6.0, 9.0, 12.0]
const LONGEST_FLIGHT := 1.7
const CATCH_RANGE := 1.6
const THROW_HEIGHT := 1.2

var _failures: Array[String] = []
var _flights_left: int = 0


func _ready() -> void:
	for scene in AXE_SCENES:
		for hero_speed in HERO_SPEEDS:
			for direction: Vector3 in [Vector3.FORWARD, Vector3.BACK]:
				_flights_left += 1
				_check_flight(scene, hero_speed, direction)
	while _flights_left > 0:
		await get_tree().physics_frame
	if _failures.is_empty():
		print("TEST_AXE OK")
	else:
		push_error("TEST_AXE FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)


func _check_flight(scene: PackedScene, hero_speed: float, direction: Vector3) -> void:
	var hero := Node3D.new()
	add_child(hero)
	var axe := scene.instantiate() as PiercingProjectile
	axe.position = Vector3.UP * THROW_HEIGHT
	add_child(axe)
	axe.set("_thrower", hero)
	axe.launch(direction)
	var seconds := 0.0
	var distance := 0.0
	while is_instance_valid(axe):
		var offset := axe.global_position - hero.global_position
		distance = Vector2(offset.x, offset.z).length()
		await get_tree().physics_frame
		var delta := get_physics_process_delta_time()
		seconds += delta
		hero.global_position += Vector3.FORWARD * hero_speed * delta
	if distance > CATCH_RANGE or seconds > LONGEST_FLIGHT:
		_failures.append("hero %d m/s: %.1f s, %.1f m" % [hero_speed, seconds, distance])
	_flights_left -= 1
