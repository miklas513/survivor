extends Resource
class_name ShrineDefinition

const EFFECT_HEAL := &"heal"
const EFFECT_XP := &"xp"
const EFFECT_GOLD := &"gold"
const EFFECT_BOOST := &"boost"

@export var id: StringName = &""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D
@export var color: Color = Color.WHITE
@export var effect: StringName = EFFECT_BOOST
@export var stat: StringName = &""
@export var amount: float = 0.0
@export var duration: float = 0.0
