extends Node3D
class_name GroundZone

const PULSE_INTERVAL := 0.25
const POISON_DURATION := 1.0
const ACTIVE_DISTANCE := 30.0

@export var radius: float = 2.0
@export var half_length: float = 0.0
@export var hero_speed_factor: float = 1.0
@export var hero_glide_acceleration: float = 0.0
@export var hero_damage_per_second: float = 0.0
@export var enemy_poison_per_second: float = 0.0
@export var enemy_speed_factor: float = 1.0

var _until_pulse: float = 0.0


func _physics_process(delta: float) -> void:
	_until_pulse -= delta
	if _until_pulse > 0.0 or not RunManager.run_active:
		return
	_until_pulse = PULSE_INTERVAL
	var hero := get_tree().get_first_node_in_group("player") as Node3D
	if hero == null or hero.global_position.distance_to(global_position) > ACTIVE_DISTANCE:
		return
	if covers(hero.global_position):
		_affect_hero(hero)
	if enemy_poison_per_second > 0.0 or enemy_speed_factor != 1.0:
		_affect_enemies()


func covers(place: Vector3) -> bool:
	var inside := to_local(place)
	var beyond_end := maxf(0.0, absf(inside.x) - half_length)
	return Vector2(beyond_end, inside.z).length() <= radius


func _affect_hero(hero: Node3D) -> void:
	if hero_speed_factor != 1.0:
		hero.call("slow_down", hero_speed_factor, PULSE_INTERVAL * 2.0)
	if hero_glide_acceleration > 0.0:
		hero.call("glide", hero_glide_acceleration, PULSE_INTERVAL * 2.0)
	if hero_damage_per_second > 0.0:
		hero.call("suffer", hero_damage_per_second * PULSE_INTERVAL)


func _affect_enemies() -> void:
	for enemy in EnemyTargeting.get_living_enemies(get_tree()):
		if not covers(enemy.global_position):
			continue
		if enemy_poison_per_second > 0.0:
			enemy.call("apply_poison", enemy_poison_per_second, POISON_DURATION)
		if enemy_speed_factor != 1.0 and enemy.has_method("slow_down"):
			enemy.call("slow_down", enemy_speed_factor, PULSE_INTERVAL * 2.0)
