extends Node3D
# Local +Z is the front of each display.
const PLANK = "795d44"
const PAINT = {"melons": "365249", "fizz": "345548", "rockets": "953827"}
var random = RandomNumberGenerator.new()


func fairground():
	random.seed = 9231
	var gap = Vector3(-21., .032, 29.)
	for i in 16:
		var a = i * TAU / 16
		Art.piece(self, gap + Vector3(sin(a) * .71, 0, cos(a) * .71), Vector3(.235, .02, .085), "e9b742").rotation.y = a
	for i in 2:
		for side in [-1, 1]:
			Art.piece(self, gap + Vector3(1.13 + .45 * i, 0, side * .155), Vector3(.112, .024, .416), "e9b742").rotation.y = (
				side * -.69
			)
	for x in [-34.4, -26., -17.6]:
		Art.piece(self, Vector3(x, 2., 19.37), Vector3(.13, 4., .13), PLANK)
		Art.piece(self, Vector3(x, 3.97, 19.37), Vector3(.2, .09, .2), "777672")
	for i in 2:
		for j in 14:
			var sag = sin(PI * (j + .5) / 14.)
			var p = Vector3(-34.1 + i * 8.4 + j * .6, 3.79 - .47 * sag, 19.37)
			Art.piece(self, p, Vector3(.625, .025, .026), "343d42").rotation.z = (
				-.18 * cos(PI * (j + .5) / 14.)
			)
			var flag = Art.piece(
				self,
				p - Vector3.UP * .23,
				Vector3(.35, .45, .064),
				["b35461", "dfb757", "345548", "eee1be"][j % 4],
				"cone"
			)
			flag.rotation.z = PI + .13 * sin(float(j))
	for x in [-31., -19.]:
		Art.piece(self, Vector3(x, .78, 19.12), Vector3(4., 1.53, 1.8), "805537")
		for j in 10:
			var side = Vector3(x - 1.89 + j * .42, 2.53, 19.32)
			var tint = "b35461" if j % 2 else "eee1be"
			Art.piece(self, side, Vector3(.42, .095, 2.46), tint).rotation.x = .14
			Art.piece(self, side + Vector3(0, -.32, 1.19), Vector3(.42, .3, .08), tint)
		for side in [-1, 1]:
			Art.piece(self, Vector3(x + side * 1.87, 1.27, 19.93), Vector3(.08, 2.51, .08), PLANK)
		for j in 6:
			Art.piece(self, Vector3(x, .15 + .243 * j, 20.04), Vector3(3.95, .218, .1), "826549")
	Art.piece(self, Vector3(-26., 3.53, 19.48), Vector3(5.46, .94, .09), "345548")
	letter(self, Vector3(-26., 3.53, 19.54), "GATOR CREEK   •   SWAP MEET", .006)
	preload("res://scenery.gd").batch(self)


func letter(parent, p, words, size):
	var label = Art.sign(parent, p, words, size)
	if label is Label3D:
		label.layers = 1
		label.outline_size = 1


func melon(parent, pos, size):
	Art.piece(parent, pos, Vector3(size * 1.13, size, size), "466b36", "egg")
	for s in [-1, 0, 1]:
		Art.piece(
			parent,
			pos + Vector3.UP * s * size * .211,
			Vector3(size * (1.144 - .085 * abs(s)), size * .125, size * (1.02 - .08 * abs(s))),
			"869249",
			"egg"
		)


