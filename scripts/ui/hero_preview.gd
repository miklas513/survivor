extends SubViewportContainer
class_name HeroPreview

const TURN_SPEED := 0.6
const START_YAW := 0.45
const DRAG_RADIANS_PER_PIXEL := 0.012
const STEP_SPEED := 0.6

var _is_drawn := false

@onready var _body: CreatureBody = $Viewport/Body


func _ready() -> void:
	_body.rotation.y = START_YAW


func _process(delta: float) -> void:
	if _is_drawn:
		_body.stand_still(delta)
		return
	_body.rotation.y += TURN_SPEED * delta
	_body.walk(STEP_SPEED * delta)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_body.rotation.y += event.relative.x * DRAG_RADIANS_PER_PIXEL


func show_hero(hero: CharacterDefinition) -> void:
	_body.mesh = hero.model
	_is_drawn = hero.model.has_meta(HeroOutfit.DRAWN)


func get_body() -> CreatureBody:
	return _body
