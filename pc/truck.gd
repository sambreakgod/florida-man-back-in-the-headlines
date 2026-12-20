extends CharacterBody3D
const BRAKE = 17.
var game
var power
var open_seat = false
var model = "pickup"
var turn = 0.0
var rear_lamps = StandardMaterial3D.new()
var lights
var hood
var driver
var speed = 0.0
var damage = 0
var wheels = []
var chassis = Node3D.new()
var suspension = preload("res://suspension.gd").new()
var wheel_column
var air = 0.0
var duration = .54


func _ready():
	collision_layer = 8
	collision_mask = 15
	lights = SpotLight3D.new()
	lights.position = Vector3(0, 1.1, -2.32)
	lights.light_energy = 4
	lights.light_color = Color("ffe5bd")
	lights.spot_range = 18
	lights.spot_angle = 35
	lights.rotation.x = -.12
	lights.visible = false
	add_child(lights)
	open_seat = model in ["mower", "rocket", "throne"]
	if model in ["rocket", "throne"]:
		power = preload("res://odd_rides.gd").new()
		power.build(self)
		return
	if model == "mower":
		build_mower()
		group_visuals()
		return
	Art.box(self, Vector3(0, 0.76, 0), Vector3(2, 1.4, 4.6))
	hood = Art.piece(
		self,
		Vector3(0, .73, 0),
		Vector3(2, .65, 4.6),
		{"pickup": "994931", "van": "345548", "sedan": "525f77"}[model]
	)
	var paint = {"pickup": "994931", "van": "345548", "sedan": "525f77"}[model]
	panel(0, 1.33, -.38, 1.84, .72, 1.72, "30434a")
	Art.piece(self, Vector3(0, 1.36, -1.26), Vector3(1.83, .72, .06), "475860").rotation.x = .33
	panel(0, 1.055, -.41, 1.98, .16, 1.89, paint)
	panel(0, .85, -2.313, .96, .29, .045, "23282a")
	for i in 4:
		panel(0, .735 + i * .073, -2.343, .91, .018, .022, "aba295")
	rear_lamps.albedo_color = Color("88251b")
	rear_lamps.emission_enabled = true
	rear_lamps.emission = Color("ff3214")
	rear_lamps.emission_energy_multiplier = 0
	for side in [-1, 1]:
		var x = side * .955
		panel(x, 1.37, .425, .125, .72, .15, paint)
		Art.piece(self, Vector3(x, 1.37, -1.22), Vector3(.10, .74, .10), paint).rotation.x = .33
		panel(x, 1.37, -.33, .054, .69, .062, "242929")
		panel(side * 1.021, .97, .13, .042, .044, .24, "343d42")
		panel(side * 1.05, 1.23, -1.05, .27, .045, .07, "343d42")
		panel(side * 1.18, 1.3, -1.05, .19, .17, .10, "242929")
		panel(side * 1.18, 1.3, -.991, .166, .14, .015, "777672")
		panel(side * 1.015, .55, 0, .06, .095, 4.25, "343d42")
		panel(side * .86, .96, 2.322, .26, .32, .062, "242929")
		Art.piece(self, Vector3(side * .86, .96, 2.36), Vector3(.20, .24, .035), "993123").material_override = rear_lamps
		panel(side * .86, .89, 2.382, .19, .04, .01, "e2d9bf")
	if model == "pickup":
		panel(0, 1.32, 2.307, .36, .068, .035, "242929")
		panel(0, 1.15, 2.305, 1.42, .028, .03, "673629")
		for i in 7:
			panel((i - 3) * .225, 1.115, 1.33, .07, .035, 1.54, "343d42")
	panel(0, .794, 2.345, .55, .211, .03, "e2d9bf")
	panel(0, .35, 2.29, .14, .12, .31, "242929")
	if model == "van":
		panel(0, 1.57, 1.01, 2, 1.47, 2.52, "345548")
		panel(0, 2.06, -.76, 2, .68, 1.29, "345548")
		for s in [-1, 1]:
			Art.sign(self, Vector3(1.015 * s, 1.68, 1), "CREEK MART", .005).rotation.y = PI * .5 * s
	elif model == "sedan":
		panel(0, 1.62, .04, 1.84, .19, 2.78, "525f77")
		panel(0, 1.31, .63, 1.86, .57, 1.37, "30434a")
		panel(0, 1.08, 1.8, 2, .27, .98, "525f77")
	else:
		panel(0, 1.78, -.38, 2, .14, 2, "b88153")
	panel(0, 1.08, 1.38, 1.74, 0.06, 1.63, "51382f")
	panel(0, 1.18, 2.21, 2, 0.4, 0.16, "994931")
	for side in [-1, 1]:
		panel(0, 0.55, side * 2.31, 2.08, 0.18, 0.13, "777672")
		panel(side * 0.94, 1.18, 1.32, 0.15, 0.43, 1.88, "994931")
		panel(side * 0.72, 0.87, -2.31, 0.42, 0.22, 0.06, "fcdd94")
		panel(side * 0.86, 1, 2.31, 0.23, 0.38, 0.05, "993123")
		for end in [-1, 1]:
			for j in 8:
				var a = PI * (j + .5) / 8
				var rim = Art.piece(
					self,
					Vector3(side * 1.01, .415 + .49 * sin(a), end * 1.49 + .49 * cos(a)),
					Vector3(.16, .09, .205),
					"343d42"
				)
				rim.rotation.x = -a
			var wheel = Art.joint(self, Vector3(side, 0.4, end * 1.49))
			wheels.append(wheel)
			Art.piece(wheel, Vector3.ZERO, Vector3(0.84, 0.32, 0.84), "202022", "tube").rotation.z = (
				PI / 2
			)
			Art.piece(wheel, Vector3(side * 0.17, 0, 0), Vector3(0.06, 0.49, 0.49), "875a42", "egg")
			Art.piece(wheel, Vector3(side * 0.21, 0.12, 0), Vector3(0.055, 0.08, 0.08), "aba295")
	var plate = Art.sign(self, Vector3(0, .799, 2.367), "G8R BAIT", .00165)
	if plate is Label3D:
		plate.modulate = Color("223b36")
		plate.outline_size = 0
	group_visuals()


