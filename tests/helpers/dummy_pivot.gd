extends Node3D
## Test double for the weapon pivot: tracks weapon level without firing.

var _weapon_level: int = 1


func upgrade_weapon() -> int:
	_weapon_level += 1
	return _weapon_level


func get_weapon_level() -> int:
	return _weapon_level
