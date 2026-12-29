extends PanelContainer
class_name QuestNote

const OPEN_PAPER := Color.WHITE
const FADED_PAPER := Color(0.88, 0.85, 0.82)

var progress_label := CardBuilder.create_paragraph("", 16, Parchment.INK)
var status_label := CardBuilder.create_label("", 15)

var _seal := Parchment.create_seal()


func _init(definition: QuestDefinition, reward_text: String, number: int) -> void:
	name = "Quest_" + String(definition.id)
	theme_type_variation = Parchment.get_sheet(number)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var content := CardBuilder.create_column(4)
	content.add_child(_create_header(definition.title))
	content.add_child(_create_body(definition.description, reward_text))
	add_child(content)


func show_state(definition: QuestDefinition) -> void:
	progress_label.text = QuestManager.get_progress_text(definition)
	status_label.text = QuestManager.get_status_text(definition)
	status_label.add_theme_color_override("font_color", _get_status_ink(definition))
	_seal.visible = QuestManager.is_completed(definition)
	var is_waiting := not _seal.visible and not QuestManager.is_active(definition)
	self_modulate = FADED_PAPER if is_waiting else OPEN_PAPER


func _get_status_ink(definition: QuestDefinition) -> Color:
	if QuestManager.is_completed(definition):
		return Parchment.GREEN_INK
	if QuestManager.is_active(definition):
		return Parchment.RED_INK
	return Parchment.FADED_INK


func _create_header(title: String) -> HBoxContainer:
	var title_label := CardBuilder.create_colored_label(title, 22, Parchment.RED_INK)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.name = "StatusLabel"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var header := CardBuilder.create_row(20)
	header.add_child(title_label)
	header.add_child(status_label)
	return header


func _create_body(description: String, reward_text: String) -> HBoxContainer:
	progress_label.name = "ProgressLabel"
	var facts := CardBuilder.create_column(4)
	facts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	facts.add_child(CardBuilder.create_paragraph(description, 15, Parchment.INK))
	facts.add_child(progress_label)
	facts.add_child(CardBuilder.create_colored_label(reward_text, 14, Parchment.FADED_INK))
	var body := CardBuilder.create_row(12)
	body.add_child(facts)
	body.add_child(_seal)
	return body
