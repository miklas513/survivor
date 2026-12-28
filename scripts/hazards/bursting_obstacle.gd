extends Breakable

@export var fuse_seconds: float = 0.0

var _fuse_left: float = 0.0

@onready var _blast: Blast = $Blast
@onready var _warning: DangerCircle = $DangerCircle


func _ready() -> void:
	super()
	_put_out()


func _physics_process(delta: float) -> void:
	_fuse_left -= delta
	_warning.show_progress(1.0 - _fuse_left / fuse_seconds)
	if _fuse_left <= 0.0:
		_burst()


func smash() -> void:
	if is_broken() or is_physics_processing():
		return
	if fuse_seconds <= 0.0:
		_burst()
		return
	_fuse_left = fuse_seconds
	set_instance_shader_parameter(FLASH_PARAMETER, 0.6)
	set_physics_process(true)


func restore() -> void:
	super()
	_put_out()


func _burst() -> void:
	_put_out()
	super.smash()
	_blast.explode()


func _put_out() -> void:
	set_physics_process(false)
	set_instance_shader_parameter(FLASH_PARAMETER, 0.0)
	_warning.hide()
