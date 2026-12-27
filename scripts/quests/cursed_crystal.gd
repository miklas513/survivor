extends MagnetPickup

var _collected: bool = false


func collect() -> void:
	if _collected:
		return
	_collected = true
	AudioManager.play_sfx(&"crystal_pickup", -5.0)
	QuestManager.register_crystal_collected()
	queue_free()


func is_collected() -> bool:
	return _collected
