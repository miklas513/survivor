extends Node3D

const START_OFFSET := Vector3(3.0, 10.0, -3.0)
const FALL_DURATION := 0.4
const SPIN := Vector3(5.0, 3.0, 0.0)

@export var blast_color: Color = Color(0.56, 0.47, 0.92, 0.6)

var damage: float = 1.0
var blast_radius: float = 2.4


func fall_on(place: Vector3) -> void:
	global_position = place + START_OFFSET
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "global_position", place, FALL_DURATION)
	tween.tween_property(self, "rotation", SPIN, FALL_DURATION)
	tween.chain().tween_callback(_strike)


func _strike() -> void:
	for enemy in EnemyTargeting.find_in_radius(get_tree(), global_position, blast_radius):
		enemy.call("take_damage", damage)
	Breakable.hit_all_near(get_tree(), global_position, blast_radius)
	get_parent().add_child(WeaponEffects.blast(global_position, blast_radius, blast_color))
	queue_free()
