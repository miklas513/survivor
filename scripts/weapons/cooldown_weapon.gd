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
		if _attack():
			_cooldown = _attack_interval()
			_show_attack()
		else:
			_cooldown = RETARGET_DELAY


func _show_attack() -> void:
	if _player.has_method("show_attack"):
		_player.call("show_attack", definition.id)


func _attack() -> bool:
	push_error("CooldownWeapon: %s does not implement _attack()" % name)
	return false
