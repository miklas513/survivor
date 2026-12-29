extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const RADIUS := 1.5
const SHARDS := 15
const ROCK := Color(0.21, 0.20, 0.22)
const GLASS := Color(0.14, 0.13, 0.17)

var glow := Color.WHITE


func build(s: Sculpture) -> void:
	s.cell = 0.026
	s.triangles = 900
	for shard in SHARDS:
		var angle := TAU * shard / SHARDS + 0.12 * sin(shard * 3.1)
		var out := Vector3(cos(angle), 0.0, sin(angle))
		var is_tall := shard % 5 == 0
		var root := out * (RADIUS + 0.06 * sin(shard * 1.9)) - Vector3.UP * 0.06
		s.paint(Surface.STONE, ROCK, 0.35)
		s.block(root + Vector3.UP * 0.12, Vector3(0.34, 0.26, 0.52), Vector3(10.0 * sin(shard * 2.0), -rad_to_deg(angle), 14.0), 0.75, 0.03)
		s.paint(Surface.CRYSTAL, GLASS)
		var tall := 1.05 if is_tall else 0.34 + 0.14 * sin(shard * 2.3)
		var tip := root + Vector3.UP * tall - out * tall * 0.30
		s.blade(root, tip, 0.26, 0.17, out, 0.6)
		if is_tall:
			s.paint(Surface.GLOW, glow)
			s.limb(root.lerp(tip, 0.25) - out * 0.085, root.lerp(tip, 0.75) - out * 0.045, 0.026, 0.005)


func get_look() -> Dictionary:
	return {"brightness": 1.5, "rim_strength": 0.7, "rim_color": Color(0.58, 0.56, 0.68), "eye_glow": 1.6}
