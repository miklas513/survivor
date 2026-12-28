extends UniqueEffect

@export var twin_scene: PackedScene
@export var pause: float = 5.0

var _pause_left: float = 0.0


func _ready() -> void:
	_hero.connect("dash_state_changed", _on_dash_state_changed)


func _physics_process(delta: float) -> void:
	_pause_left = maxf(0.0, _pause_left - delta)


func _on_dash_state_changed(is_ready: bool) -> void:
	if is_ready or _pause_left > 0.0:
		return
	_pause_left = pause
	_call_twin()


func _call_twin() -> void:
	var twin := twin_scene.instantiate() as Node3D
	var hero_body := _hero.get_node("Body") as MeshInstance3D
	twin.set("master", _hero)
	(twin.get_node("Body") as MeshInstance3D).mesh = hero_body.mesh
	_get_world().add_child(twin)
	twin.global_position = global_position
	twin.rotation.y = hero_body.global_rotation.y
