extends Button
class_name UpgradeCard

const CATEGORY_LABELS := {"Weapon": "WAFFE", "Passive": "PASSIV"}
const REWARD_LABEL := "BONUS"
const CATEGORY_COLORS := {"Weapon": Color(0.95, 0.5, 0.22), "Passive": Color(0.33, 0.78, 0.7)}
const FRAME_COLOR := Color(0.62, 0.49, 0.22)
const FRAME_HIGHLIGHT_COLOR := Color(1.0, 0.86, 0.45)
const CARD_COLOR := Color(0.085, 0.08, 0.125)
const EMPTY_STEP_COLOR := Color(0.24, 0.23, 0.31)
const CARD_TINT := 0.07
const HOVER_TINT := 0.16
const MEDALLION_TINT := 0.22
const FRAME_WIDTH := 2
const HIGHLIGHT_FRAME_WIDTH := 4
const CORNER_RADIUS := 14
const STEP_SIZE := Vector2(26.0, 8.0)

var accent_color: Color = FRAME_COLOR

@onready var _icon: TextureRect = %Icon
@onready var _medallion: PanelContainer = %Medallion
@onready var _category_label: Label = %CategoryLabel
@onready var _name_label: Label = %NameLabel
@onready var _level_label: Label = %LevelLabel
@onready var _level_steps: HBoxContainer = %LevelSteps
@onready var _description_label: Label = %DescriptionLabel
@onready var _ultra_label: Label = %UltraLabel


func show_upgrade(upgrade: UpgradeDefinition, next_level: int) -> void:
	accent_color = CATEGORY_COLORS.get(upgrade.category, FRAME_COLOR)
	_icon.texture = upgrade.icon
	_name_label.text = upgrade.display_name
	_description_label.text = upgrade.description
	_category_label.text = CATEGORY_LABELS.get(upgrade.category, upgrade.category)
	_category_label.add_theme_color_override("font_color", accent_color)
	_level_label.text = _level_text(next_level, upgrade.max_level)
	_show_level_steps(next_level, upgrade.max_level)
	_apply_styles()


func show_reward(reward: LevelRewardDefinition) -> void:
	accent_color = reward.accent_color
	_icon.texture = reward.icon
	_name_label.text = reward.display_name
	_description_label.text = reward.description
	_category_label.text = REWARD_LABEL
	_category_label.add_theme_color_override("font_color", accent_color)
	_level_label.hide()
	_level_steps.hide()
	_ultra_label.hide()
	_apply_styles()


func show_ultra_hint(hint: String) -> void:
	_ultra_label.text = hint
	_ultra_label.visible = not hint.is_empty()


func _level_text(next_level: int, max_level: int) -> String:
	if next_level == 1:
		return "Neu!"
	return "Stufe %d von %d" % [next_level, max_level]


func _show_level_steps(next_level: int, max_level: int) -> void:
	for level in range(1, max_level + 1):
		_level_steps.add_child(CardBuilder.create_step(_step_color(level, next_level), STEP_SIZE))


func _step_color(level: int, next_level: int) -> Color:
	if level == next_level:
		return FRAME_HIGHLIGHT_COLOR
	return accent_color if level < next_level else EMPTY_STEP_COLOR


func _apply_styles() -> void:
	var highlighted := _create_frame(HOVER_TINT, FRAME_HIGHLIGHT_COLOR, HIGHLIGHT_FRAME_WIDTH)
	add_theme_stylebox_override("normal", _create_frame(CARD_TINT, FRAME_COLOR, FRAME_WIDTH))
	add_theme_stylebox_override("hover", highlighted)
	add_theme_stylebox_override("pressed", highlighted)
	var focused := _create_frame(HOVER_TINT, FRAME_HIGHLIGHT_COLOR, HIGHLIGHT_FRAME_WIDTH)
	focused.draw_center = false
	add_theme_stylebox_override("focus", focused)
	var medallion := _create_frame(MEDALLION_TINT, accent_color, FRAME_WIDTH)
	medallion.set_corner_radius_all(roundi(_medallion.custom_minimum_size.x * 0.5))
	_medallion.add_theme_stylebox_override("panel", medallion)


func _create_frame(tint: float, border_color: Color, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = CARD_COLOR.lerp(accent_color, tint)
	style.border_color = border_color
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(CORNER_RADIUS)
	return style
