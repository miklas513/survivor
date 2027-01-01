extends HBoxContainer
class_name MaterialStock

var _materials := MaterialCatalog.new()
var _amounts: Dictionary[StringName, MaterialAmount] = {}


func _ready() -> void:
	for definition in _materials.definitions:
		var amount := MaterialAmount.new(definition.icon, "", definition.color)
		_amounts[definition.id] = amount
		add_child(amount)
	refresh()


func refresh() -> void:
	for id in _amounts:
		_amounts[id].show_text(str(SavedMaterials.get_amount(id)))
