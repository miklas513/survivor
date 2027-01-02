extends RefCounted

const CleanHero := preload("res://tools/sculpt/parts/clean_hero.gd")
const SIZE := CleanHero.SIZE
const HIP_HEIGHT := CleanHero.HIP_HEIGHT
const SHOULDER_HEIGHT := CleanHero.SHOULDER_HEIGHT
const LEG_SWING := CleanHero.LEG_SWING
const ARM_SWING := CleanHero.ARM_SWING
const STAFF_ARM_SHARE := 0.35
const SHADER := CleanHero.SHADER
const OUTLINE := CleanHero.OUTLINE
const BAKE_LOOK := CleanHero.BAKE_LOOK

const HAT := Vector3(0.0, 1.275, -0.01)
const HAT_TILT := Vector3(-19.0, 0.0, 6.0)
const STAFF_BOTTOM := Vector3(0.40, 0.06, 0.46)
const STAFF_TOP := Vector3(0.53, 1.24, 0.26)
const GRIP_SHARE := 0.52


static func get_hat_up() -> Vector3:
	return Basis.from_euler(HAT_TILT * PI / 180.0).y


static func get_staff_point(share: float) -> Vector3:
	return STAFF_BOTTOM.lerp(STAFF_TOP, share)


static func get_shoulder(side: float) -> Vector3:
	return Vector3(0.2 * side, 0.78, 0.0)


static func get_elbow(side: float) -> Vector3:
	return Vector3(0.35, 0.69, 0.10) if side > 0.0 else Vector3(-0.37, 0.63, 0.02)


static func get_wrist(side: float) -> Vector3:
	return get_staff_point(GRIP_SHARE) + Vector3(-0.09, 0.01, -0.09) if side > 0.0 else Vector3(-0.49, 0.47, 0.11)


static func get_hand(side: float) -> Vector3:
	return get_staff_point(GRIP_SHARE) if side > 0.0 else Vector3(-0.53, 0.38, 0.15)


static func get_cuff_turn(side: float) -> Vector3:
	var along := (get_hand(side) - get_wrist(side)).normalized()
	return Basis(Quaternion(Vector3.UP, along)).get_euler() * 180.0 / PI
