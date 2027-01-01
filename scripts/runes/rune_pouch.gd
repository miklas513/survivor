extends RefCounted
class_name RunePouch

const SAVE_KEY := "runes"


static func get_amount(rune_id: StringName) -> int:
	return int(SaveManager.data.get(SAVE_KEY, {}).get(String(rune_id), 0))


static func add(rune_id: StringName, amount: int) -> void:
	if amount <= 0:
		push_error("RunePouch: cannot add %d of %s" % [amount, rune_id])
		return
	_set_amount(rune_id, get_amount(rune_id) + amount)


static func take(rune_id: StringName) -> bool:
	var owned := get_amount(rune_id)
	if owned <= 0:
		return false
	_set_amount(rune_id, owned - 1)
	return true


static func _set_amount(rune_id: StringName, amount: int) -> void:
	var amounts: Dictionary = SaveManager.data.get(SAVE_KEY, {}).duplicate()
	amounts[String(rune_id)] = amount
	SaveManager.data[SAVE_KEY] = amounts
