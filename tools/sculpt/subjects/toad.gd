extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const HIDE := Color(0.46, 0.22, 0.10)
const DARK_HIDE := Color(0.27, 0.15, 0.09)
const BELLY := Color(0.52, 0.40, 0.23)
const WART := Color(0.17, 0.09, 0.07)
const PUS := Color(0.74, 0.60, 0.26)
const GUM := Color(0.36, 0.08, 0.09)
const TOOTH := Color(0.78, 0.70, 0.50)
const CLAW := Color(0.13, 0.10, 0.09)
const HOLLOW := Color(0.05, 0.02, 0.02)
const EYE := Color(1.0, 0.66, 0.12)
const HIP_HEIGHT := 0.34
const LEG_SWING := 0.55
const WARTS: Array[Vector4] = [
	Vector4(0.16, 0.66, -0.02, 0.060), Vector4(-0.19, 0.64, -0.10, 0.068), Vector4(0.04, 0.68, -0.18, 0.074),
	Vector4(0.24, 0.55, -0.22, 0.056), Vector4(-0.10, 0.62, -0.32, 0.060), Vector4(-0.29, 0.50, -0.20, 0.050),
	Vector4(0.13, 0.55, -0.40, 0.048), Vector4(-0.05, 0.71, 0.05, 0.046), Vector4(0.31, 0.50, 0.00, 0.050),
]


func build(s: Sculpture) -> void:
	s.cell = 0.0135
	s.triangles = 1300
	for side in SIDES:
		_add_back_leg(s, side)
		_add_front_leg(s, side)
	s.bob_with_steps()
	_add_body(s)
	_add_head(s)


func get_look() -> Dictionary:
	return {"brightness": 1.6, "rim_strength": 0.7, "rim_color": Color(0.72, 0.74, 0.50), "eye_glow": 1.5}


func _add_body(s: Sculpture) -> void:
	s.paint(Surface.SKIN, HIDE, 0.95)
	s.melt(0.06)
	s.egg(Vector3(0.0, 0.40, -0.14), Vector3(0.345, 0.270, 0.360), Vector3(-16.0, 0.0, 0.0))
	s.egg(Vector3(0.0, 0.50, 0.08), Vector3(0.300, 0.190, 0.230))
	s.paint(Surface.SKIN, BELLY, 0.5)
	s.egg(Vector3(0.0, 0.27, 0.05), Vector3(0.300, 0.170, 0.290))
	s.melt(0.02)
	for index in WARTS.size():
		var wart := WARTS[index]
		s.paint(Surface.SKIN, WART if index % 3 != 1 else DARK_HIDE, 0.4)
		s.egg(Vector3(wart.x, wart.y - 0.02, wart.z), Vector3.ONE * wart.w)
		if index % 3 == 0:
			s.paint(Surface.BONE, PUS)
			s.egg(Vector3(wart.x, wart.y + wart.w * 0.62, wart.z), Vector3.ONE * wart.w * 0.52)
	s.melt(0.0)
	s.paint(Surface.BONE, CLAW.lightened(0.22))
	for spike in 5:
		var root := Vector3(0.015 * sin(spike * 2.0), 0.665 - 0.018 * spike * spike * 0.5, 0.02 - 0.115 * spike)
		s.limb(root - Vector3(0.0, 0.03, 0.0), root + Vector3(0.0, 0.115 - 0.010 * spike, -0.075), 0.026, 0.003)


