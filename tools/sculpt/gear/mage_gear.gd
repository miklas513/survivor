extends "res://tools/sculpt/gear/gear_recipe.gd"

const CleanMage := preload("res://tools/sculpt/parts/clean_mage.gd")
const GOLD := Color("f0b23c")
const GILDED := Color(1.0, 1.0, 0.0, 0.0)


func _init() -> void:
	hip_height = CleanMage.HIP_HEIGHT
	knee_height = 0.0
	shoulder_height = CleanMage.SHOULDER_HEIGHT
	leg_swing = CleanMage.LEG_SWING
	knee_bend = 0.0
	arm_swing = CleanMage.ARM_SWING
	staff_share = CleanMage.STAFF_ARM_SHARE


func build(sculpture: Sculpture) -> void:
	sculpture.scale_everything(CleanMage.SIZE)
	super(sculpture)


func get_shader() -> String:
	return CleanMage.SHADER


func get_outline() -> String:
	return CleanMage.OUTLINE


func get_bake_look() -> Dictionary:
	return CleanMage.BAKE_LOOK


func add_helmet() -> void:
	var base := CleanMage.HAT
	start_gold(&"helmet", 260)
	_s.hoop(base + CleanMage.get_hat_up() * 0.085, Vector2(0.272, 0.272), 0.054, CleanMage.HAT_TILT)
	_s.egg(base + Vector3(0.0, 0.185, 0.278), Vector3(0.084, 0.106, 0.060))
	start_gem(&"helmet", 90)
	_s.egg(base + Vector3(0.0, 0.185, 0.322), Vector3(0.056, 0.074, 0.032))


func add_chest() -> void:
	start_gold(&"chest", 320)
	for side in SIDES:
		on_arm(side, _get_share(side))
		_s.egg(Vector3(0.235 * side, 0.800, 0.0), Vector3(0.130, 0.080, 0.130), Vector3(0.0, 0.0, -30.0 * side))
	start_gold(&"chest", 240)
	for side in SIDES:
		on_arm(side, _get_share(side))
		_s.hoop(Vector3(0.250 * side, 0.775, 0.0), Vector2(0.128, 0.128), 0.020, Vector3(0.0, 0.0, -30.0 * side))


func add_gloves() -> void:
	start_gold(&"gloves", 300)
	for side in SIDES:
		on_arm(side, _get_share(side))
		var wrist := CleanMage.get_wrist(side)
		var along := (CleanMage.get_hand(side) - wrist).normalized()
		_s.hoop(wrist + along * 0.03, Vector2.ONE * 0.116, 0.046, CleanMage.get_cuff_turn(side))


func add_boots() -> void:
	start_gold(&"boots", 220)
	for side in SIDES:
		on_leg(side)
		_s.egg(Vector3(0.181 * side, 0.104, 0.365), Vector3(0.106, 0.098, 0.085))


func add_amulet() -> void:
	start_gold(&"amulet", 110)
	_s.egg(Vector3(0.0, 0.665, 0.425), Vector3(0.068, 0.068, 0.034))
	start_gem(&"amulet", 70)
	_s.egg(Vector3(0.0, 0.665, 0.450), Vector3(0.046, 0.046, 0.026))


func add_weapon() -> void:
	start_gold(&"weapon", 200)
	on_arm(1.0, staff_share)
	for share: float in [0.70, 0.96]:
		_s.limb(CleanMage.get_staff_point(share), CleanMage.get_staff_point(share + 0.03), 0.066, 0.066)
	start_gem(&"weapon", 60)
	on_arm(1.0, staff_share)
	_s.egg(CleanMage.get_staff_point(0.975) + Vector3(0.0, 0.0, 0.058), Vector3(0.034, 0.038, 0.026))


func start_gold(slot: StringName, triangles: int) -> void:
	_start(slot, GILDED, triangles)
	_s.paint(Surface.VOID, GOLD)
