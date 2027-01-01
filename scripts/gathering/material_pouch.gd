extends Node
class_name MaterialPouch

signal changed

const GROUP := &"material_pouch"

var _gathered: Dictionary[StringName, int] = {}
var _has_unsaved: bool = false


func _ready() -> void:
	add_to_group(GROUP)
	RunManager.run_ended.connect(_on_run_finished)
	RunManager.run_won.connect(_on_run_won)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save()


func _exit_tree() -> void:
	_save()


func gather(material_id: StringName, amount: int) -> void:
	_gathered[material_id] = get_amount(material_id) + amount
	_has_unsaved = true
	SavedMaterials.stage(material_id, amount)
	changed.emit()


func get_amount(material_id: StringName) -> int:
	return _gathered.get(material_id, 0)


func get_gathered() -> Dictionary[StringName, int]:
	return _gathered.duplicate()


func _on_run_won(_stats: Dictionary) -> void:
	var reward := MaterialLoot.draw(
		MaterialLoot.DEFINITION.boss_amount, RunManager.map.material_weights
	)
	for material_id in reward:
		gather(material_id, ceili(reward[material_id] * RunManager.difficulty.material_mult))
	_save()


func _on_run_finished(_stats: Dictionary) -> void:
	_save()


func _save() -> void:
	if not _has_unsaved:
		return
	_has_unsaved = false
	SaveManager.save_game()
