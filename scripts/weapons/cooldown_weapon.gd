extends AutoWeapon
class_name CooldownWeapon

const UNLOCK_DELAY := 0.25
const RETARGET_DELAY := 0.1

var _cooldown: float = UNLOCK_DELAY


func _process(delta: float) -> void:
	if not _unlocked or not RunManager.run_active:
		return

	_cooldown -= delta
	if _cooldown <= 0.0:
		_cooldown = _attack_interval() if _attack() else RETARGET_DELAY


func _attack() -> bool:
	push_error("CooldownWeapon: %s does not implement _attack()" % name)
	return false
