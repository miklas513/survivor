extends Resource
class_name TreasureDefinition

@export var goal: GoalDefinition
@export var appearance_windows: Array[Vector2] = []
@export var endless_interval: float = 0.0
@export var return_seconds: float = 0.0
@export var distance_min: float = 0.0
@export var distance_max: float = 0.0
@export var forget_distance: float = 0.0
@export var guard_count: int = 0
@export var guard_health_mult: float = 1.0
@export var guard_radius: float = 0.0
@export var wake_distance: float = 0.0
@export var give_up_distance: float = 0.0