func group_visuals():
	# Collision stays on the rigid root. Pitch and roll pivot near axle height.
	add_child(chassis)
	chassis.position.y = .49
	for child in get_children():
		if child != chassis and not child is CollisionShape3D and child not in wheels:
			child.reparent(chassis, false)
			child.position.y -= .49


func panel(x, y, z, w, h, d, tint):
	if model != "pickup" and tint in ["994931", "51382f", "954327"]:
		return
	Art.piece(self, Vector3(x, y, z), Vector3(w, h, d), tint)


func title():
	return power.LABEL[model] if power else model.capitalize()


func prompt():
	return "Drive %s   ×%d" % [title(), game.crazy.VEHICLES[model][0]]


func interact(player):
	driver = player
	player.vehicle = self
	player.skin.visible = open_seat
	if open_seat:
		player.skin.position = basis.z * .46
		player.skin.ride_mower(true)
		player.skin.rotation.y = rotation.y
	player.collision_layer = 0
	player.target = null
	player.yaw = rotation.y
	player.pitch = -0.26


func exit(force = false):
	if (abs(speed) > 1 or air > 0) and not force:
		game.say("Brake before getting out.")
		return
	for offset in [basis.x * 1.75, -basis.x * 1.75, basis.z * 3.25]:
		var query = PhysicsShapeQueryParameters3D.new()
		query.shape = driver.capsule.shape
		query.transform = Transform3D(Basis.IDENTITY, position + offset + Vector3.UP * 1.0)
		if force or get_world_3d().direct_space_state.intersect_shape(query).is_empty():
			driver.position = position + offset + Vector3.UP * 0.12
			driver.skin.show()
			if open_seat:
				driver.skin.ride_mower(false)
			driver.velocity = Vector3.ZERO
			driver.vehicle = null
			driver.collision_layer = 2
			driver = null
			air = 0
			position.y = .1
			speed = 0
			return
	game.say("Doors blocked. Find a clear spot.")


func takeoff(seconds):
	duration = seconds
	air = seconds


