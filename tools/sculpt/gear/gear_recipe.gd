extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const PLATE := Color(0.95, 0.0, 0.0)
const TRIM := Color(1.0, 1.0, 0.0)
const GEM := Color(1.0, 0.0, 1.0)
const WORN_METAL := Color(0.80, 0.80, 0.80)
const BRIGHT_METAL := Color(0.92, 0.92, 0.92)

var hip_height := 0.92
var knee_height := 0.5
var shoulder_height := 1.43
var leg_swing := 0.6
var knee_bend := 0.75
var arm_swing := 0.32

var groups: Array[Dictionary] = []

var _s: Sculpture


func build(sculpture: Sculpture) -> void:
	_s = sculpture
	_s.cell = 0.0115
	_s.texture_size = 512
	add_helmet()
	add_chest()
	add_gloves()
	add_boots()
	add_amulet()
	add_weapon()


func add_helmet() -> void:
	push_error("gear_recipe: every hero needs an own helmet")


func add_chest() -> void:
	push_error("gear_recipe: every hero needs an own chest")


func add_gloves() -> void:
	push_error("gear_recipe: every hero needs own gloves")


func add_boots() -> void:
	push_error("gear_recipe: every hero needs own boots")


func add_amulet() -> void:
	push_error("gear_recipe: every hero needs an own amulet")


func add_weapon() -> void:
	push_error("gear_recipe: every hero needs an own weapon ornament")


func start_plate(slot: StringName, triangles: int) -> void:
	_start(slot, PLATE, triangles)
	_s.paint(Surface.METAL, WORN_METAL)


func start_trim(slot: StringName, triangles: int) -> void:
	_start(slot, TRIM, triangles)
	_s.paint(Surface.METAL, BRIGHT_METAL)


func start_gem(slot: StringName, triangles := 40) -> void:
	_start(slot, GEM, triangles)
	_s.paint(Surface.VOID, Color(0.8, 0.8, 0.8))


func on_arm(side: float, share := 1.0) -> void:
	_s.swing_from(shoulder_height, -arm_swing * side * share)


func on_leg(side: float) -> void:
	_s.swing_from(hip_height, leg_swing * side)


func on_shin(side: float) -> void:
	on_leg(side)
	_s.bend_from(knee_height, knee_bend * side)


func _start(slot: StringName, role: Color, triangles: int) -> void:
	_s.group = groups.size()
	_s.melt(0.0)
	_s.stop_moving()
	_s.bob_with_steps()
	groups.append({"slot": slot, "role": role, "triangles": triangles})
