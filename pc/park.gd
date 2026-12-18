extends Node3D
var grid = AStarGrid2D.new()
var rng = RandomNumberGenerator.new()
signal fence_broken
var fences = []
var broken = []
var mailboxes = []
var lane
var sun
var sky_mat
var road
var windows = StandardMaterial3D.new()
var plants = preload("res://plants.gd").new()
const SIDING = ["c2bb96", "a8b8ad", "bd9874", "a0b3b7", "c4b797", "98a99a"]


func _ready():
	rng.seed = 1987
	grid.region = Rect2i(-52, -36, 105, 88)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	windows.albedo_texture = preload("res://media/window.res")
	windows.roughness = .28
	windows.metallic = .21
	windows.emission_enabled = true
	windows.emission_texture = windows.albedo_texture
	windows.emission = Color("ffb478")
	lighting()
	streetscape()
	plants.border(self)
	var earth = solid(Vector3(0, -0.25, 7), Vector3(112, 0.5, 94), "85814b", false)
	earth.get_child(1).material_override = terrain("lawn", 2)
	for s in [-1, 1]:
		solid(Vector3(s * 54, 1, 7), Vector3(1, 5, 94), "4a5735").get_child(1).hide()
		solid(Vector3(0, 1, 7 + s * 45), Vector3(108, 5, 1), "4a5735").get_child(1).hide()
	lane = terrain("sand", 0)
	road = terrain("asphalt", 1)
	for z in [7, -19, 33]:
		surface(Vector3(-6, 0.012, z), Vector3(71, 0.02, 6), "c2a278").material_override = lane
	surface(Vector3(27, 0.05, 7), Vector3(9, 0.04, 89), "525453").material_override = road
	for i in 22:
		surface(Vector3(27, 0.08, i * 4 - 35), Vector3(0.12, 0.015, 2), "ebcd81")
	for x in [-30, -15, 0, 15]:
		for z in [0, 14, -12]:
			trailer(x, z)
	for data in [
		[40, 2, "CREEK MART"],
		[40, 17, "THE SINKHOLE  •  BAR"],
		[40, 34, "COUNTY SHERIFF"],
		[40, -21, "GATOR GAS"]
	]:
		storefront(data[0], data[1], data[2])
	solid(Vector3(35, 4.2, -12), Vector3(12, 0.44, 6), "9d4531")
	for x in [32, 38]:
		solid(Vector3(x, 2, -12), Vector3(0.24, 4, 0.24), "777672")
		solid(Vector3(x, 0.76, -12), Vector3(1, 1.52, 0.68), "953827")
		solid(Vector3(x, 1.1, -11.64), Vector3(0.8, 0.47, 0.06), "30434a")
	Art.sign(self, Vector3(35, 4.23, -8.97), "REGULAR   $4.19", 0.009)
	# Disused pool and marsh
	var water = ShaderMaterial.new()
	water.shader = preload("res://creek_water.gdshader")
	water.set_shader_parameter("waves", Art.grain)
	surface(Vector3(3, 0.04, 25), Vector3(13, 0.08, 7), "507778").material_override = water
	for side in [-1, 1]:
		solid(Vector3(3, 0.2, 25 + side * 3.6), Vector3(13, 0.46, 0.25), "c4bda7")
		solid(Vector3(3 + side * 6.5, 0.2, 25), Vector3(0.25, 0.46, 7), "c4bda7")
	Art.sign(self, Vector3(3, 0.28, 28.75), "CLOSED BY HEALTH DEPT", 0.006)
	surface(Vector3(-22, 0.02, 42), Vector3(30, 0.07, 14), "455c45").material_override = water
	for i in 42:
		var p = Vector3(rng.randf_range(-37, -7), 0.1, rng.randf_range(35, 48))
		if p.x > -19 and p.z < 45:
			p.x -= 17
		Art.piece(self, p, Vector3(0.6, 0.05, 0.43), "727f46", "egg")
		weeds(p)
	for i in 10:
		var p = Vector3(-37 + i % 5 * 4, 0, -31 + i / 5 * 4)
		wreck(p)
		if i % 2:
			wreck(p + Vector3.UP * 1.37)
	Art.sign(self, Vector3(-28, 2.9, -23), "CASH FOR CLUNKERS")
	for p in [
		Vector3(-12, 0, 17),
		Vector3(33, 0, 8),
		Vector3(36, 0, 23),
		Vector3(-22, 0, 3),
		Vector3(12, 0, -7)
	]:
		wreck(p)
	for i in 70:
		var x = rng.randf_range(-51, 50)
		var z = rng.randf_range(-35, 49)
		if x < -39 or x > 46 or z > 37 or (z < -24 and x > -15 and x < 21):
			palm(Vector3(x, 0, z))
	for x in [-37, -22, -7, 8, 21]:
		for z in [3, 11, -9]:
			palm(Vector3(x, 0, z))
			for i in 12:
				weeds(Vector3(x + rng.randf_range(-1, 1), 0, z + rng.randf_range(-1.5, 1.5)))

	preload("res://scenery.gd").batch(self)


