extends VBoxContainer
class_name UpgradeOverview

const COLUMN_COUNT := 2
const COLUMN_GAP := 14
const ROW_GAP := 8
const ROW_WIDTH := 350.0
const ICON_SIZE := Vector2(40.0, 40.0)
const STEP_SIZE := Vector2(22.0, 6.0)
const NAME_FONT_SIZE := 17
const COUNT_FONT_SIZE := 15
const UNPICKED_COLOR := Color(1.0, 1.0, 1.0, 0.5)

var _summary := Label.new()
var _grid := GridContainer.new()


func _ready() -> void:
	add_theme_constant_override("separation", COLUMN_GAP)
	_summary.theme_type_variation = &"SubtitleLabel"
	_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_summary)
	_grid.columns = COLUMN_COUNT
	_grid.add_theme_constant_override("h_separation", COLUMN_GAP * 2)
	_grid.add_theme_constant_override("v_separation", ROW_GAP)
	add_child(_grid)


func show_upgrades(definitions: Array[UpgradeDefinition], levels: Dictionary) -> void:
	for row in _grid.get_children():
		row.free()
	var picked := 0
	var remaining := 0
	for definition in _picked_first(definitions, levels):
		var level: int = levels.get(definition.id, 0)
		picked += level
		remaining += definition.max_level - level
		_grid.add_child(_create_row(definition, level))
	_summary.text = "%d gewählt · noch %d wählbar" % [picked, remaining]


func get_summary() -> String:
	return _summary.text


func get_row_texts() -> Array[String]:
	var texts: Array[String] = []
	for row in _grid.get_children():
		var labels := row.find_children("*", "Label", true, false)
		texts.append(" | ".join(labels.map(func(label: Label) -> String: return label.text)))
	return texts


func _picked_first(
	definitions: Array[UpgradeDefinition], levels: Dictionary
) -> Array[UpgradeDefinition]:
	var sorted := definitions.duplicate()
	sorted.sort_custom(
		func(first: UpgradeDefinition, second: UpgradeDefinition) -> bool:
			var first_level: int = levels.get(first.id, 0)
			var second_level: int = levels.get(second.id, 0)
			if first_level != second_level:
				return first_level > second_level
			return first.display_name < second.display_name
	)
	return sorted


func _create_row(definition: UpgradeDefinition, level: int) -> Control:
	var row := CardBuilder.create_row(COLUMN_GAP)
	row.custom_minimum_size.x = ROW_WIDTH
	if level == 0:
		row.modulate = UNPICKED_COLOR
	row.add_child(_create_icon(definition.icon))
	row.add_child(_create_name_and_steps(definition, level))
	row.add_child(_create_counts(definition, level))
	return row


func _create_icon(icon: Texture2D) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = icon
	picture.custom_minimum_size = ICON_SIZE
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return picture


func _create_name_and_steps(definition: UpgradeDefinition, level: int) -> Control:
	var column := CardBuilder.create_column(ROW_GAP)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(CardBuilder.create_label(definition.display_name, NAME_FONT_SIZE))
	var steps := CardBuilder.create_row(ROW_GAP / 2)
	var color: Color = UpgradeCard.CATEGORY_COLORS.get(definition.category, UpgradeCard.FRAME_COLOR)
	for step in definition.max_level:
		var step_color := color if step < level else UpgradeCard.EMPTY_STEP_COLOR
		steps.add_child(CardBuilder.create_step(step_color, STEP_SIZE))
	column.add_child(steps)
	return column


func _create_counts(definition: UpgradeDefinition, level: int) -> Control:
	var column := CardBuilder.create_column(0)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	var remaining := definition.max_level - level
	var level_text := "Stufe %d/%d" % [level, definition.max_level]
	var remaining_text := "noch %d" % remaining if remaining > 0 else "Maximum"
	var remaining_color := CardBuilder.VALUE_COLOR if remaining > 0 else CardBuilder.ACCENT_COLOR
	column.add_child(CardBuilder.create_label(level_text, COUNT_FONT_SIZE))
	column.add_child(
		CardBuilder.create_colored_label(remaining_text, COUNT_FONT_SIZE, remaining_color)
	)
	for label: Label in column.get_children():
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return column
