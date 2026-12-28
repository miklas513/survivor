extends Node3D
class_name Shrine

signal claimed(definition: ShrineDefinition)

const GEM_TURN_SPEED := 1.2

var definition: ShrineDefinition

@onready var _circle: ChargeCircle = $ChargeCircle
@onready var _gem: MeshInstance3D = $Gem
@onready var _beacon: GoalBeacon = $GoalBeacon


func _ready() -> void:
	_circle.set_color(definition.color)
	_circle.charged.connect(_on_charged)
	var material := _gem.material_override.duplicate() as StandardMaterial3D
	material.albedo_color = definition.color
	material.emission = definition.color
	_gem.material_override = material
	_beacon.show_as(definition.icon, definition.color)


func _process(delta: float) -> void:
	_gem.rotate_y(GEM_TURN_SPEED * delta)


func _on_charged() -> void:
	claimed.emit(definition)
	queue_free()