func display(stand, kind):
	var mesh = Art.joint(stand, Vector3.ZERO)
	var paint = PAINT[kind]
	for side in [-1, 1]:
		for front in [-1, 1]:
			Art.piece(mesh, Vector3(side * .676, .41, front * .4), Vector3(.095, .82, .09), PLANK)
		Art.piece(mesh, Vector3(side * .693, .56, 0), Vector3(.105, .35, .84), PLANK)
	for j in 4:
		Art.piece(mesh, Vector3(0, .16 + .179 * j, 0), Vector3(1.33, .16, .76), "826549")
	Art.piece(mesh, Vector3(0, .78, 0), Vector3(1.6, .092, .97), "705438")
	Art.piece(mesh, Vector3(0, .449, .433), Vector3(1.33, .547, .045), paint)
	for s in [-1, 1]:
		Art.piece(mesh, Vector3(0, .45 + s * .23, .459), Vector3(1.25, .023, .012), "e4c39d")
		for t in [-1, 1]:
			Art.piece(
				mesh,
				Vector3(s * .61, .45 + t * .18, .475),
				Vector3(.034, .034, .02),
				"777672",
				"egg"
			)
	match kind:
		"melons":
			letter(mesh, Vector3(0, .45, .466), "MELONS  $1", .0034)
			for i in 3:
				for side in [-1, 1]:
					melon(mesh, Vector3((i - 1) * .46, 1.031, .2 * side), .391)
			for side in [-1, 1]:
				melon(mesh, Vector3(.246 * side, 1.35, 0), .423)
			Art.piece(mesh, Vector3(0, 1.084, .429), Vector3(.45, .36, .058), "b54543", "egg")
			for i in 4:
				Art.piece(
					mesh,
					Vector3(.11 * sin(i * 1.58), 1.1 + .071 * cos(i * 1.58), .46),
					Vector3(.022, .042, .015),
					"342720",
					"egg"
				)
		"fizz":
			letter(mesh, Vector3(0, .45, .466), "GATOR FIZZ", .00335)
			Art.piece(mesh, Vector3(0, .986, -.03), Vector3(1.41, .34, .797), "345548")
			Art.piece(mesh, Vector3(0, 1.14, -.03), Vector3(1.43, .059, .82), "ded5b6")
			Art.piece(mesh, Vector3(0, 1., .381), Vector3(.47, .086, .053), "ded5b6")
			for row in 2:
				for i in 6 - row:
					var at = Vector3((i - 2.5 + row * .5) * .205, 1.3 + row * .269, .051)
					Art.piece(
						mesh,
						at,
						Vector3(.175, .25, .175),
						"39797b" if (i + row) % 3 else "995536",
						"tube"
					)
					Art.piece(
						mesh, at + Vector3.UP * .125, Vector3(.175, .022, .175), "b3b19e", "tube"
					)
					Art.piece(mesh, at, Vector3(.178, .06, .178), "f6e4ba", "tube").rotation.z = .12
		"rockets":
			letter(mesh, Vector3(0, .45, .466), "FIREWORKS", .00345)
			for i in 7:
				var rocket = Art.joint(mesh, Vector3((i - 3) * .185, .83, 0))
				rocket.rotation.z = (3. - i) * .073
				var h = .45 + .12 * (i % 3)
				Art.piece(
					rocket,
					Vector3.UP * h * .5,
					Vector3(.158, h, .158),
					"953827" if i % 2 else "345548",
					"tube"
				)
				Art.piece(rocket, Vector3.UP * h * .8, Vector3(.17, .085, .17), "eee1be", "tube")
				Art.piece(
					rocket,
					Vector3.UP * (h + .138),
					Vector3(.217, .273, .217),
					"b64d37" if i % 2 else "dfb757",
					"cone"
				)
			Art.piece(mesh, Vector3(0, .947, .185), Vector3(1.4, .242, .095), "795d44")
	preload("res://scenery.gd").batch(mesh)


# Short-lived particles have no collision and can never start a chain.
func spray(at, tint, count, size, low, high, spread, life, glow = false):
	var fx = CPUParticles3D.new()
	fx.emitting = false
	fx.one_shot = true
	fx.amount = count
	fx.position = at
	fx.lifetime = life
	fx.explosiveness = .96
	fx.direction = Vector3.UP
	fx.spread = spread
	fx.gravity = Vector3.DOWN * 9.8
	fx.initial_velocity_min = low
	fx.initial_velocity_max = high
	fx.angular_velocity_min = -460
	fx.angular_velocity_max = 460
	fx.mesh = BoxMesh.new()
	fx.mesh.size = size
	fx.mesh.material = Art.material(tint)
	if glow:
		var mat = ShaderMaterial.new()
		mat.shader = preload("res://flare.gdshader")
		fx.mesh = QuadMesh.new()
		fx.mesh.size = Vector2(size.x * 2.7, size.y * 3.9)
		fx.mesh.material = mat
		fx.set_particle_flag(CPUParticles3D.PARTICLE_FLAG_ALIGN_Y_TO_VELOCITY, true)
		fx.color_ramp = Gradient.new()
		fx.color_ramp.offsets = PackedFloat32Array([0., .47, 1.])
		fx.color_ramp.colors = PackedColorArray(
			[Color("fffad4"), Color(tint), Color(Color(tint), 0.)]
		)
		fx.gravity = Vector3.DOWN * 3.8
	elif tint == "f6edcf":
		fx.mesh = SphereMesh.new()
		fx.mesh.radial_segments = 6
		fx.mesh.rings = 3
		fx.mesh.radius = .048
		fx.mesh.height = .154
		fx.mesh.material = Art.material(tint)
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(fx)
	fx.finished.connect(fx.queue_free)
	fx.emitting = true
	return fx


