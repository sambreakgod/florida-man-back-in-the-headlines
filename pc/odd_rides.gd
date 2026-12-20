extends RefCounted
const BOOST = 2.35
const SHOT = 5.25
const COOL = {"rocket": 6., "throne": 3.}
const LABEL = {"rocket": "Rocket trolley", "throne": "Porcelain throne"}
var car
var jets = []
var boost = 0.
var cooldown = 0.
var lever


func build(body):
	car = body
	Art.box(car, Vector3(0, .57, 0), Vector3(1.34, 1.13, 2.01))
	var paint = "345548" if car.model == "rocket" else "8a403a"
	Art.piece(car, Vector3(0, .282, 0), Vector3(1.07, .123, 1.94), paint)
	for side in [-1, 1]:
		Art.piece(car, Vector3(.493 * side, .367, 0), Vector3(.087, .067, 1.97), "777672")
		for end in [-1, 1]:
			var wheel = Art.joint(car, Vector3(.563 * side, .271, end * .705))
			car.wheels.append(wheel)
			Art.piece(wheel, Vector3.ZERO, Vector3(.534, .207, .534), "222625", "tube").rotation.z = (
				PI / 2
			)
			Art.piece(wheel, Vector3(.111 * side, 0, 0), Vector3(.335, .039, .335), "777672", "tube").rotation.z = (
				PI / 2
			)
			Art.piece(wheel, Vector3(.142 * side, 0, 0), Vector3(.088, .131, .131), paint, "egg")
			for j in 5:
				var a = j * TAU / 5.
				Art.piece(
					wheel,
					Vector3(.137 * side, .104 * cos(a), .104 * sin(a)),
					Vector3(.042, .041, .041),
					"343d42"
				)
	car.wheel_column = Art.joint(car, Vector3(0, 1.165, -.108))
	Art.piece(car, Vector3(0, .823, -.231), Vector3(.081, .741, .081), "777672", "tube").rotation.x = .346
	Art.piece(car.wheel_column, Vector3.ZERO, Vector3(.68, .06, .06), "777672")
	for side in [-1, 1]:
		Art.piece(car.wheel_column, Vector3(.207 * side, 0, 0), Vector3(.252, .073, .073), paint)
	if car.model == "rocket":
		trolley()
	else:
		throne()
	car.group_visuals()
	car.lights.position = Vector3(0, .23, -1.02)


func trolley():
	Art.piece(car, Vector3(0, .615, .483), Vector3(.56, .54, .489), "7f412b")
	Art.piece(car, Vector3(0, .78, .47), Vector3(.599, .098, .537), "242929")
	# Welded wire basket, with an open cut-out for Jimmy's knees.
	for side in [-1, 1]:
		Art.piece(car, Vector3(.426 * side, .475, -.274), Vector3(.046, .044, 1.422), "777672")
		Art.piece(car, Vector3(.426 * side, 1.046, -.463), Vector3(.068, .069, 1.079), "777672")
		for j in 4:
			Art.piece(
				car, Vector3(.43 * side, .56 + j * .124, -.524), Vector3(.023, .025, .93), "b3b19e"
			)
		for j in 8:
			Art.piece(
				car,
				Vector3(.43 * side, .755, -.964 + j * .127),
				Vector3(.021, .553, .022),
				"777672"
			)
		var tube = Vector3(.421 * side, .773, .579)
		Art.piece(car, tube, Vector3(.322, .796, .322), "953827", "tube").rotation.x = PI / 2
		Art.piece(car, tube - Vector3.BACK * .393, Vector3(.315, .301, .315), "d48c32", "egg")
		for z in [-.234, .248]:
			Art.piece(car, tube + Vector3.BACK * z, Vector3(.345, .068, .345), "777672", "tube").rotation.x = (
				PI / 2
			)
		Art.piece(car, tube + Vector3.BACK * .45, Vector3(.27, .173, .27), "343d42", "tube").rotation.x = (
			PI / 2
		)
		Art.piece(car, tube + Vector3.BACK * .54, Vector3(.18, .027, .18), "171919", "tube").rotation.x = (
			PI / 2
		)
		jets.append(nozzle(tube + Vector3.BACK * .56, false))
	for j in 8:
		Art.piece(car, Vector3((j - 3.5) * .113, .76, -.976), Vector3(.023, .575, .024), "777672")
	for j in 6:
		Art.piece(car, Vector3(0, .488 + .109 * j, -.981), Vector3(.874, .023, .024), "b3b19e")
	for j in 3:
		Art.piece(car, Vector3((j - 1) * .23, .62, -.775), Vector3(.209, .34, .163), ["d7b991", "953827", "466b36"][j]).rotation.z = (
			(j - 1) * .21
		)
	plate("EXPRESS", "953827")


