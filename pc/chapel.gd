extends Node3D
# Optional eastbound stunt strip on the north dirt road. All distances in m.
const START = Vector3(-34, .1, -19)
const BARREL = Vector3(-27, .47, -20.5)
const ARCH = -21.
const RAMP = -11.
const CAKE = -5.6
const PAPERS = 6.
const BAY = Vector3(16., 0, -19)
const FLIGHT = .82
var game
var cake
var sheets = []
var confetti = []
var crumbs
var paper_shower
var reset_cake = 0.
var reset_papers = 0.
var parked = 0.
var bird


func setup(world):
	game = world
	Art.piece(self, BARREL, Vector3(.69, .94, .69), "7f412b", "tube")
	game.crazy.flame(self, BARREL + Vector3.UP * .53)
	bird = preload("res://prop.tscn").instantiate()
	bird.game = game
	bird.kind = "flamingo"
	bird.position = Vector3(ARCH - 4., .6, START.z + 1.9)
	game.props.append(bird)
	game.add_child(bird)
	build_chapel()
	build_jump()
	build_court()


func sign_at(p, words, size):
	var signboard = Art.sign(self, p, words, size)
	signboard.rotation.y = -PI / 2
	if signboard is Label3D:
		signboard.layers = 1
	return signboard


func shower(point, tint, amount, size):
	var particles = CPUParticles3D.new()
	particles.emitting = false
	particles.one_shot = true
	particles.local_coords = false
	particles.amount = amount
	particles.lifetime = 1.7
	particles.explosiveness = .94
	particles.position = point
	particles.initial_velocity_min = 2.
	particles.initial_velocity_max = 6.
	particles.spread = 74.
	particles.gravity = Vector3.DOWN * 6.
	particles.angular_velocity_min = -430
	particles.angular_velocity_max = 430
	particles.mesh = BoxMesh.new()
	particles.mesh.size = size
	particles.mesh.material = Art.material(tint)
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(particles)
	return particles


func build_chapel():
	var center = Vector3(ARCH, 0, START.z)
	for side in [-1, 1]:
		var post = center + Vector3(0, 0, 2.28 * side)
		Art.piece(self, post + Vector3.UP * 2., Vector3(.24, 4., .24), "ded5b6")
		Art.piece(self, post + Vector3.UP * .32, Vector3(.47, .61, .47), "795d44")
		for j in 10:
			var a = j * .94
			var at = post + Vector3(.16 * sin(a), .77 + j * .31, .16 * cos(a))
			Art.piece(self, at, Vector3(.24, .45, .24), "476247", "egg")
			Art.piece(
				self,
				at + Vector3.LEFT * .12,
				Vector3.ONE * .174,
				"b35461" if j % 2 else "f7d8bc",
				"egg"
			)
		var eave = center + Vector3(0, 4.35, side * 1.29)
		Art.piece(self, eave, Vector3(1.15, .13, 2.88), "934c44").rotation.x = side * .36
		for j in 8:
			var bulb = center + Vector3(-.58, 4.7 - .12 * j, side * (.16 + .32 * j))
			Art.piece(self, bulb, Vector3.ONE * .12, "ffda82", "egg")
		confetti.append(
			shower(
				post + Vector3.UP * 1.6,
				"c75162" if side == 1 else "f8df95",
				70,
				Vector3(.058, .015, .095)
			)
		)
		# Painted edges of the aisle.
		Art.piece(self, center + Vector3(0, .049, side * 1.59), Vector3(10., .01, .072), "f8df95")
	Art.piece(self, center + Vector3.UP * 3.89, Vector3(.32, .86, 4.81), "30504d")
	sign_at(center + Vector3(-.18, 3.91, 0), "DRIVE-THRU WEDDINGS", .006)
	Art.piece(self, center + Vector3.UP * .036, Vector3(10., .014, 3.12), "853641")
	for side in [-1, 1]:
		var ring = MeshInstance3D.new()
		ring.mesh = TorusMesh.new()
		ring.mesh.inner_radius = .28
		ring.mesh.outer_radius = .35
		ring.mesh.material = Art.material("ebbd5e")
		add_child(ring)
		ring.position = center + Vector3(-.64, 4.52, .18 * side)
		ring.rotation.z = PI / 2


func build_jump():
	var lip = Vector3(RAMP, 0, START.z)
	for j in 10:
		var point = lip + Vector3(-1.9 + j * .2, .04 + j * .042, 0)
		Art.piece(self, point, Vector3(.21, .081, 3.46), "805537" if j % 2 else "68503b").rotation.z = .21
		for side in [-1, 1]:
			Art.piece(self, point + Vector3(0, .052, side * 1.55), Vector3(.21, .035, .27), "dba13a" if j % 2 else "272827").rotation.z = .21
	var board = lip + Vector3(-.38, 1., 2.24)
	Art.piece(self, board, Vector3(.12, 1.06, 1.12), "7f412b")
	Art.piece(self, board - Vector3.UP * .62, Vector3(.08, .78, .08), "68503b")
	sign_at(board + Vector3.LEFT * .08, "CAKE\n30 km/h", .004)
	cake = Art.joint(self, Vector3(CAKE, .03, START.z))
	for tier in 3:
		var diameter = 2.22 - .54 * tier
		var p = Vector3.UP * (.25 + .5 * tier)
		Art.piece(cake, p, Vector3(diameter, .50, diameter), "f4dfc5", "tube")
		Art.piece(
			cake,
			p - Vector3.UP * .152,
			Vector3(diameter + .03, .11, diameter + .03),
			"b75468",
			"tube"
		)
		for j in 12:
			var a = TAU * j / 12
			Art.piece(
				cake,
				p + Vector3(sin(a) * diameter * .46, .245, cos(a) * diameter * .46),
				Vector3.ONE * .135,
				"f6b6a3",
				"egg"
			)
	for side in [-1, 1]:
		var p = Vector3(.0, 1.68, .145 * side)
		Art.piece(cake, p, Vector3(.17, .36, .21), "282825" if side == 1 else "eee6cf", "cone")
		Art.piece(cake, p + Vector3.UP * .2, Vector3.ONE * .14, "bd8057", "egg")
	crumbs = shower(cake.position + Vector3.UP * .6, "f4dfc5", 54, Vector3(.18, .14, .21))


