extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const SIZE := 1.12
const TRIANGLES := 5600
const HIP_HEIGHT := 0.55
const SHOULDER_HEIGHT := 0.78
const LEG_SWING := 0.5
const ARM_SWING := 0.3
const SHADER := "creature_clean"
const OUTLINE := "res://assets/materials/clean_outline.tres"
const BAKE_LOOK := {"shade_strength": 0.14, "saturation": 1.0, "mud_height": 0.001}
const GOLD := Color("f0b23c")
const SKIN := Color("e0a87c")
const CHEEK := Color("e88a70")
const LEATHER := Color("5a3626")
const DARK := Color("1c1430")
const WHITE := Color("fffdf8")
const MOUTH := Color("5e1f28")
const HEAD := Vector3(0.0, 1.06, 0.05)
const HEAD_RADII := Vector3(0.285, 0.25, 0.265)


func get_shader() -> String:
	return SHADER


func get_outline() -> String:
	return OUTLINE


func get_bake_look() -> Dictionary:
	return BAKE_LOOK


func start(s: Sculpture) -> void:
	s.cell = 0.0125
	s.triangles = TRIANGLES
	s.texture_size = 512
	s.scale_everything(SIZE)


func add_head(s: Sculpture, skin: Color, brow: Color) -> void:
	s.paint(Surface.VOID, skin)
	s.egg(HEAD, HEAD_RADII)
	s.egg(Vector3(0.0, 1.015, 0.325), Vector3(0.042, 0.038, 0.042))
	for side in SIDES:
		s.paint(Surface.VOID, CHEEK)
		s.egg(Vector3(0.158 * side, 0.975, 0.262), Vector3(0.046, 0.032, 0.030))
		s.paint(Surface.VOID, DARK)
		s.egg(Vector3(0.100 * side, 1.065, 0.290), Vector3(0.046, 0.064, 0.034))
		s.paint(Surface.VOID, WHITE)
		s.egg(Vector3(0.100 * side + 0.014, 1.090, 0.317), Vector3(0.018, 0.021, 0.012))
		s.paint(Surface.VOID, brow)
		s.path(
			[Vector3(0.056 * side, 1.172, 0.298), Vector3(0.105 * side, 1.182, 0.286), Vector3(0.156 * side, 1.148, 0.264)],
			[0.013, 0.019, 0.010]
		)


func add_smile(s: Sculpture) -> void:
	s.paint(Surface.VOID, MOUTH)
	s.path(
		[Vector3(-0.082, 0.958, 0.277), Vector3(-0.045, 0.928, 0.276), Vector3(0.0, 0.918, 0.276), Vector3(0.045, 0.928, 0.276), Vector3(0.082, 0.958, 0.277)],
		[0.008, 0.012, 0.014, 0.012, 0.008]
	)