func throne():
	var porcelain = "e1ddc9"
	Art.piece(car, Vector3(0, .498, .456), Vector3(.405, .357, .499), porcelain, "tube")
	Art.piece(car, Vector3(0, .637, .416), Vector3(.686, .414, .788), porcelain, "egg")
	var seat = MeshInstance3D.new()
	seat.mesh = TorusMesh.new()
	seat.mesh.inner_radius = .193
	seat.mesh.outer_radius = .318
	seat.mesh.material = Art.material("805537")
	seat.position = Vector3(0, .796, .383)
	seat.scale = Vector3(1., .53, 1.37)
	car.add_child(seat)
	Art.piece(car, Vector3(0, .959, .868), Vector3(.732, .654, .261), porcelain)
	Art.piece(car, Vector3(0, 1.312, .868), Vector3(.78, .071, .314), porcelain)
	lever = Art.joint(car, Vector3(.295, 1.175, 1.017))
	Art.piece(lever, Vector3(.076, 0, 0), Vector3(.173, .047, .048), "dca749")
	for side in [-1, 1]:
		var p = Vector3(.376 * side, .628, -.65)
		Art.piece(car, p, Vector3(.18, .64, .18), "777672", "tube").rotation.x = PI / 2
		Art.piece(car, p - Vector3.BACK * .313, Vector3(.212, .098, .212), "345548", "tube").rotation.x = (
			PI / 2
		)
		Art.piece(car, p + Vector3(.0, 0, .326), Vector3(.173, .171, .17), "777672", "egg")
		Art.piece(car, p + Vector3(0, -.118, .323), Vector3(.166, .263, .165), "777672", "tube")
		jets.append(nozzle(p - Vector3.BACK * .38, true))
	# Spare roll on a brass bracket.
	Art.piece(car, Vector3(-.45, 1.12, .874), Vector3(.224, .032, .032), "dca749")
	Art.piece(car, Vector3(-.495, 1.12, .874), Vector3(.198, .165, .198), "f4edcf", "tube").rotation.z = (
		PI / 2
	)
	Art.piece(car, Vector3(-.495, .996, .967), Vector3(.158, .243, .012), "f4edcf")
	plate("G8R LOO", "345548")


func plate(text, tint):
	var p = Vector3(0, .469, .986)
	Art.piece(car, p, Vector3(.522, .166, .038), tint)
	var label = Art.sign(car, p + Vector3.BACK * .022, text, .00148)
	if label is Label3D:
		label.layers = 1
		label.outline_size = 1


func nozzle(at, water):
	var fx = CPUParticles3D.new()
	fx.emitting = false
	fx.one_shot = water
	fx.amount = 104 if water else 50
	fx.lifetime = .47 if water else .19
	fx.position = at
	fx.local_coords = not water
	fx.spread = 9. if water else 11.
	fx.direction = Vector3(0, .196, -1) if water else Vector3.BACK
	fx.initial_velocity_min = 11.3 if water else 4.1
	fx.initial_velocity_max = 13.6 if water else 8.1
	fx.gravity = Vector3.DOWN * (10. if water else .5)
	fx.scale_amount_min = .45
	fx.scale_amount_max = 1.13
	fx.mesh = SphereMesh.new()
	fx.mesh.radial_segments = 7
	fx.mesh.rings = 3
	fx.mesh.radius = .079
	fx.mesh.height = .16
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fx.mesh.material = mat
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fx.color_ramp = Gradient.new()
	fx.color_ramp.colors = (
		PackedColorArray([Color("89cfd9"), Color("e0f5ee"), Color("77acc7")])
		if water
		else PackedColorArray([Color("fff1aa"), Color("fa8b27"), Color("983926")])
	)
	car.add_child(fx)
	return fx


func reset():
	cooldown = 0.
	boost = 0.
	for jet in jets:
		jet.emitting = false
	if lever:
		lever.rotation.z = 0.


func step(dt, brake):
	cooldown = maxf(0, cooldown - dt)
	boost = maxf(0, boost - dt)
	if car.driver and Input.is_action_just_pressed("toss") and cooldown <= 0 and car.air <= 0:
		if car.model == "throne":
			for jet in jets:
				jet.restart()
			car.game.audio.cue("splash")
			flush()
			cooldown = COOL.throne
		elif not brake:
			car.game.audio.cue("launch")
			boost = BOOST
			cooldown = COOL.rocket
	if brake or not car.driver:
		boost = 0.
	if car.model == "rocket":
		for jet in jets:
			jet.emitting = boost > 0
	else:
		lever.rotation.z = -.86 * clampf((cooldown - 2.48) * 3., 0., 1.)


func flush():
	var game = car.game
	var market = game.market
	var axis = -car.basis.z
	var best = SHOT
	var target
	for stand in market.stalls:
		var delta = stand.position - car.position
		var distance = delta.length()
		if not stand.collision_layer or distance > best or axis.dot(delta.normalized()) < .95:
			continue
		if market.reaches(car.position, stand.position, SHOT, stand):
			best = distance
			target = stand
	var chain = market.new_chain("flush", "vehicle")
	if target:
		game.crazy.add("flush")
		market.strike(target, axis, chain)
	for item in game.props:
		var offset = item.position - car.position
		if (
			axis.dot(offset.normalized()) > .92
			and market.reaches(car.position, item.position, best)
		):
			var spray = axis * 9. + Vector3.UP * 3.
			item.apply_central_impulse(spray * item.mass)
			market.track(item, chain, spray)


func hint():
	if boost > 0:
		return "BOOST   %.1f s" % boost
	var action = "Boost" if car.model == "rocket" else "Flush"
	return (
		action + "   %.1f s" % cooldown if cooldown > 0 else Controls.hint("toss") + "   " + action
	)
