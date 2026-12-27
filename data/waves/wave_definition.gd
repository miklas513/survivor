extends Resource
class_name WaveDefinition
## Data-driven wave entry for the 10-minute run schedule.

@export var id: StringName
@export var display_name: String
@export var start_time: float = 0.0
@export var spawn_interval: float = 2.0
@export var max_alive: int = 60
@export var difficulty: float = 1.0
@export var wave_kind: StringName = &"normal" ## "normal" | "elite" | "miniboss" | "boss"
@export var enemy_scene: PackedScene
