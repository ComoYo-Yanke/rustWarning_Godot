extends RefCounted

## Placeholder SFX generated at runtime.
##
## ASSETS.md contains no firing/explosion sound effect, only music tracks.
## These short 16-bit mono WAV streams let the combat loop be audible now;
## replace the bodies with load("res://assets/...ogg") once real SFX exist.

static var _shot_stream: AudioStreamWAV
static var _explosion_stream: AudioStreamWAV


static func shot() -> AudioStreamWAV:
	if _shot_stream == null:
		_shot_stream = _build(0.12, 42.0, 240.0, 1200.0, 1337)
	return _shot_stream


static func explosion() -> AudioStreamWAV:
	if _explosion_stream == null:
		_explosion_stream = _build(0.40, 7.0, 70.0, 180.0, 4242)
	return _explosion_stream


static func _build(
	duration: float,
	decay: float,
	start_hz: float,
	slide_hz: float,
	seed_value: int
) -> AudioStreamWAV:
	const MIX_RATE := 22050
	var sample_count := int(MIX_RATE * duration)
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value

	for i in sample_count:
		var t := float(i) / float(MIX_RATE)
		var envelope := exp(-t * decay)
		var noise := rng.randf_range(-1.0, 1.0)
		var tone := sin(TAU * (start_hz - slide_hz * t) * t)
		var sample := (noise * 0.6 + tone * 0.4) * envelope
		bytes.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = bytes
	return stream