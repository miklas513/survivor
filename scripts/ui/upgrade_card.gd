extends Button
class_name UpgradeCard

const CATEGORY_LABELS := {"Weapon": "WAFFE", "Passive": "PASSIV"}
const CATEGORY_RIBBONS := {"Weapon": &"WeaponRibbon", "Passive": &"PassiveRibbon"}
const CATEGORY_COLORS := {"Weapon": Color(0.95, 0.5, 0.22), "Passive": Color(0.33, 0.78, 0.7)}
const REWARD_LABEL := "BONUS"
const REWARD_RIBBON := &"WeaponRibbon"
const DEFAULT_COLOR := Color(0.94, 0.71, 0.29)
const LEATHER_TINT := 0.3
const FRAME_TINT := 0.45
const GLOW_STRENGTH := 0.55
const STUD: Texture2D = preload("res://assets/menu/knob.webp")
const STUD_SIZE := Vector2(20.0, 20.0)
const REACHED_STUD := Color(0.82, 0.76, 0.7)
const NEW_STUD := Color(1.7, 1.55, 1.25)
const EMPTY_STUD := Color(0.34, 0.37, 0.58)

var accent_color: Color = DEFAULT_COLOR

@onready var _icon: TextureRect = %Icon
@onready var _glow: TextureRect = %Glow
@onready var _medallion: PanelContainer = %Medallion
@onready var _category_label: Label = %CategoryLabel
@onready var _name_label: Label = %NameLabel
@onready var _level_label: Label = %LevelLabel
@onready var _level_steps: HBoxContainer = %LevelSteps
@onready var _description_label: Label = %DescriptionLabel
@onready var _ultra_label: Label = %UltraLabel


func show_upgrade(upgrade: UpgradeDefinition, next_level: int) -> void:
	accent_color = CATEGORY_COLORS.get(upgrade.category, DEFAULT_COLOR)
	_icon.texture = upgrade.icon
	_name_label.text = upgrade.display_name
	_description_label.text = upgrade.description
	_category_label.text = CATEGORY_LABELS.get(upgrade.category, upgrade.category)
	_category_label.theme_type_variation = CATEGORY_RIBBONS.get(upgrade.category, REWARD_RIBBON)
	_level_label.show()
	_level_steps.show()
	_level_label.text = _level_text(next_level, upgrade.max_level)
	_show_level_steps(next_level, upgrade.max_level)
	_show_accent()


func show_reward(reward: LevelRewardDefinition) -> void:
	accent_color = reward.accent_color
	_icon.texture = reward.icon
	_name_label.text = reward.display_name
	_description_label.text = reward.description
	_category_label.text = REWARD_LABEL
	_category_label.theme_type_variation = REWARD_RIBBON
	_level_label.hide()
	_level_steps.hide()
	_ultra_label.hide()
	_show_accent()


func show_ultra_hint(hint: String) -> void:
	_ultra_label.text = hint
	_ultra_label.visible = not hint.is_empty()


func _level_text(next_level: int, max_level: int) -> String:
	if next_level == 1:
		return "Neu!"
	return "Stufe %d von %d" % [next_level, max_level]


func _show_level_steps(next_level: int, max_level: int) -> void:
	while _level_steps.get_child_count() < max_level:
		_level_steps.add_child(_create_stud())
	for index in _level_steps.get_child_count():
		var stud := _level_steps.get_child(index) as TextureRect
		stud.visible = index < max_level
		stud.modulate = _get_stud_tint(index + 1, next_level)


func _create_stud() -> TextureRect:
	var stud := TextureRect.new()
	stud.texture = STUD
	stud.custom_minimum_size = STUD_SIZE
	stud.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return stud


func _get_stud_tint(level: int, next_level: int) -> Color:
	if level == next_level:
		return NEW_STUD
	return REACHED_STUD if level < next_level else EMPTY_STUD


func _show_accent() -> void:
	self_modulate = Color.WHITE.lerp(_get_bright_accent(), LEATHER_TINT)
	_medallion.self_modulate = Color.WHITE.lerp(_get_bright_accent(), FRAME_TINT)
	_glow.modulate = Color(accent_color, GLOW_STRENGTH)


func _get_bright_accent() -> Color:
	return accent_color / accent_color.get_luminance()
