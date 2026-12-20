extends Node3D
var hour = 7.2
var storm = false
var night = false
var game
var rain
var flash
var lamps = []
var env
var wetness = 0.0


func setup(world):
	game = world
	env = game.park.sun.get_world_3d().environment
	rain = CPUParticles3D.new()
	rain.amount = 780
	rain.lifetime = .68
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(10, .2, 10)
	rain.direction = Vector3(.18, -1, 0)
	rain.spread = 4
	rain.initial_velocity_min = 17
	rain.initial_velocity_max = 21
	rain.mesh = BoxMesh.new()
	rain.mesh.size = Vector3(.012, .29, .012)
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rain.emitting = false
	add_child(rain)
	for x in [-23, -8, 7, 22]:
		var lamp = OmniLight3D.new()
		lamp.position = Vector3(x, 5.4, 9.6)
		lamp.light_color = Color("ffb763")
		lamp.omni_range = 12
		lamp.light_energy = 3
		add_child(lamp)
		lamps.append(lamp)
	advance(0)


func advance(dt):
	hour = fmod(hour + dt / 24.0, 24)
	night = hour < 6 or hour >= 19
	storm = (hour >= 13 and hour < 15) or (hour >= 21 and hour < 22)
	var p = game.player.position
	rain.position = p + Vector3(-1, 9, 0)
	wetness = move_toward(wetness, 1.0 if storm else 0.0, dt * .24)
	game.park.plants.wind(game.clock, wetness)
	game.park.lane.set_shader_parameter("wetness", wetness)
	game.park.road.set_shader_parameter("wetness", wetness)
	game.park.sky_mat.set_shader_parameter("overcast", wetness)
	rain.emitting = (
		storm
		and not (
			abs(p.x - round(p.x / 15) * 15) < 5.55
			and p.x < 21
			and p.x > -36
			and (abs(p.z) < 2.6 or abs(p.z - 14) < 2.6 or abs(p.z + 12) < 2.6)
		)
	)
	var day = smoothstep(5.4, 7.2, hour) * (1 - smoothstep(17.8, 19.6, hour))
	var lightning = storm and fmod(hour * 24, 10) < .14
	if lightning and not flash:
		game.audio.cue("thunder")
	flash = lightning
	var sun = game.park.sun
	sun.rotation_degrees = Vector3(-28 - 34 * max(0, sin((hour - 6) * PI / 12)), hour * 8 - 110, 0)
	sun.light_energy = 2.8 if lightning else (.18 + day * (.32 if storm else .88))
	sun.light_color = Color("abc6ff").lerp(
		Color("ffdfb2").lerp(Color("fff3df"), maxf(0, sin((hour - 6) * PI / 12))), day
	)
	env.ambient_light_energy = .26 + .27 * day
	env.background_energy_multiplier = .24 + day * (.36 if storm else .76)
	env.fog_density = .017 if storm else .0035
	env.fog_light_color = Color("223355").lerp(Color("aebabb" if storm else "e2dfc9"), day)
	game.park.windows.emission_energy_multiplier = .46 * (1. - day)
	for lamp in lamps:
		lamp.visible = night or storm
