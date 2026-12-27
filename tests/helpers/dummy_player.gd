extends Node3D
## Test double for the player exposing the properties/signals other systems query.

signal health_changed(current: float, maximum: float)

var health: float = 100.0
var max_health: float = 100.0
var move_speed: float = 6.0
var damage_mult: float = 1.0
var attack_speed_mult: float = 1.0
var pickup_radius_mult: float = 1.0
var rare_drop_mult: float = 1.0
var healing_mult: float = 1.0
var critical_chance: float = 0.0
var armor: float = 0.0

var damage_taken: float = 0.0
var bonuses: Array = []


func _ready() -> void:
	add_to_group("player")
	health_changed.emit(health, max_health)


func take_damage(amount: float) -> void:
	damage_taken += amount
	health = maxf(0.0, health - amount)
	health_changed.emit(health, max_health)


func heal(amount: float) -> void:
	health = minf(max_health, health + amount)
	health_changed.emit(health, max_health)


func apply_stat_bonus(stat: StringName, value: float) -> void:
	bonuses.append([stat, value])
	match stat:
		&"max_health":
			max_health += value
			health += value
		&"move_speed":
			move_speed *= 1.0 + value
		&"damage_mult":
			damage_mult += value
		&"attack_speed_mult":
			attack_speed_mult += value
		&"pickup_radius":
			pickup_radius_mult += value
		&"rare_drop":
			rare_drop_mult += value
	health_changed.emit(health, max_health)


func try_dash() -> void:
	pass


func is_alive() -> bool:
	return health > 0.0