func terrain(id, kind):
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://lane.gdshader")
	mat.set_shader_parameter("base", load("res://media/" + id + ".res"))
	mat.set_shader_parameter("relief", load("res://media/" + id + "_n.res"))
	mat.set_shader_parameter("grass", preload("res://media/lawn.res"))
	mat.set_shader_parameter("grit", Art.grain)
	mat.set_shader_parameter("kind", kind)
	return mat


func lighting():
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, -52, 0)
	sun.light_color = Color("ffe5bc")
	sun.light_energy = 1.36
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 62
	add_child(sun)
	var sky = Sky.new()
	sky_mat = ShaderMaterial.new()
	sky_mat.shader = preload("res://gulf.gdshader")
	sky_mat.set_shader_parameter("clouds", preload("res://media/sky.res"))
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	sky.sky_material = sky_mat
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = .94
	env.tonemap_white = 5.0
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("cfdded")
	env.ambient_light_energy = 0.86
	env.fog_enabled = true
	env.fog_density = 0.004
	env.fog_light_color = Color("e2dfc9")
	var world = WorldEnvironment.new()
	world.environment = env
	add_child(world)


func surface(p, size, tint):
	return Art.piece(self, p, size, tint)


func solid(p, size, tint, block = true):
	var body = StaticBody3D.new()
	add_child(body)
	body.position = p
	Art.box(body, Vector3.ZERO, size)
	var part = Art.piece(body, Vector3.ZERO, size, tint)
	if tint in SIDING:
		body.set_meta("trailer", true)
		var siding = ShaderMaterial.new()
		siding.shader = preload("res://siding.gdshader")
		siding.set_shader_parameter("grime", Art.grain)
		siding.set_shader_parameter("oxide", preload("res://media/oxide.res"))
		siding.set_shader_parameter("relief", preload("res://media/oxide_n.res"))
		siding.set_shader_parameter("tint", Color(tint))
		part.material_override = siding
	if block:
		for x in range(ceil(p.x - size.x / 2 - 0.44), floor(p.x + size.x / 2 + 0.44) + 1):
			for z in range(ceil(p.z - size.z / 2 - 0.44), floor(p.z + size.z / 2 + 0.44) + 1):
				if grid.is_in_bounds(x, z):
					grid.set_point_solid(Vector2i(x, z))
	return body


