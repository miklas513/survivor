extends RefCounted

var _radius: float
var _height: float


func _init(radius: float, height: float) -> void:
	_radius = radius
	_height = height


func build(builder: RefCounted) -> void:
	builder.add_gem(Vector3.ZERO, _radius, _height, Color.WHITE)
