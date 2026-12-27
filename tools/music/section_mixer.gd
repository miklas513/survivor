extends RefCounted

const Instrument := preload("res://tools/music/instrument.gd")
const SAMPLE_RATE := 22050
const CONCERT_PITCH := 440.0
const CONCERT_KEY := 69
const ECHO_SECONDS := 0.36
const ECHO_STRENGTH := 0.28
const EDGE_SECONDS := 0.4
const TARGET_LOUDNESS := 0.1
const PEAK_LIMIT := 0.7
const FULL_SCALE := 32767.0
const DRUM_SECONDS := 0.55
const SHAKER_SECONDS := 0.09

var _samples := PackedFloat32Array()
var _random := RandomNumberGenerator.new()


func _init(seconds: float, random_seed: int) -> void:
	_samples.resize(roundi(seconds * SAMPLE_RATE))
	_random.seed = random_seed


func add_note(instrument: Instrument, key: int, start: float, seconds: float, gain: float) -> void:
	var frequency := CONCERT_PITCH * pow(2.0, (key - CONCERT_KEY) / 12.0)
	if is_zero_approx(instrument.detune):
		_add_voice(instrument, frequency, start, seconds, gain)
		return
	for offset: float in [-instrument.detune, instrument.detune]:
		_add_voice(instrument, frequency * (1.0 + offset), start, seconds, gain * 0.5)


func add_drum(start: float, gain: float) -> void:
	var first := roundi(start * SAMPLE_RATE)
	var count := mini(roundi(DRUM_SECONDS * SAMPLE_RATE), _samples.size() - first)
	var phase := 0.0
	for index in count:
		var time := float(index) / SAMPLE_RATE
		phase += TAU * (52.0 + 60.0 * exp(-time * 28.0)) / SAMPLE_RATE
		var envelope := minf(1.0, time * 300.0) * exp(-time * 8.0)
		_samples[first + index] += sin(phase) * envelope * gain


func add_shaker(start: float, gain: float) -> void:
	var first := roundi(start * SAMPLE_RATE)
	var count := mini(roundi(SHAKER_SECONDS * SAMPLE_RATE), _samples.size() - first)
	var previous := 0.0
	for index in count:
		var time := float(index) / SAMPLE_RATE
		var noise := _random.randf_range(-1.0, 1.0)
		var envelope := minf(1.0, time * 90.0) * exp(-time * 45.0)
		_samples[first + index] += (noise - previous) * 0.5 * envelope * gain
		previous = noise


func finish() -> AudioStreamWAV:
	_add_echo()
	_fade_edges()
	_set_loudness()
	var data := PackedByteArray()
	data.resize(_samples.size() * 2)
	for index in _samples.size():
		data.encode_s16(index * 2, roundi(_samples[index] * FULL_SCALE))
	var plain := AudioStreamWAV.new()
	plain.format = AudioStreamWAV.FORMAT_16_BITS
	plain.mix_rate = SAMPLE_RATE
	plain.data = data
	return plain


func _add_voice(
	instrument: Instrument, frequency: float, start: float, seconds: float, gain: float
) -> void:
	var first := roundi(start * SAMPLE_RATE)
	var length := seconds + instrument.release
	var count := mini(roundi(length * SAMPLE_RATE), _samples.size() - first)
	var table := instrument.table
	var step := frequency * Instrument.TABLE_SIZE / SAMPLE_RATE
	var position := _random.randf_range(0.0, Instrument.TABLE_SIZE)
	var decay := exp(-instrument.decay_per_second / SAMPLE_RATE)
	var level := gain
	var attack_step := 1.0 / maxf(1.0, instrument.attack * SAMPLE_RATE)
	var release_step := 1.0 / maxf(1.0, instrument.release * SAMPLE_RATE)
	var total := length * SAMPLE_RATE
	for index in count:
		var fade := minf(1.0, minf(index * attack_step, (total - index) * release_step))
		_samples[first + index] += table[int(position) % Instrument.TABLE_SIZE] * level * fade
		position += step
		level *= decay


func _add_echo() -> void:
	var delay := roundi(ECHO_SECONDS * SAMPLE_RATE)
	for index in range(delay, _samples.size()):
		_samples[index] += _samples[index - delay] * ECHO_STRENGTH


func _fade_edges() -> void:
	var count := roundi(EDGE_SECONDS * SAMPLE_RATE)
	for index in count:
		_samples[_samples.size() - 1 - index] *= float(index) / count


func _set_loudness() -> void:
	var energy := 0.0
	var peak := 0.0
	for sample in _samples:
		energy += sample * sample
		peak = maxf(peak, absf(sample))
	var loudness := sqrt(energy / _samples.size())
	var gain := minf(TARGET_LOUDNESS / loudness, PEAK_LIMIT / peak)
	for index in _samples.size():
		_samples[index] *= gain