func build_court():
	var center = Vector3(PAPERS, 0, START.z)
	for side in [-1, 1]:
		var edge = center + Vector3(0, 0, 2.25 * side)
		Art.piece(self, edge + Vector3.UP * 1.52, Vector3(.17, 3.04, .17), "805537")
		var sheet = Art.joint(self, edge)
		sheets.append(sheet)
		var paper = Vector3(0, 1.38, -1.13 * side)
		Art.piece(sheet, paper, Vector3(.05, 2.52, 2.24), "efe3c7")
		for i in 7:
			Art.piece(
				sheet,
				paper + Vector3(-.032, .53 - i * .21, 0),
				Vector3(.014, .029, 1.64 if i != 5 else 1.1),
				"817567"
			)
		var title = Art.sign(
			sheet, paper + Vector3(-.036, .91, 0), "DIVORCE" if side < 0 else "PAPERS", .006
		)
		title.rotation.y = -PI / 2
		if title is Label3D:
			title.layers = 1
			title.outline_size = 0
			title.modulate = Color("8a281e")
		Art.piece(self, BAY + Vector3(0, .05, 1.75 * side), Vector3(5.8, .025, .13), "f8df95")
		Art.piece(self, BAY + Vector3(2.9 * side, .05, 0), Vector3(.13, .025, 3.55), "f8df95")
	paper_shower = shower(center + Vector3.UP * 1.36, "eee6cf", 55, Vector3(.19, .025, .27))
	var motel = BAY + Vector3(0, 1.42, -2.54)
	Art.piece(self, motel, Vector3(3.57, 1.18, .12), "30504d")
	Art.piece(self, motel - Vector3.UP * .84, Vector3(.15, 1.68, .12), "805537")
	Art.sign(self, motel + Vector3.BACK * .08, "HONEYMOON\nPARKING ONLY", .006)


func celebrate():
	for stream in confetti:
		stream.restart()
	game.audio.cue("press")


func _physics_process(dt):
	if reset_cake > 0:
		reset_cake = maxf(0, reset_cake - dt)
		cake.visible = reset_cake <= 0
	if reset_papers > 0:
		reset_papers = maxf(0, reset_papers - dt)
		for i in 2:
			var turn = smoothstep(0., .26, 6. - reset_papers) * smoothstep(0., .5, reset_papers)
			sheets[i].rotation.y = (1 - 2 * i) * turn * 1.69


# Sweep a line segment across a gate so fast throws cannot skip it.
func crossed(a, b, x, width):
	if (a.x < x) == (b.x < x):
		return false
	return absf(lerpf(a.z, b.z, (x - a.x) / (b.x - a.x)) - START.z) < width


func through_arch(a, b):
	if not crossed(a, b, ARCH, 2.12):
		return false
	var height = lerpf(a.y, b.y, (ARCH - a.x) / (b.x - a.x))
	return height > .42 and height < 3.46


func drive(car, before, dt):
	var c = game.crazy
	var pos = car.position
	var speed = absf(car.speed)
	if speed > 3 and crossed(before, pos, ARCH, 1.94):
		c.add("wedding")
		if car.speed < 0:
			c.add("backwards")
		celebrate()
	if car.velocity.x >= 8 and crossed(before, pos, RAMP, 1.65):
		car.takeoff(FLIGHT)
		c.add("ramp")
		game.audio.cue("launch")
	if crossed(before, pos, CAKE, 1.24) and cake.visible:
		if car.air > 0 and pos.y > 1.97:
			c.add("clear")
			game.audio.cue("press")
		elif speed > 2:
			c.add("frosting")
			cake.hide()
			reset_cake = 6.
			crumbs.restart()
			game.audio.cue("thump")
	var bumper = (.96 if car.model == "mower" else 2.3) * signf(car.velocity.x)
	if reset_papers <= 0 and speed > 3 and crossed(before, pos, PAPERS - bumper, 2.1):
		reset_papers = 6.
		paper_shower.restart()
		c.add("divorce")
		game.audio.cue("thump")
	var inside = absf(pos.x - BAY.x) < 2.9 and absf(pos.z - BAY.z) < 1.75
	if inside and speed < .25 and "divorce" in c.actions:
		parked += dt
		if parked > .38:
			c.add("suite")
	else:
		parked = 0.


func reset_course():
	reset_cake = 0.
	reset_papers = 0.
	parked = 0.
	cake.show()
	for sheet in sheets:
		sheet.rotation.y = 0.