func trailer(x, z):
	var p = Vector3(x, 0, z)
	var s = 1 if z == 0 else -1
	# Roadside mailboxes, sagging siding and mismatched air conditioners
	var post = p + Vector3(-4.85, 0.55, 4.1 * s)
	var mailbox = RigidBody3D.new()
	mailbox.mass = 6
	mailbox.freeze = true
	mailbox.collision_layer = 4
	mailbox.collision_mask = 1
	mailbox.position = post
	add_child(mailbox)
	mailboxes.append(mailbox)
	mailbox.set_meta("post", true)
	Art.box(mailbox, Vector3(0, .12, 0), Vector3(.35, 1.35, .52))
	Art.piece(mailbox, Vector3.ZERO, Vector3(.12, 1.12, .12), "68503b")
	Art.piece(mailbox, Vector3.UP * .63, Vector3(.39, .31, .6), "777672")
	Art.piece(mailbox, Vector3(.21, .82, 0), Vector3(.04, .28, .076), "ad4035").rotation.x = s * .22
	var ac = p + Vector3(-3, 1.09, s * 2.86)
	surface(ac, Vector3(1.26, 0.52, 0.55), "b3b19e")
	for slit in 5:
		surface(
			ac + Vector3(0, slit * 0.073 - 0.16, s * 0.285), Vector3(1.09, 0.032, 0.025), "525453"
		)
	for j in 8:
		surface(p + Vector3(0, 0.18 + j * 0.32, -s * 2.52), Vector3(11, 0.025, 0.052), "8b8975")
	for edge in [-1, 1]:
		for strip in 12:
			var seam = p + Vector3(edge * 3.31, .12 + strip * .224, 2.516 * s)
			surface(seam, Vector3(4.34, .016, .035), "877c64")
		surface(
			p + Vector3(edge * (1.04 if x == 0 and z == 0 else .75), 1.15, 2.58 * s),
			Vector3(.084, 2.31, .14),
			"eee1be"
		)
	var paint = SIDING[rng.randi_range(0, 5)]
	if x == 0 and z in [0, 14]:
		var first = get_child_count()
		solid(Vector3(0, 1.4, -2.5), Vector3(11, 2.8, 0.15), paint)
		for side in [-1, 1]:
			solid(Vector3(side * 5.5, 1.4, 0), Vector3(0.15, 2.8, 5), paint)
			solid(Vector3(side * 3.25, 1.4, 2.5), Vector3(4.5, 2.8, 0.15), paint)
		solid(Vector3(3, 0.26, -1), Vector3(3, 0.52, 1.7), "836c55")
		surface(Vector3(4, 0.62, -1), Vector3(0.69, 0.2, 1.3), "ded5b6")
		solid(Vector3(-3, 0.48, 0), Vector3(2, 0.96, 0.84), "84583b")
		surface(Vector3(-3, 1, 0), Vector3(0.56, 0.03, 0.46), "fff4cb")
		surface(Vector3(0, .029, 0), Vector3(10.92, .046, 4.91), "8b7055")
		surface(Vector3(0, .064, 1.75), Vector3(1.75, .03, 1.15), "88523e")
		for side in [-1, 1]:
			surface(Vector3(2.94 * side, 1.67, 2.39), Vector3(2.05, 1.12, .09), "715836")
			surface(Vector3(2.94 * side, 1.67, 2.32), Vector3(1.92, 1.02, .09), "ccbc92")
		Art.sign(self, Vector3(2.94, 1.69, 2.24), "RENT DUE\nJUNE 1", .006).rotation.y = PI
		Art.sign(self, Vector3(-2.94, 1.69, 2.24), "GATOR CREEK\nFISH FRY", .006).rotation.y = PI
		Art.sign(self, Vector3(0, 2.46, 3.75), "JIMMY" if z == 0 else "BURT", 0.004)
		for j in 5:
			var book = surface(
				Vector3(-3.8 + j * .23, 1.14, .2),
				Vector3(.2, .32, .32),
				["754135", "394952", "837853"][j % 3]
			)
			book.rotation.z = j * .03
		solid(Vector3(-4.9, 1, -1.63), Vector3(.91, 2, .87), "bfb999")
		surface(Vector3(-4.9, 1.42, -1.18), Vector3(.92, .06, .03), "48514a")
		surface(Vector3(-4.62, 1.02, -1.14), Vector3(.04, .62, .08), "62594e")
		surface(Vector3(3, .56, -1.02), Vector3(1.66, .14, 1.67), "764738" if z == 0 else "315451")
		if z == 14:
			Art.piece(self, Vector3(-2.49, 1.24, 0), Vector3(.32, .48, .32), "bf913d", "cone").rotation.x = PI
			for i in range(first, get_child_count()):
				var child = get_child(i)
				child.position = p + child.position.rotated(Vector3.UP, PI)
				child.rotate_y(PI)
			for side in [-1, 1]:
				for i in range(-5, 6):
					grid.set_point_solid(Vector2i(i, 17))
					grid.set_point_solid(Vector2i(5 * side, 14 + clampi(i, -2, 2)))
	else:
		solid(p + Vector3.UP * 1.4, Vector3(11, 2.8, 5), paint)
		surface(p + Vector3(0, 1.1, s * 2.54), Vector3(1.15, 2.2, 0.1), "664f44")
	solid(p + Vector3.UP * 2.91, Vector3(11.5, 0.22, 5.52), "777672")
	for side in [-1, 1]:
		var w = p + Vector3(side * 3, 1.65, s * 2.59)
		for pane in [-1, 1]:
			var glass = surface(
				w + Vector3(pane * .638, 0, .047 * s), Vector3(1.26, 1.28, .08), "30434a"
			)
			glass.material_override = windows
		surface(w + Vector3(0, -.673, .03 * s), Vector3(2.68, .073, .26), "eee4cc")
		surface(w + Vector3(0, .69, .03 * s), Vector3(2.68, .08, .26), "777672")
		var frame = p + Vector3(side * 1.04, 1.26, s * 2.63)
		surface(frame, Vector3(.082, 2.52, .112), "eee4cc")
		surface(frame + Vector3(0, .62, s * .54), Vector3(.044, 1.62, .044), "777672").rotation.x = (
			.73 * s
		)
		for j in 4:
			surface(
				p + Vector3(side * 5.46, .31 + j * .64, 2.54 * s), Vector3(.075, .62, .14), "777672"
			)
		surface(p + Vector3(side * 3.25, 0.53, s * 2.59), Vector3(4.5, 0.4, 0.06), "985b41")
		for i in 5:
			weeds(p + Vector3(side * rng.randf_range(1.5, 5.4), 0, s * 2.99))
	surface(p + Vector3(0, 2.62, s * 3.1), Vector3(3.6, 0.12, 1.2), "966045").rotation.x = 0.17 * s
	surface(p + Vector3(0, 2.46, s * 3.715), Vector3(1.04, .28, .055), "654737")
	for vent in 2:
		var base = p + Vector3(2.1 + vent * .42, 3.17, -s * 1.46)
		Art.piece(self, base, Vector3(.18, .48, .18), "777672", "tube")
		Art.piece(self, base + Vector3.UP * .26, Vector3(.28, .08, .28), "654737", "tube")
	var rail = solid(p + Vector3(-6, .57, .5), Vector3(.14, .15, 5.6), "795d44")
	rail.set_meta("fence", fences.size())
	fences.append(rail)
	for j in 6:
		if j != 3:
			Art.piece(rail, Vector3(0, -.05, j - 2.5), Vector3(.15, 1.1, .26), "826549").rotation.z = (
				rng.randf_range(-.23, .23)
			)
	for j in 4:
		Art.piece(
			self,
			p + Vector3(5 + j * 0.25, 0.25, s * 3.4 + randf() * 0.5),
			Vector3(0.6, randf_range(0.5, 1.1), 0.61),
			"323832",
			"egg"
		)
	if x % 2 == 0:
		var flag = p + Vector3(4.5, 3.9, 2)
		surface(flag - Vector3.UP * 0.48, Vector3(0.05, 1.8, 0.05), "777672")
		for i in 13:
			surface(
				flag + Vector3(0.66, 0.34 - i * 0.055, 0),
				Vector3(1.32, 0.056, 0.02),
				"a03731" if i % 2 == 0 else "eee6cf"
			)
		surface(flag + Vector3(0.28, 0.18, 0), Vector3(0.56, 0.39, 0.04), "293859")
		for j in 12:
			surface(
				flag + Vector3(0.08 + 0.13 * (j % 4), 0.3 - 0.12 * (j / 4), 0),
				Vector3(0.04, 0.04, 0.06),
				"ffffff"
			)


