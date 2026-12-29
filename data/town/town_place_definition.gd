extends Resource
class_name TownPlaceDefinition

@export var id: StringName
@export var display_name: String
@export var purpose: String
@export_file("*.tscn") var target_scene: String
@export var notice: StringName
@export var sort_order: int
@export var tap_area: Rect2
@export var sign_area: Rect2
@export var purpose_font_size := 23
@export var highlight: Texture2D
@export var highlight_area: Rect2
