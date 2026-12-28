extends Resource
class_name UniqueItemDefinition

const RARITY := &"unique"

@export var id: StringName = &""
@export var display_name: String = ""
@export_multiline var flavour: String = ""
@export var boss_id: StringName = &""
@export var boss_name: String = ""
@export var slot: StringName = &""
@export var icon: Texture2D
@export var accent_color: Color = Color.WHITE
@export var sort_order: int = 0
@export var stats: Dictionary[StringName, float] = {}
@export_multiline var effect_text: String = ""
@export var effect_scene: PackedScene


func create_item() -> EquipmentItem:
	var item := EquipmentItem.new()
	item.unique_id = id
	restore(item)
	return item


func restore(item: EquipmentItem) -> void:
	item.slot = slot
	item.rarity = RARITY
	item.set_id = &""
	item.stats = stats.duplicate()
