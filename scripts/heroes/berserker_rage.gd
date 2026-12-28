extends Node

@export var max_damage_bonus: float = 0.6

var _granted_bonus: float = 0.0

@onready var _hero := get_parent()


func _ready() -> void:
	_hero.connect("health_changed", _on_health_changed)


func _on_health_changed(current: float, maximum: float) -> void:
	var missing := 1.0 - clampf(current / maxf(1.0, maximum), 0.0, 1.0)
	var bonus := max_damage_bonus * missing
	_hero.call("apply_stat_bonus", &"damage_mult", bonus - _granted_bonus)
	_granted_bonus = bonus
