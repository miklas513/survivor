extends HFlowContainer
class_name ItemComparison

const WORSE_COLOR := Color(1.0, 0.48, 0.42)
const FONT_SIZE := 14
const GAP := 10


func _init(changes: Dictionary[StringName, float], catalog: EquipmentCatalog) -> void:
	name = "Comparison"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("h_separation", GAP)
	add_theme_constant_override("v_separation", 0)
	var gain := catalog.rate(changes)
	if gain > EquipmentAdvisor.NOTICEABLE:
		_add_part("Besser:", CardBuilder.SUCCESS_COLOR)
	elif gain < -EquipmentAdvisor.NOTICEABLE:
		_add_part("Schwächer:", WORSE_COLOR)
	else:
		_add_part("Gleich gut", CardBuilder.HINT_COLOR)
	for stat in changes:
		var color := CardBuilder.SUCCESS_COLOR if changes[stat] > 0.0 else WORSE_COLOR
		_add_part(catalog.get_stat(stat).describe_change(changes[stat]), color)


func _add_part(text: String, color: Color) -> void:
	add_child(CardBuilder.create_colored_label(text, FONT_SIZE, color))
