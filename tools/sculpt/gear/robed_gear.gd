extends "res://tools/sculpt/gear/gear_recipe.gd"


func _init() -> void:
	shoulder_height = 1.42
	leg_swing = 0.5
	arm_swing = 0.32
	knee_bend = 0.0
	staff_share = 0.35
	torso = Vector3(0.0, 1.17, 0.025)
	torso_radii = Vector3(0.180, 0.165, 0.150)
	shoulder = Vector3(0.235, 1.43, 0.0)
	shoulder_radii = Vector3(0.122, 0.078, 0.128)
	elbow = Vector3(0.300, 1.10, 0.04)
	wrist = Vector3(0.314, 1.050, 0.145)
	bracer_radii = Vector2(0.090, 0.108)
	pendant = Vector3(0.0, 1.205, 0.182)
	collar_radii = Vector2(0.155, 0.165)


func add_boots() -> void:
	add_shoes()


func add_staff_rings(places: Array[Vector3], radius: float) -> void:
	on_arm(1.0, staff_share)
	for place in places:
		_s.hoop(place, Vector2.ONE * radius, 0.012)
