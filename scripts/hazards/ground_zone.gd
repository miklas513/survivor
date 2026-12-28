extends Node3D
class_name GroundZone

const PULSE_INTERVAL := 0.25
const POISON_DURATION := 1.0
const ACTIVE_DISTANCE := 30.0

@export var radius: float = 2.0
@export var hero_speed_factor: float = 1.0
@export var hero_damage_per_second: float = 0.0
@export var enemy_poison_per_second: float = 0.0

var _until_pulse: float = 0.0


func _physics_process(delta: float) -> void:
	_until_pulse -= delta
	if _until_pulse > 0.0 or not RunManager.run_active:
		return
	_until_pulse = PULSE_INTERVAL
	var hero := get_tree().get_first_node_in_group("player") as Node3D
	if hero == null or _distance_to(hero) > ACTIVE_DISTANCE:
		return
	if _distance_to(hero) <= radius * scale.x:
		_affect_hero(hero)
	if enemy_poison_per_second > 0.0:
		_poison_enemies()


func _affect_hero(hero: Node3D) -> void:
	if hero_speed_factor < 1.0:
		hero.call("slow_down", hero_speed_factor, PULSE_INTERVAL * 2.0)
	if hero_damage_per_second > 0.0:
		hero.call("suffer", hero_damage_per_second * PULSE_INTERVAL)


func _poison_enemies() -> void:
	for enemy in EnemyTargeting.find_in_radius(get_tree(), global_position, radius * scale.x):
		enemy.call("apply_poison", enemy_poison_per_second, POISON_DURATION)


func _distance_to(other: Node3D) -> float:
	var offset := other.global_position - global_position
	offset.y = 0.0
	return offset.length()
