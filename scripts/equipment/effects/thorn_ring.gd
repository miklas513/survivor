extends UniqueEffect

const THORN_COUNT := 14
const THORN_HEIGHT := 0.42
const THORN_WIDTH := 0.09
const THORN_LEAN := 0.18
const RING_INNER_RATIO := 0.35
const GROW_FROM := 0.75
const SHOW_SECONDS := 0.55
const THORN_MATERIAL: ShaderMaterial = preload("res://assets/materials/thorn_spikes.tres")

@export var radius: float = 3.2
@export var damage: float = 3.5
@export var pause: float = 2.0
@export var thorn_color: Color = Color(0.5, 0.8, 0.3, 0.95)
@export var ground_color: Color = Color(0.35, 0.75, 0.25, 0.45)

var _pause_left: float = 0.0
var _thorns := SpikeMesh.create_ring(THORN_COUNT, THORN_HEIGHT, THORN_WIDTH, THORN_LEAN)


func _ready() -> void:
	_hero.connect("struck", _burst)


func _physics_process(delta: float) -> void:
	_pause_left = maxf(0.0, _pause_left - delta)


func _burst() -> void:
	if _pause_left > 0.0:
		return
	_pause_left = pause
	_damage_around(_area(radius), _scaled_damage(damage))
	var thorns := FadingEffect.new()
	thorns.mesh = _thorns
	thorns.color = thorn_color
	thorns.look = THORN_MATERIAL
	_show(thorns)
	_show(WeaponEffects.sector(RING_INNER_RATIO, FULL_CIRCLE, ground_color))


func _show(effect: FadingEffect) -> void:
	effect.scale = Vector3.ONE * _area(radius)
	effect.grow_from = GROW_FROM
	effect.duration = SHOW_SECONDS
	_place_on_floor(effect, global_position)
