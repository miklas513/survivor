extends Node3D
class_name GoalBeacon

const BEAM_COLOR_PARAMETER := &"beam_color"
const RING_COLOR_PARAMETER := &"ring_color"
const ICON_WIDTH := 1.15

@export var icon: Texture2D
@export var color: Color = Color.WHITE
@export var light_radius: float = 7.0

@onready var _beam: MeshInstance3D = $Beam
@onready var _ring: MeshInstance3D = $Ring
@onready var _badge: Sprite3D = $Badge
@onready var _icon_sprite: Sprite3D = $Icon


func _ready() -> void:
	show_as(icon, color)


func show_as(new_icon: Texture2D, new_color: Color) -> void:
	icon = new_icon
	color = new_color
	_beam.set_instance_shader_parameter(BEAM_COLOR_PARAMETER, color)
	_ring.set_instance_shader_parameter(RING_COLOR_PARAMETER, color)
	_badge.modulate = color
	_icon_sprite.texture = icon
	if icon != null:
		_icon_sprite.pixel_size = ICON_WIDTH / icon.get_width()
