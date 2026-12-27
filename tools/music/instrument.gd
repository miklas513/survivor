extends RefCounted

const TABLE_SIZE := 2048

var table: PackedFloat32Array
var attack: float
var release: float
var decay_per_second: float
var detune: float


func _init(
	harmonics: Array[float], attack_seconds: float, release_seconds: float, decay: float
) -> void:
	table = _create_table(harmonics)
	attack = attack_seconds
	release = release_seconds
	decay_per_second = decay


func with_detune(amount: float) -> RefCounted:
	detune = amount
	return self


func _create_table(harmonics: Array[float]) -> PackedFloat32Array:
	var samples := PackedFloat32Array()
	samples.resize(TABLE_SIZE)
	var total := 0.0
	for strength in harmonics:
		total += strength
	for index in TABLE_SIZE:
		var value := 0.0
		for harmonic in harmonics.size():
			value += harmonics[harmonic] * sin(TAU * index * (harmonic + 1) / TABLE_SIZE)
		samples[index] = value / total
	return samples
