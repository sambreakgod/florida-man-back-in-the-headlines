extends Node3D
var grid = AStarGrid2D.new()
var rng = RandomNumberGenerator.new()
var sun
const SIDING = ["c2bb96", "a8b8ad", "bd9874", "a0b3b7", "c4b797", "98a99a"]


func _ready():
	rng.seed = 1987
	grid.region = Rect2i(-52, -36, 105, 88)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	lighting()
	solid(Vector3(0, -0.25, 7), Vector3(112, 0.5, 94), "85814b", false)
	for s in [-1, 1]:
		solid(Vector3(s * 54, 1, 7), Vector3(1, 5, 94), "4a5735")
		solid(Vector3(0, 1, 7 + s * 45), Vector3(108, 5, 1), "4a5735")
	for z in [7, -19, 33]:
		surface(Vector3(-6, 0.012, z), Vector3(71, 0.02, 6), "c2a278")
		for edge in [-1, 1]:
			surface(Vector3(-6, 0.028, z + edge), Vector3(71, 0.014, 0.35), "a98b65")
	surface(Vector3(27, 0.05, 7), Vector3(9, 0.04, 89), "525453")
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
	surface(Vector3(3, 0.04, 25), Vector3(13, 0.08, 7), "507778")
	for side in [-1, 1]:
		solid(Vector3(3, 0.2, 25 + side * 3.6), Vector3(13, 0.46, 0.25), "c4bda7")
		solid(Vector3(3 + side * 6.5, 0.2, 25), Vector3(0.25, 0.46, 7), "c4bda7")
	Art.sign(self, Vector3(3, 0.28, 28.75), "CLOSED BY HEALTH DEPT", 0.006)
	surface(Vector3(-22, 0.02, 42), Vector3(30, 0.07, 14), "455c45")
	for i in 42:
		var p = Vector3(rng.randf_range(-37, -7), 0.1, rng.randf_range(35, 48))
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


func lighting():
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-49, -38, 0)
	sun.light_color = Color("ffe5bc")
	sun.light_energy = 2.2
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 62
	add_child(sun)
	var sky = Sky.new()
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("497eae")
	sky_mat.sky_horizon_color = Color("e8e4cc")
	sky.sky_material = sky_mat
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("cfdded")
	env.ambient_light_energy = 0.74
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
	Art.piece(body, Vector3.ZERO, size, tint)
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
	surface(post, Vector3(0.12, 1.12, 0.12), "68503b")
	surface(post + Vector3.UP * 0.63, Vector3(0.39, 0.31, 0.6), "777672")
	surface(post + Vector3(0.21, 0.82, 0), Vector3(0.04, 0.28, 0.076), "ad4035").rotation.x = (
		s * 0.22
	)
	var ac = p + Vector3(-3, 1.09, s * 2.86)
	surface(ac, Vector3(1.26, 0.52, 0.55), "b3b19e")
	for slit in 5:
		surface(
			ac + Vector3(0, slit * 0.073 - 0.16, s * 0.285), Vector3(1.09, 0.032, 0.025), "525453"
		)
	for j in 8:
		surface(p + Vector3(0, 0.18 + j * 0.32, -s * 2.52), Vector3(11, 0.025, 0.052), "8b8975")
	var paint = SIDING[rng.randi_range(0, 5)]
	if x == 0 and z == 0:
		solid(Vector3(0, 1.4, -2.5), Vector3(11, 2.8, 0.15), paint)
		for side in [-1, 1]:
			solid(Vector3(side * 5.5, 1.4, 0), Vector3(0.15, 2.8, 5), paint)
			solid(Vector3(side * 3.25, 1.4, 2.5), Vector3(4.5, 2.8, 0.15), paint)
		solid(Vector3(3, 0.26, -1), Vector3(3, 0.52, 1.7), "836c55")
		surface(Vector3(4, 0.62, -1), Vector3(0.69, 0.2, 1.3), "ded5b6")
		solid(Vector3(-3, 0.48, 0), Vector3(2, 0.96, 0.84), "84583b")
		surface(Vector3(-3, 1, 0), Vector3(0.56, 0.03, 0.46), "fff4cb")
		Art.sign(self, Vector3(0, 2.57, 2.65), "JIMMY", 0.008)
	else:
		solid(p + Vector3.UP * 1.4, Vector3(11, 2.8, 5), paint)
		surface(p + Vector3(0, 1.1, s * 2.54), Vector3(1.15, 2.2, 0.1), "664f44")
	solid(p + Vector3.UP * 2.91, Vector3(11.5, 0.22, 5.52), "777672")
	for side in [-1, 1]:
		var w = p + Vector3(side * 3, 1.65, s * 2.59)
		surface(w, Vector3(2.6, 1.28, 0.09), "eee4cc")
		surface(w + Vector3(0, 0, 0.07 * s), Vector3(2.39, 1.1, 0.08), "30434a")
		for j in 5:
			surface(w + Vector3(0, 0.4 - j * 0.17, 0.13 * s), Vector3(2.4, 0.052, 0.032), "949183").rotation.z = (
				0.03 * j
			)
		surface(p + Vector3(side * 3.25, 0.53, s * 2.59), Vector3(4.5, 0.4, 0.06), "985b41")
		for i in 5:
			weeds(p + Vector3(side * rng.randf_range(1.5, 5.4), 0, s * 2.99))
	surface(p + Vector3(0, 2.62, s * 3.1), Vector3(3.6, 0.12, 1.2), "966045").rotation.x = 0.17 * s
	for j in 6:
		if j != 3:
			surface(p + Vector3(-6, 0.52, j - 2), Vector3(0.15, 1.1, 0.26), "826549").rotation.z = (
				rng.randf_range(-0.23, 0.23)
			)
	solid(p + Vector3(-6, 0.57, 0.5), Vector3(0.14, 0.15, 5.6), "795d44")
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
	for i in 11:
		var frond = Art.joint(trunk, Vector3.UP * h / 2)
		frond.rotation.y = i * 2.4
		frond.rotation.x = rng.randf_range(-0.2, 0.78)
		Art.piece(frond, Vector3(0, 0, 1.2), Vector3(0.69, 0.23, 2.8), "65743a", "egg")
		Art.piece(frond, Vector3(0, -0.31, 2.78), Vector3(0.52, 0.11, 1.8), "586730", "egg").rotation.x = 0.43


func weeds(p):
	for i in 4:
		Art.piece(self, p + Vector3(0, 0.22, 0), Vector3(0.16, rng.randf_range(0.4, 0.98), 0.15), "6b7435", "cone").rotation = Vector3(
			randf() - 0.5, 0, randf() - 0.5
		)
