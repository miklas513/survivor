extends Node3D
class_name LootDrop

signal landed
signal collected

const BEAM_COLOR_PARAMETER := &"beam_color"
const RING_COLOR_PARAMETER := &"ring_color"
const STRENGTH_PARAMETER := &"strength"
const FALL_SECONDS := 0.7
const REST_SECONDS := 1.2
const FLIGHT_SECONDS := 0.45
const START_HEIGHT := 1.6
const REST_HEIGHT := 1.1
const ARC_HEIGHT := 2.6
const FLIGHT_ARC_HEIGHT := 1.2
const LANDING_DISTANCE := 2.2
const ICON_WIDTH := 1.5

@export var icon: Texture2D
@export var color: Color = Color.WHITE

var _hero: Node3D = null

@onready var _beam: MeshInstance3D = $Beam
@onready var _ground_ring: MeshInstance3D = $GroundRing
@onready var _item: Node3D = $Item
@onready var _halo: Sprite3D = $Item/Halo
@onready var _icon: Sprite3D = $Item/Icon


func _ready() -> void:
	_beam.set_instance_shader_parameter(BEAM_COLOR_PARAMETER, color)
	_halo.modulate = color
	_icon.texture = icon
	_icon.pixel_size = ICON_WIDTH / icon.get_width()
	_show_light(0.0)


func fall(origin: Vector3, hero: Node3D, angle: float) -> void:
	_hero = hero
	var to_hero := hero.global_position - origin
	to_hero.y = 0.0
	var direction := to_hero.normalized() if not to_hero.is_zero_approx() else Vector3.BACK
	var landing := origin + direction.rotated(Vector3.UP, angle) * LANDING_DISTANCE
	landing.y = 0.0
	global_position = landing
	var start := origin - landing
	start.y = START_HEIGHT
	var tween := create_tween()
	tween.tween_method(_move_in_arc.bind(start, ARC_HEIGHT), 0.0, 1.0, FALL_SECONDS)
	tween.tween_callback(_land)
	tween.tween_method(_show_light, 0.0, 1.0, FLIGHT_SECONDS)
	tween.tween_interval(REST_SECONDS)
	tween.tween_callback(_fly_to_hero)


func _move_in_arc(share: float, start: Vector3, height: float) -> void:
	var place := start.lerp(Vector3.UP * REST_HEIGHT, share)
	_item.position = place + Vector3.UP * sin(share * PI) * height


func _land() -> void:
	AudioManager.play_sfx(&"quest_complete", -2.0)
	landed.emit()


func _show_light(strength: float) -> void:
	_beam.set_instance_shader_parameter(STRENGTH_PARAMETER, strength)
	_ground_ring.set_instance_shader_parameter(RING_COLOR_PARAMETER, Color(color, strength))


func _fly_to_hero() -> void:
	var tween := create_tween()
	tween.set_parallel()
	tween.tween_method(_show_light, 1.0, 0.0, FLIGHT_SECONDS)
	(
		tween
		. tween_method(_approach_hero.bind(_item.global_position), 0.0, 1.0, FLIGHT_SECONDS)
		. set_ease(Tween.EASE_IN)
	)
	tween.chain().tween_callback(_collect)


func _approach_hero(share: float, start: Vector3) -> void:
	if not is_instance_valid(_hero):
		return
	var goal := _hero.global_position + Vector3.UP * REST_HEIGHT
	var lift := Vector3.UP * sin(share * PI) * FLIGHT_ARC_HEIGHT
	_item.global_position = start.lerp(goal, share) + lift


func _collect() -> void:
	AudioManager.play_sfx(&"crystal_pickup", -4.0)
	collected.emit()
	queue_free()
