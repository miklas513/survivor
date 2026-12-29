extends VBoxContainer
class_name UpgradeOverview

const SECTION_NAMES := {UpgradeDefinition.WEAPON: "Waffen", UpgradeDefinition.PASSIVE: "Passiv"}
const COLUMN_GAP := 14
const SECTION_GAP := 28
const ROW_GAP := 5
const STEP_GAP := 4
const SECTION_FONT_SIZE := 20
const ROW_WIDTH := 350.0
const ICON_SIZE := Vector2(40.0, 40.0)
const STEP_SIZE := Vector2(22.0, 6.0)
const PARTNER_ICON_SIZE := Vector2(22.0, 22.0)
const NAME_FONT_SIZE := 17
const COUNT_FONT_SIZE := 15
const ULTRA_TEXT := "Ultra"
const OPEN_PREFIX := "noch"
const UNPICKED_COLOR := Color(1.0, 1.0, 1.0, 0.5)
const EMPTY_STEP_COLOR := Color(0.17, 0.15, 0.14)
const UNKNOWN_NAME := "???"
const UNKNOWN_ICON: Texture2D = preload("res://assets/icons/unknown.svg")

var _summary := Label.new()
var _sections := CardBuilder.create_row(SECTION_GAP)


func _ready() -> void:
	add_theme_constant_override("separation", COLUMN_GAP)
	_summary.theme_type_variation = &"SubtitleLabel"
	_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_summary)
	add_child(_sections)


static func describe_slots(system: Node) -> String:
	var parts: Array[String] = []
	for category: String in SECTION_NAMES:
		parts.append(_slot_text(system, category))
	return " · ".join(parts)


static func _slot_text(system: Node, category: String) -> String:
	var used: int = system.get_used_slots(category)
	return "%s %d/%d" % [SECTION_NAMES[category], used, system.get_slot_limit(category)]


func show_upgrades(system: Node) -> void:
	for section in _sections.get_children():
		section.free()
	for category: String in SECTION_NAMES:
		_sections.add_child(_create_section(system, category))
	var levels: Dictionary = system.get_levels()
	var picked: int = levels.values().reduce(
		func(sum: int, level: int) -> int: return sum + level, 0
	)
	_summary.text = "%d gewählt · noch %d wählbar" % [picked, system.get_remaining_picks()]


func get_summary() -> String:
	return _summary.text


func get_row_texts(category: String) -> Array[String]:
	var texts: Array[String] = []
	var section := _sections.get_child(SECTION_NAMES.keys().find(category))
	for row in section.get_children():
		var labels := row.find_children("*", "Label", true, false)
		texts.append(" | ".join(labels.map(func(label: Label) -> String: return label.text)))
	return texts.slice(1)


func _create_section(system: Node, category: String) -> Control:
	var section := CardBuilder.create_column(STEP_GAP)
	var title := _slot_text(system, category)
	var color: Color = UpgradeCard.CATEGORY_COLORS[category]
	section.add_child(CardBuilder.create_colored_label(title, SECTION_FONT_SIZE, color))
	for definition in _picked_first(system, category):
		section.add_child(_create_row(system, definition))
	return section


func _picked_first(system: Node, category: String) -> Array[UpgradeDefinition]:
	var sorted: Array[UpgradeDefinition] = system.definitions.filter(
		func(definition: UpgradeDefinition) -> bool: return definition.category == category
	)
	sorted.sort_custom(
		func(first: UpgradeDefinition, second: UpgradeDefinition) -> bool:
			var first_level: int = system.get_level(first.id)
			var second_level: int = system.get_level(second.id)
			if first_level != second_level:
				return first_level > second_level
			var first_known := SaveManager.is_discovered(first.id)
			if first_known != SaveManager.is_discovered(second.id):
				return first_known
			return first.display_name < second.display_name
	)
	return sorted


func _create_row(system: Node, definition: UpgradeDefinition) -> Control:
	var level: int = system.get_level(definition.id)
	var row := CardBuilder.create_row(COLUMN_GAP)
	row.custom_minimum_size.x = ROW_WIDTH
	if level == 0:
		row.modulate = UNPICKED_COLOR
	if _is_ultra_weapon(system, definition):
		var ultra: UltraWeaponDefinition = system.get_ultra(definition.id)
		row.add_child(_create_icon(ultra.icon, ICON_SIZE))
		row.add_child(_create_name_and_steps(definition, level, _create_ultra_name(ultra)))
		row.add_child(_create_counts(definition, level, ULTRA_TEXT))
		return row
	var remaining := _remaining_text(definition.max_level - level, system.can_pick(definition))
	var is_known := SaveManager.is_discovered(definition.id)
	row.add_child(_create_icon(definition.icon if is_known else UNKNOWN_ICON, ICON_SIZE))
	row.add_child(_create_name_and_steps(definition, level, _create_name(system, definition)))
	row.add_child(_create_counts(definition, level, remaining))
	return row


func _is_ultra_weapon(system: Node, definition: UpgradeDefinition) -> bool:
	return definition.category == UpgradeDefinition.WEAPON and system.is_ultra(definition.id)


func _create_ultra_name(ultra: UltraWeaponDefinition) -> Control:
	return CardBuilder.create_colored_label(
		ultra.display_name, NAME_FONT_SIZE, CardBuilder.ACCENT_COLOR
	)


func _create_name(system: Node, definition: UpgradeDefinition) -> Control:
	if not SaveManager.is_discovered(definition.id):
		return CardBuilder.create_label(UNKNOWN_NAME, NAME_FONT_SIZE)
	var line := CardBuilder.create_row(STEP_GAP * 2)
	line.add_child(CardBuilder.create_label(definition.display_name, NAME_FONT_SIZE))
	var ultra: UltraWeaponDefinition = system.get_known_ultra(definition.id)
	if ultra != null:
		var partner: UpgradeDefinition = system.get_definition(ultra.get_partner(definition.id))
		line.add_child(CardBuilder.create_label("+", NAME_FONT_SIZE))
		line.add_child(_create_icon(partner.icon, PARTNER_ICON_SIZE))
	return line


func _create_icon(icon: Texture2D, icon_size: Vector2) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = icon
	picture.custom_minimum_size = icon_size
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return picture


func _create_name_and_steps(
	definition: UpgradeDefinition, level: int, name_line: Control
) -> Control:
	var column := CardBuilder.create_column(ROW_GAP)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(name_line)
	var steps := CardBuilder.create_row(STEP_GAP)
	var color: Color = UpgradeCard.CATEGORY_COLORS.get(definition.category, UpgradeCard.DEFAULT_COLOR)
	for step in definition.max_level:
		var step_color := color if step < level else EMPTY_STEP_COLOR
		steps.add_child(CardBuilder.create_step(step_color, STEP_SIZE))
	column.add_child(steps)
	return column


func _create_counts(definition: UpgradeDefinition, level: int, state: String) -> Control:
	var column := CardBuilder.create_column(0)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	var level_text := "Stufe %d/%d" % [level, definition.max_level]
	var is_open := state.begins_with(OPEN_PREFIX)
	var state_color := CardBuilder.VALUE_COLOR if is_open else CardBuilder.ACCENT_COLOR
	column.add_child(CardBuilder.create_label(level_text, COUNT_FONT_SIZE))
	column.add_child(CardBuilder.create_colored_label(state, COUNT_FONT_SIZE, state_color))
	for label: Label in column.get_children():
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return column


func _remaining_text(remaining: int, can_pick: bool) -> String:
	if can_pick:
		return "%s %d" % [OPEN_PREFIX, remaining]
	return "Maximum" if remaining == 0 else "kein Platz"
