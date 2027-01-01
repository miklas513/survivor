extends Resource
class_name WaveDefinition

const KIND_NORMAL := &"normal"
const KIND_ELITE := &"elite"
const KIND_MINIBOSS := &"miniboss"
const KIND_BOSS := &"boss"

@export var id: StringName
@export var display_name: String
@export var start_time: float = 0.0
@export var rest_seconds: float = 0.0
@export var spawn_interval: float = 2.0
@export var max_alive: int = 60
@export var difficulty: float = 1.0
@export var wave_kind: StringName = KIND_NORMAL
@export var has_boss_escort: bool = false
@export var enemy_scene: PackedScene