func storefront(x, z, title):
	for i in 7:
		var pane = surface(Vector3(x - 6.25, 1.63, z - 3 + i), Vector3(.04, 2.11, .97), "30434a")
		pane.material_override = windows
		surface(Vector3(x - 6.3, 1.62, z - 3.5 + i), Vector3(.09, 2.21, .055), "777672")
	surface(Vector3(x - 6.25, .37, z), Vector3(.63, .38, 9.25), "c4bda7")
	surface(Vector3(x - 6.73, 2.86, z), Vector3(1.88, .12, 9.3), "966045").rotation.z = .14
	solid(Vector3(x, 2, z), Vector3(12, 4, 9), "c2ac88")
	solid(Vector3(x, 4, z), Vector3(12.4, 0.36, 9.4), "663d2a")
	surface(Vector3(x - 6.1, 1.6, z), Vector3(0.26, 2.3, 7), "30434a")
	surface(Vector3(x - 6.1, 3.38, z), Vector3(0.31, 1.1, 9), "753727")
	Art.sign(self, Vector3(x - 6.3, 3.38, z), title).rotation.y = -PI / 2


func wreck(p):
	solid(p + Vector3.UP * 0.67, Vector3(1.94, 0.77, 4), "864b34")
	surface(p + Vector3.UP * 1.18, Vector3(1.78, 0.67, 2.4), "475860")
	surface(p + Vector3.UP * 1.56, Vector3(1.82, 0.12, 2.4), "b77851")
	for s in [-1, 1]:
		for f in [-1, 1]:
			Art.piece(self, p + Vector3(s, 0.36, 1.28 * f), Vector3(0.74, 0.23, 0.74), "212421", "tube").rotation.z = (
				PI / 2
			)


