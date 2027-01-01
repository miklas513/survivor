extends Button
class_name TownPlace

const RESTING := 0.0
const CHOSEN := 1.0
const PRESSED := 1.6
const FADE_SECONDS := 0.14
const SIGN_GROWTH := 0.07
const WHOLE_PICTURE := Rect2(Vector2.ZERO, TownFrame.PICTURE_SIZE)

var definition: TownPlaceDefinition

var _glow := RESTING
var _fade: Tween

@onready var _highlight: TextureRect = $Highlight
@onready var _sign: Control = $Sign
@onready var _focus_frame: Panel = $Sign/FocusFrame
@onready var _name_label: Label = $Sign/Texts/NameLabel
@onready var _purpose_label: Label = $Sign/Texts/PurposeLabel
@onready var _notice_badge: CountBadge = $Sign/NoticeBadge


func _ready() -> void:
	for change: Signal in [
		focus_entered, focus_exited, mouse_entered, mouse_exited, button_down, button_up
	]:
		change.connect(_update_glow)
	_show_glow(RESTING)


func show_definition(
	new_definition: TownPlaceDefinition, picture: Texture2D, picture_area := WHOLE_PICTURE
) -> void:
	definition = new_definition
	name = String(definition.id).to_pascal_case()
	position = definition.tap_area.position
	size = definition.tap_area.size
	_name_label.text = definition.display_name.to_upper()
	_purpose_label.text = definition.purpose
	_purpose_label.add_theme_font_size_override("font_size", definition.purpose_font_size)
	_sign.position = definition.sign_area.position - position
	_sign.size = definition.sign_area.size
	_sign.pivot_offset = _sign.size * 0.5
	_highlight.texture = definition.highlight
	_highlight.position = definition.highlight_area.position - position
	_highlight.size = definition.highlight_area.size
	var region := Rect2(
		(definition.highlight_area.position - picture_area.position) / picture_area.size,
		definition.highlight_area.size / picture_area.size
	)
	_get_highlight_material().set_shader_parameter("picture", picture)
	_get_highlight_material().set_shader_parameter(
		"region", Vector4(region.position.x, region.position.y, region.size.x, region.size.y)
	)


func show_notice(text: String) -> void:
	_notice_badge.show_text(text)
	_notice_badge.visible = not text.is_empty()


func get_notice() -> String:
	return _notice_badge.get_text() if _notice_badge.visible else ""


func get_glow_goal() -> float:
	if is_pressed():
		return PRESSED
	return CHOSEN if has_focus() or is_hovered() else RESTING


func _update_glow() -> void:
	_focus_frame.visible = has_focus()
	if _fade != null:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_method(_show_glow, _glow, get_glow_goal(), FADE_SECONDS)


func _show_glow(glow: float) -> void:
	_glow = glow
	_highlight.visible = glow > RESTING
	_get_highlight_material().set_shader_parameter("strength", glow)
	_sign.scale = Vector2.ONE * (1.0 + SIGN_GROWTH * minf(glow, CHOSEN))


func _get_highlight_material() -> ShaderMaterial:
	return _highlight.material as ShaderMaterial
