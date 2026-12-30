extends UniqueEffect

const FLAME_COUNT := 8
const FLAME_HEIGHT := 1.7
const FLAME_WIDTH := 0.17
const FLAME_LEAN := -0.45
const FLAME_RING_RATIO := 0.6
const PULSE_INTERVAL := 0.25
const FLAME_MATERIAL: ShaderMaterial = preload("res://assets/materials/flame_spikes.tres")
const EMBER_MATERIAL: ShaderMaterial = preload("res://assets/materials/embers.tres")

@export var radius: float = 1.1
@export var spacing: float = 0.8
@export var burning_seconds: float = 3.0
@export var burn_damage_per_second: float = 2.5
@export var burn_duration: float = 1.5
@export var flame_color: Color = Color(1.0, 0.5, 0.12, 0.9)
@export var glow_color: Color = Color(1.0, 0.42, 0.06, 0.5)

var _places: Dictionary[Vector3, float] = {}
var _is_dashing: bool = false
var _last_place: Vector3 = Vector3.INF
var _until_pulse: float = 0.0
var _flames := SpikeMesh.create_ring(FLAME_COUNT, FLAME_HEIGHT, FLAME_WIDTH, FLAME_LEAN)


func _ready() -> void:
	_hero.connect("dash_state_changed", _on_dash_state_changed)


func get_burning_places() -> Array[Vector3]:
	return _places.keys()


func _on_dash_state_changed(is_ready: bool) -> void:
	_is_dashing = not is_ready
	_last_place = Vector3.INF


func _physics_process(delta: float) -> void:
	if _is_dashing:
		_lay_fire()
	_until_pulse -= delta
	if _until_pulse <= 0.0:
		_until_pulse = PULSE_INTERVAL
		_burn_enemies()


func _lay_fire() -> void:
	_is_dashing = is_zero_approx(_hero.call("get_dash_charge"))
	if global_position.distance_to(_last_place) < spacing:
		return
	_last_place = global_position
	_places[global_position] = burning_seconds
	var flames := FadingEffect.new()
	flames.mesh = _flames
	flames.color = flame_color
	flames.look = FLAME_MATERIAL
	flames.rotation.y = randf() * TAU
	_show(flames, _area(radius) * FLAME_RING_RATIO)
	var embers := WeaponEffects.sector(0.0, FULL_CIRCLE, glow_color)
	embers.look = EMBER_MATERIAL
	_show(embers, _area(radius))


func _show(effect: FadingEffect, size: float) -> void:
	effect.scale = Vector3.ONE * size
	effect.duration = burning_seconds
	_place_on_floor(effect, global_position)


func _burn_enemies() -> void:
	for place: Vector3 in _places.keys():
		_places[place] -= PULSE_INTERVAL
		if _places[place] <= 0.0:
			_places.erase(place)
			continue
		for enemy in EnemyTargeting.find_in_radius(get_tree(), place, _area(radius)):
			enemy.call("apply_burn", _scaled_damage(burn_damage_per_second), burn_duration)
