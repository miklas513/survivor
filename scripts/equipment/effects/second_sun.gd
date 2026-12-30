extends UniqueEffect

const RAY_COUNT := 16
const RAY_HEIGHT := 0.12
const RAY_WIDTH := 0.07
const RAY_LEAN := 0.35
const GROW_FROM := 0.5
const SHOW_SECONDS := 0.9
const FLAME_MATERIAL: ShaderMaterial = preload("res://assets/materials/flame_spikes.tres")

@export var revival_health: float = 35.0
@export var radius: float = 5.0
@export var damage: float = 80.0
@export var ray_color: Color = Color(1.0, 0.85, 0.35, 0.95)
@export var glow_color: Color = Color(1.0, 0.7, 0.2, 0.6)

var _rays := SpikeMesh.create_ring(RAY_COUNT, RAY_HEIGHT, RAY_WIDTH, RAY_LEAN)


func _ready() -> void:
	_hero.set("revival_health", revival_health)
	_hero.connect("revived", _shine)


func _shine() -> void:
	_damage_around(_area(radius), _scaled_damage(damage))
	AudioManager.play_sfx(&"quest_complete", -2.0)
	var rays := FadingEffect.new()
	rays.mesh = _rays
	rays.color = ray_color
	rays.look = FLAME_MATERIAL
	_show(rays)
	_show(WeaponEffects.sector(0.0, FULL_CIRCLE, glow_color))


func _show(effect: FadingEffect) -> void:
	effect.scale = Vector3.ONE * _area(radius)
	effect.grow_from = GROW_FROM
	effect.duration = SHOW_SECONDS
	_place_on_floor(effect, global_position)