func palm(p):
	var h = rng.randf_range(5, 10)
	var trunk = solid(p + Vector3.UP * h / 2, Vector3(0.32, h, 0.32), "705438")
	plants.palm(trunk, h)


func weeds(p):
	plants.tuft(self, p)


func streetscape():
	# Utility poles and sagging pairs of service lines.
	for i in 5:
		var base = Vector3(-38 + 15 * i, 0, 10.52)
		solid(base + Vector3.UP * 3.3, Vector3(.21, 6.6, .21), "73503a")
		surface(base + Vector3.UP * 6, Vector3(.14, .18, 2.4), "654e40")
		for side in [-1, 1]:
			var origin = base + Vector3(0, 6.22, side)
			Art.piece(self, origin, Vector3(.14, .31, .14), "526762", "tube")
			if i == 4:
				continue
			var prev = origin
			for n in range(1, 9):
				var t = n / 8.0
				var point = origin + Vector3(15 * t, -sin(t * PI) * .76, 0)
				surface((point + prev) / 2, Vector3(prev.distance_to(point), .031, .031), "272828").rotation.z = atan2(
					point.y - prev.y, point.x - prev.x
				)
				prev = point
	# Strips of tall grass along the road verge, batched in one draw.
	var grass = MultiMeshInstance3D.new()
	var batch = MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	var blade = PrismMesh.new()
	blade.size = Vector3(.047, 1, .022)
	var leaf = ShaderMaterial.new()
	leaf.shader = preload("res://sawgrass.gdshader")
	blade.material = leaf
	batch.mesh = blade
	batch.instance_count = 7200
	var random = RandomNumberGenerator.new()
	random.seed = 922
	for i in batch.instance_count:
		var x = random.randf_range(-40, 21)
		var z = [7, -19, 33][i % 3] + (1 if i % 2 else -1) * random.randf_range(2.86, 3.65)
		var h = random.randf_range(.05, .31) * (.64 + .36 * sin(x * 1.4))
		var basis = Basis.from_euler(Vector3(random.randf_range(-.6, .6), x, .34))
		batch.set_instance_transform(
			i, Transform3D(basis * Basis.from_scale(Vector3(1, h, 1)), Vector3(x, h * .44, z))
		)
		batch.set_instance_color(i, Color("566331").lerp(Color("af984c"), random.randf()))
	grass.multimesh = batch
	grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(grass)


func break_near(pos, aim):
	for post in mailboxes:
		var v = post.position - pos
		if post.freeze and v.length() < 1.65 and v.normalized().dot(aim) > .48:
			post.freeze = false
			post.apply_central_impulse(aim * 31 + Vector3.UP * 12)
			post.apply_torque_impulse(Vector3(1, 1, 2))
			return true
	for i in fences.size():
		if i in broken:
			continue
		var delta = fences[i].position - pos
		if abs(delta.z) < 3 and abs(delta.x) < 1.6 and delta.x * aim.x > .2 and abs(delta.y) < 1:
			break_fence(i)
			return true
	return false


func break_fence(index, notify = true):
	if index in broken:
		return
	broken.append(index)
	var rail = fences[index]
	rail.collision_layer = 0
	rail.hide()
	for j in range(-2, 3):
		var point = rail.position + Vector3(0, 0, j)
		grid.set_point_solid(Vector2i(roundi(point.x), roundi(point.z)), false)
		if not notify:
			continue
		var plank = RigidBody3D.new()
		add_child(plank)
		plank.position = point
		plank.collision_layer = 4
		plank.collision_mask = 1
		var size = Vector3(.13, 1, .21)
		Art.box(plank, Vector3.ZERO, size)
		Art.piece(plank, Vector3.ZERO, size, "826549")
		plank.linear_velocity = Vector3(2, 2 + j * .3, j)
		plank.angular_velocity = Vector3(1, j, 4)
		get_tree().create_timer(8).timeout.connect(plank.queue_free)
	if notify:
		fence_broken.emit()
