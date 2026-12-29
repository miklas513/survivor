extends HBoxContainer

signal slot_chosen(slot_id: StringName)

const ALL_SLOTS := &""
const BUTTON_SIZE := Vector2(50.0, 46.0)
const VARIATION := &"SlotButton"
const ICON_WIDTH := 30


func show_slots(slots: Array[EquipmentSlotDefinition]) -> void:
	var group := ButtonGroup.new()
	var all := _create_button(ALL_SLOTS, group)
	all.text = "Alle"
	all.button_pressed = true
	for slot in slots:
		var button := _create_button(slot.id, group)
		button.icon = slot.icon
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.tooltip_text = slot.display_name
		button.add_theme_constant_override("icon_max_width", ICON_WIDTH)


func _create_button(slot_id: StringName, group: ButtonGroup) -> Button:
	var button := CardBuilder.create_button(BUTTON_SIZE)
	button.theme_type_variation = VARIATION
	button.toggle_mode = true
	button.button_group = group
	button.pressed.connect(slot_chosen.emit.bind(slot_id))
	add_child(button)
	return button
