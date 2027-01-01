extends PanelContainer
class_name MaterialCounter

const TEXT_COLOR := Color(0.95, 0.9, 0.8)

var _pouch: MaterialPouch
var _amounts: Dictionary[StringName, MaterialAmount] = {}

@onready var _grid: GridContainer = $Margin/Grid


func _ready() -> void:
	visible = RunManager.map.is_expedition()
	for definition in MaterialCatalog.new().definitions:
		var amount := MaterialAmount.new(definition.icon, "0", TEXT_COLOR)
		amount.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_grid.add_child(amount)
		_amounts[definition.id] = amount
	_pouch = get_tree().get_first_node_in_group(MaterialPouch.GROUP) as MaterialPouch
	if _pouch != null:
		_pouch.changed.connect(_refresh)
		_refresh()


func get_amount(material_id: StringName) -> MaterialAmount:
	return _amounts.get(material_id)


func _refresh() -> void:
	for id in _amounts:
		_amounts[id].show_text(str(_pouch.get_amount(id)))
