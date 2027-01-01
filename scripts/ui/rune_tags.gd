extends HFlowContainer
class_name RuneTags

const GAP := 10


func _init(runes: Array[RuneDefinition], catalog: EquipmentCatalog) -> void:
	name = "Runes"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("h_separation", GAP)
	add_theme_constant_override("v_separation", 0)
	for rune in runes:
		add_child(
			MaterialAmount.new(rune.icon, catalog.describe_rune(rune), CardBuilder.VALUE_COLOR)
		)