func _add_head(s: Sculpture) -> void:
	s.refine(1.3)
	s.paint(Surface.SKIN, HIDE, 0.95)
	s.melt(0.035)
	s.egg(Vector3(0.0, 0.545, 0.265), Vector3(0.275, 0.120, 0.200))
	s.paint(Surface.SKIN, HIDE.darkened(0.25), 0.7)
	s.egg(Vector3(0.0, 0.360, 0.270), Vector3(0.255, 0.125, 0.195))
	s.paint(Surface.SKIN, BELLY, 0.6)
	s.egg(Vector3(0.0, 0.265, 0.275), Vector3(0.170, 0.125, 0.140))
	s.paint(Surface.SKIN, HIDE.darkened(0.15), 0.5)
	s.melt(0.022)
	for side in SIDES:
		s.egg(Vector3(0.155 * side, 0.665, 0.215), Vector3(0.082, 0.078, 0.086))
		s.limb(Vector3(0.080 * side, 0.690, 0.285), Vector3(0.235 * side, 0.745, 0.225), 0.036, 0.034)
	s.melt(0.006)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		s.egg(Vector3(0.0, 0.455, 0.400), Vector3(0.235, 0.042, 0.150))
		for side in SIDES:
			s.egg(Vector3(0.205 * side, 0.415, 0.345), Vector3(0.060, 0.040, 0.110), Vector3(0.0, 0.0, -34.0 * side))
		for side in SIDES:
			s.egg(Vector3(0.166 * side, 0.655, 0.292), Vector3(0.040, 0.030, 0.036))
			s.egg(Vector3(0.040 * side, 0.590, 0.458), Vector3(0.012, 0.012, 0.024))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, EYE)
	for side in SIDES:
		s.egg(Vector3(0.166 * side, 0.652, 0.268), Vector3(0.030, 0.021, 0.022))
	s.paint(Surface.SKIN, GUM, 0.3)
	s.path([Vector3(0.05, 0.435, 0.370), Vector3(0.09, 0.420, 0.480), Vector3(0.11, 0.300, 0.520)], [0.056, 0.048, 0.016], 0.42, Vector3.UP)
	s.paint(Surface.BONE, TOOTH)
	for tooth in 7:
		var across := 0.058 * (tooth - 3)
		var ahead := 0.445 - across * across * 1.9
		s.limb(Vector3(across, 0.492, ahead), Vector3(across, 0.438 - 0.018 * (tooth % 2), ahead + 0.008), 0.014, 0.002)
	for side in SIDES:
		s.limb(Vector3(0.115 * side, 0.415, 0.425), Vector3(0.128 * side, 0.515, 0.450), 0.020, 0.003)
	s.refine(1.0)


func _add_front_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, LEG_SWING * side, 0.16)
	s.paint(Surface.SKIN, HIDE.darkened(0.12), 0.5)
	s.melt(0.025)
	s.limb(Vector3(0.270 * side, 0.400, 0.120), Vector3(0.410 * side, 0.235, 0.120), 0.105, 0.066)
	s.limb(Vector3(0.410 * side, 0.235, 0.120), Vector3(0.375 * side, 0.050, 0.265), 0.064, 0.044)
	_add_toes(s, Vector3(0.375 * side, 0.034, 0.275), side * 0.35, 0.150)
	s.stop_moving()


func _add_back_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, -LEG_SWING * side, -0.26)
	s.paint(Surface.SKIN, HIDE.darkened(0.08), 0.6)
	s.melt(0.03)
	s.limb(Vector3(0.230 * side, 0.300, -0.300), Vector3(0.440 * side, 0.375, -0.060), 0.150, 0.092)
	s.paint(Surface.SKIN, DARK_HIDE, 0.5)
	s.limb(Vector3(0.440 * side, 0.370, -0.060), Vector3(0.430 * side, 0.080, -0.330), 0.085, 0.050)
	s.limb(Vector3(0.430 * side, 0.080, -0.330), Vector3(0.450 * side, 0.040, -0.130), 0.050, 0.044)
	_add_toes(s, Vector3(0.450 * side, 0.034, -0.120), side * 0.55, 0.170)
	s.stop_moving()


func _add_toes(s: Sculpture, foot: Vector3, turn: float, length: float) -> void:
	s.melt(0.010)
	for toe in 3:
		var angle := turn + 0.55 * (toe - 1)
		var way := Vector3(sin(angle), 0.0, cos(angle))
		s.paint(Surface.SKIN, DARK_HIDE, 0.4)
		s.limb(foot, foot + way * length, 0.034, 0.024)
		s.paint(Surface.BONE, CLAW)
		s.limb(foot + way * length, foot + way * (length + 0.070) - Vector3.UP * 0.018, 0.019, 0.003)
	s.melt(0.0)
