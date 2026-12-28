extends SubViewportContainer
class_name HeroPreview

const TURN_SPEED := 0.6
const START_YAW := 0.45
const DRAG_RADIANS_PER_PIXEL := 0.012
const STEP_SPEED := 0.6

@onready var _body: CreatureBody = $Viewport/Body


func _ready() -> void:
	_body.rotation.y = START_YAW


func _process(delta: float) -> void:
	_body.rotation.y += TURN_SPEED * delta
	_body.walk(STEP_SPEED * delta)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_body.rotation.y += event.relative.x * DRAG_RADIANS_PER_PIXEL


func show_hero(hero: CharacterDefinition, gear: Mesh) -> void:
	_body.mesh = hero.model
	_body.wear(gear)


func get_body() -> CreatureBody:
	return _body
