extends Node
# Short synthesized cues generated once. Keep noise independent of simulation RNG.
const RATE = 22050
var clips = {}
var channels = []
var channel = 0
var engine
var random = RandomNumberGenerator.new()
var volume = 1.0


func _ready():
	random.seed = 12345
	for key in [
		"step", "launch", "thump", "press", "splash", "motor", "thunder", "splat", "fizz", "salute"
	]:
		clips[key] = synth(key)
	clips.fart = preload("res://jimmy_fart.res")
	for i in 5:
		var speaker = AudioStreamPlayer.new()
		add_child(speaker)
		channels.append(speaker)
	engine = AudioStreamPlayer.new()
	engine.stream = clips.motor
	add_child(engine)
	set_level(Controls.prefs.get_value("sound", "volume", .75))


func synth(key):
	var stream = AudioStreamWAV.new()
	stream.mix_rate = RATE
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	var data = PackedByteArray()
	var samples = int(RATE * (1.0 if key == "motor" else .54))
	var noise = 0.0
	data.resize(samples * 2)
	for i in samples:
		var t = i / float(RATE)
		noise = lerpf(noise, random.randf_range(-1, 1), .32)
		var value = 0.0
		match key:
			"splat":
				value = (.33 * sin(TAU * (157. - 160. * t) * t) + noise) * exp(-12 * t)
				value += .42 * noise * exp(-40. * abs(t - .127))
			"fizz":
				value = (random.randf_range(-.62, .62) - noise * .4) * exp(-5. * t)
			"salute":
				value = .33 * sin(TAU * (490. + 1430. * t) * t) * exp(-8. * t)
				if t > .26:
					value += (.38 * sin(TAU * 78. * t) + noise * .85) * exp(-13. * (t - .26))
			"thunder":
				value = (noise * .44 + .36 * sin(TAU * 44 * t)) * exp(-5 * t)
			"step":
				value = (.34 * sin(TAU * 83 * t) + noise) * exp(-27 * t)
			"launch":
				value = noise * exp(-120 * (t - .12) * (t - .12))
			"thump":
				value = (.6 * sin(TAU * (110 - 112 * t) * t) + noise) * exp(-13 * t)
			"splash":
				value = noise * exp(-5 * t) + .17 * sin(TAU * (140 + 490 * t) * t) * exp(-12 * t)
			"press":
				value = noise * (exp(-28 * t) + exp(-36 * abs(t - .14)))
				if t > .14:
					value += .22 * sin(TAU * 741 * t) * exp(-13 * (t - .14))
			"motor":
				value = (
					.26 * sin(TAU * 52 * t)
					+ .18 * sin(TAU * 104 * t)
					+ .08 * sin(TAU * 157 * t)
					+ noise * .15
				)
		if key != "motor":
			value *= min(1, t * 400) * min(1, (samples - i) / 400.0)
		data.encode_s16(i * 2, int(clamp(value, -1, 1) * 30000))
	stream.data = data
	if key == "motor":
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = samples
	return stream


func set_level(value):
	volume = value
	for speaker in channels:
		speaker.volume_db = linear_to_db(max(.00001, volume * .62))
	engine.volume_db = linear_to_db(max(.00001, volume * .28))


func cue(key):
	var speaker = channels[channel]
	channel = (channel + 1) % channels.size()
	speaker.stream = clips[key]
	speaker.pitch_scale = 1.0 if key == "fart" else random.randf_range(.94, 1.05)
	speaker.play()


func update(player, dt):
	if player.vehicle:
		if not engine.playing:
			engine.play()
		engine.pitch_scale = .86 + abs(player.vehicle.speed) * .105
		return
	if engine.playing:
		engine.stop()
