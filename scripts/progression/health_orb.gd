extends MagnetPickup

@export var heal_fraction: float = 0.2
@export var lifetime: float = 60.0


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return
	super(delta)


func collect() -> void:
	AudioManager.play_sfx(&"crystal_pickup", -5.0)
	_player.call("heal", float(_player.get("max_health")) * heal_fraction)
	queue_free()


func _is_wanted() -> bool:
	return float(_player.get("health")) < float(_player.get("max_health"))


func _current_magnet_radius() -> float:
	return _magnet_radius_with_upgrades()