func _physics_process(dt):
	lights.visible = driver != null and (game.weather.night or game.weather.storm)
	var brake = Input.is_action_pressed("jump")
	if power:
		power.step(dt, brake)
	if not open_seat:
		rear_lamps.emission_energy_multiplier = (
			1.7 if driver and Input.is_action_pressed("jump") else (.38 if lights.visible else .01)
		)
	if not driver:
		if suspension.moving():
			turn = move_toward(turn, 0., dt * 5)
			suspension.animate(self, dt)
		return
	var throttle = Input.get_axis("back", "forward")
	var steering = Input.get_axis("right", "left")
	var old = rotation
	turn = move_toward(turn, steering, dt * 5)
	rotate_y(turn * dt * clamp(speed * .31, -1.65, 1.65) * (1 - damage * .003))
	if test_move(global_transform, Vector3.ZERO):
		rotation = old
	var boosting = power and power.boost > 0
	var limit = (
		game.balance.top_speed
		* {"pickup": 1.0, "van": .78, "sedan": 1.37, "mower": .8, "rocket": .74, "throne": .63}[model]
		* (1 - damage * .005)
	)
	if boosting:
		limit = 17.8 * (1. - damage * .003)
		throttle = 1.
	speed = move_toward(
		speed,
		0 if brake else throttle * (limit if throttle > 0 else 6.0),
		(
			dt
			* (
				BRAKE
				if brake or throttle * speed < 0
				else (16 if boosting else (6 if throttle else 3))
			)
		)
	)
	if hood:
		hood.rotation.z = damage * .0012
		hood.position.y = .24 - damage * .0016
	velocity = (
		velocity.lerp(-basis.z * speed, 1 - exp(-dt * (8 if game.weather.storm else 24)))
		if abs(speed) > 1
		else -basis.z * speed
	)
	if abs(speed) > 1:
		driver.yaw = lerp_angle(driver.yaw, rotation.y, dt * 2)
	var before = position
	var hit = move_and_collide(velocity * dt)
	game.chapel.drive(self, before, dt)
	if before.z < 37.8 and position.z >= 37.8 and abs(position.x + 13) < 1.45 and velocity.z > 5:
		takeoff(.54)
		game.crazy.add("launch")
	if air > 0:
		air = maxf(0, air - dt)
		position.y = .1 + (18 if duration == .54 else 15) * air * (duration - air)
		if air == 0:
			if (
				duration == .54
				and position.distance_to(game.press.wildlife.animals.gator.global_position) < 1.85
			):
				game.crazy.add("gator")
			suspension.impulse.y -= 1.9
			game.audio.cue("splash" if duration == .54 else "thump")
	if hit:
		suspension.impulse.x -= clampf(speed, -16, 16) * .086
	suspension.animate(self, dt)
	if hit:
		var body = hit.get_collider()
		if body.has_meta("stock") and absf(speed) > 2.5:
			game.market.strike(
				body,
				velocity,
				game.market.new_chain(model, "vehicle"),
				"booster" if boosting else ""
			)
			speed *= .79
			return
		if body.has_meta("fence") and abs(speed) > 3:
			game.park.break_fence(body.get_meta("fence"))
			speed *= .7
			return
		if body.has_meta("post"):
			if abs(speed) > 3:
				game.crazy.add("post")
			body.freeze = false
			body.apply_central_impulse(velocity * body.mass + Vector3.UP * 12)
			body.apply_torque_impulse(Vector3(0, 2, 3))
			return
		if body is RigidBody3D:
			body.apply_central_impulse(velocity * body.mass)
			if body in game.props and absf(speed) > 2.5:
				game.market.track(body, game.market.new_chain(model, "vehicle"), velocity)
		if abs(speed) > 4:
			damage = min(100, damage + int(abs(speed) * 2))
			game.crash(body, self)
		speed *= -0.22


func build_mower():
	Art.box(self, Vector3(0, .54, 0), Vector3(1.2, 1, 1.92))
	panel(0, .24, 0, 1.42, .21, 1.55, "433b32")
	hood = Art.piece(self, Vector3(0, .73, -.61), Vector3(.82, .66, .86), "c99144")
	var steering = MeshInstance3D.new()
	steering.mesh = TorusMesh.new()
	steering.mesh.inner_radius = .195
	steering.mesh.outer_radius = .225
	steering.mesh.rings = 32
	steering.mesh.ring_segments = 8
	steering.mesh.material = Art.material("242929")
	wheel_column = Art.joint(self, Vector3(0, 1.23, -.284))
	wheel_column.rotation.x = .73
	wheel_column.add_child(steering)
	Art.piece(wheel_column, Vector3.ZERO, Vector3(.421, .033, .033), "343d42")
	Art.piece(wheel_column, Vector3(0, 0, .106), Vector3(.034, .033, .203), "343d42")
	Art.piece(self, Vector3(0, 1.075, -.38), Vector3(.05, .42, .05), "343d42", "tube").rotation.x = .58
	var rng = RandomNumberGenerator.new()
	rng.seed = 19
	for n in 38:
		var at = Vector3(rng.randf_range(-.46, .46), .51, rng.randf_range(-.46, .46))
		var size = rng.randf_range(.08, .19)
		Art.piece(hood, at, Vector3(size, .028, size * .78), "362317", "egg")
		Art.piece(
			hood,
			at + Vector3(.018, .012, 0),
			Vector3(size * .55, .019, size * .43),
			"975329",
			"egg"
		)
		Art.piece(
			hood,
			Vector3(.51 if n % 2 else -.51, at.x, at.z),
			Vector3(.03, size, size),
			"362317",
			"egg"
		)
	panel(0, .7, -1.05, .67, .29, .04, "292d2a")
	panel(0, .93, -1.05, .57, .11, .05, "fff0ad")
	panel(0, .6, .53, .67, .18, .61, "292724")
	panel(0, .88, .81, .67, .59, .13, "292724")
	for side in [-1, 1]:
		for end in [-1, 1]:
			var w = Art.joint(self, Vector3(side * .54, .31, end * .61))
			wheels.append(w)
			for k in 5:
				var a = TAU * k / 5
				Art.piece(
					w,
					Vector3(side * .154, .12 * sin(a), .12 * cos(a)),
					Vector3(.035, .04, .04),
					"423929",
					"egg"
				)
			Art.piece(w, Vector3.ZERO, Vector3(.62, .26, .62), "211f21", "tube").rotation.z = PI / 2
			Art.piece(w, Vector3(side * .14, 0, 0), Vector3(.04, .36, .36), "b88739", "egg")