func fuse(pos):
	var sparks = spray(
		pos + Vector3.UP * 1.67, "ffbb39", 50, Vector3(.024, .112, .024), 1.3, 3.5, 70, .64, true
	)
	sparks.explosiveness = .06
	sparks.restart()


func pulp(pos):
	spray(pos, "b73339", 48, Vector3(.104, .085, .119), 2., 5., 79., .78)
	spray(pos, "618346", 19, Vector3(.16, .06, .13), 1.5, 4.4, 98., .67)


func shatter(pos, kind, direction):
	var center = pos + Vector3.UP * .92
	for i in 6:
		var board = RigidBody3D.new()
		board.position = pos + Vector3(0, .23 + i * .127, 0)
		board.collision_layer = 0
		board.collision_mask = 1
		var size = Vector3(1.22, .119, .18)
		Art.box(board, Vector3.ZERO, size)
		var splinter = Art.piece(board, Vector3.ZERO, size, PAINT[kind] if i % 2 else PLANK)
		add_child(board)
		var drift = Vector3(
			random.randf_range(-2., 2.), random.randf_range(2., 5.), random.randf_range(-2., 2.)
		)
		board.linear_velocity = direction * (1. + .46 * i) + drift
		board.angular_velocity = Vector3(2. * i, -4. + i * 1.6, random.randf_range(-5., 5.))
		var fade = board.create_tween()
		fade.tween_interval(4.5 + .1 * i)
		fade.tween_property(splinter, "scale", Vector3.ONE * .001, .45)
		fade.tween_callback(board.queue_free)
	match kind:
		"melons":
			pulp(center)
		"fizz":
			var foam = spray(center, "f6edcf", 148, Vector3(.061, .153, .068), 3.6, 8.4, 25., 1.75)
			foam.explosiveness = .76
			foam.restart()
			spray(center, "39797b", 21, Vector3(.125, .2, .125), 2.6, 6., 72., 1.1)
		"rockets":
			spray(center, "ffca56", 96, Vector3(.04, .186, .04), 4.6, 9., 68., .62, true)
			var flash = OmniLight3D.new()
			add_child(flash)
			flash.position = center
			flash.light_color = Color("ffb358")
			flash.omni_range = 7.
			flash.light_energy = 4.
			var falloff = flash.create_tween()
			falloff.tween_property(flash, "light_energy", 0., .32)
			falloff.tween_callback(flash.queue_free)
			for i in 3:
				var projectile = Art.piece(self, center, Vector3(.099, .27, .099), "953827", "tube")
				var end = (
					center
					+ Vector3((i - 1) * 1.9, 3.3 + 1.27 * (i % 2), random.randf_range(-1., 1.))
				)
				var flight = projectile.create_tween()
				(
					flight
					. tween_property(projectile, "position", end, .27 + .103 * i)
					. set_trans(Tween.TRANS_SINE)
					. set_ease(Tween.EASE_OUT)
				)
				flight.tween_callback(burst.bind(end, ["ff6552", "ffdf80", "6bebe4"][i]))
				flight.tween_callback(projectile.queue_free)


func burst(at, tint):
	spray(at, tint, 92, Vector3(.088, .162, .088), 2.6, 4.4, 180., .85, true)
	spray(at, "fff2ae", 56, Vector3(.045, .12, .045), 1., 3.42, 180., .75, true)
