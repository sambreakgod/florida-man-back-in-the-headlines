extends CharacterBody3D
var game
var model = "pickup"
var turn = 0.0
var lights
var hood
var driver
var speed = 0.0
var damage = 0
var wheels = []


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
	Art.box(self, Vector3(0, 0.76, 0), Vector3(2, 1.4, 4.6))
	hood = Art.piece(
		self,
		Vector3(0, .73, 0),
		Vector3(2, .65, 4.6),
		{"pickup": "994931", "van": "345548", "sedan": "525f77"}[model]
	)
	panel(0, 1.31, -0.38, 1.9, 0.82, 1.82, "30434a")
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
			panel(side * 0.92, 1.38, -0.38 + end * 0.85, 0.14, 0.76, 0.15, "954327")
			var wheel = Art.joint(self, Vector3(side, 0.4, end * 1.49))
			wheels.append(wheel)
			Art.piece(wheel, Vector3.ZERO, Vector3(0.84, 0.32, 0.84), "202022", "tube").rotation.z = (
				PI / 2
			)
			Art.piece(wheel, Vector3(side * 0.17, 0, 0), Vector3(0.06, 0.49, 0.49), "875a42", "egg")
			Art.piece(wheel, Vector3(side * 0.21, 0.12, 0), Vector3(0.055, 0.08, 0.08), "aba295")
	Art.sign(self, Vector3(0, 0.83, 2.322), "G8R BAIT", 0.0026)


func panel(x, y, z, w, h, d, tint):
	if model != "pickup" and tint in ["994931", "51382f", "954327"]:
		return
	Art.piece(self, Vector3(x, y, z), Vector3(w, h, d), tint)


func prompt():
	return "Drive " + model


func interact(player):
	driver = player
	player.vehicle = self
	player.skin.hide()
	player.collision_layer = 0
	player.target = null
	player.yaw = rotation.y
	player.pitch = -0.26


func exit(force = false):
	if abs(speed) > 1 and not force:
		game.say("Brake before getting out.")
		return
	for offset in [basis.x * 1.75, -basis.x * 1.75, basis.z * 3.25]:
		var query = PhysicsShapeQueryParameters3D.new()
		query.shape = driver.capsule.shape
		query.transform = Transform3D(Basis.IDENTITY, position + offset + Vector3.UP * 1.0)
		if force or get_world_3d().direct_space_state.intersect_shape(query).is_empty():
			driver.position = position + offset + Vector3.UP * 0.12
			driver.skin.show()
			driver.velocity = Vector3.ZERO
			driver.vehicle = null
			driver.collision_layer = 2
			driver = null
			speed = 0
			return
	game.say("Doors blocked. Find a clear spot.")


func _physics_process(dt):
	lights.visible = driver != null and (game.weather.night or game.weather.storm)
	if not driver:
		return
	var throttle = Input.get_axis("back", "forward")
	var steering = Input.get_axis("right", "left")
	var old = rotation
	turn = move_toward(turn, steering, dt * 5)
	rotate_y(turn * dt * clamp(speed * .31, -1.65, 1.65) * (1 - damage * .003))
	if test_move(global_transform, Vector3.ZERO):
		rotation = old
	var brake = Input.is_action_pressed("jump")
	var limit = (
		game.balance.top_speed
		* {"pickup": 1.0, "van": .78, "sedan": 1.37}[model]
		* (1 - damage * .005)
	)
	speed = move_toward(
		speed,
		0 if brake else throttle * (limit if throttle > 0 else 6.0),
		dt * (17 if brake or throttle * speed < 0 else (6 if throttle else 3))
	)
	hood.rotation.z = damage * .0012
	hood.position.y = .73 - damage * .0016
	velocity = (
		velocity.lerp(-basis.z * speed, 1 - exp(-dt * (8 if game.weather.storm else 24)))
		if abs(speed) > 1
		else -basis.z * speed
	)
	for w in wheels:
		w.rotate_x(-speed * dt / 0.42)
	if abs(speed) > 1:
		driver.yaw = lerp_angle(driver.yaw, rotation.y, dt * 2)
	var hit = move_and_collide(velocity * dt)
	if hit:
		var body = hit.get_collider()
		if body.has_meta("fence") and abs(speed) > 3:
			game.park.break_fence(body.get_meta("fence"))
			speed *= .7
			return
		if body.has_meta("post"):
			body.freeze = false
			body.apply_central_impulse(velocity * body.mass + Vector3.UP * 12)
			body.apply_torque_impulse(Vector3(0, 2, 3))
			return
		if body is RigidBody3D:
			body.apply_central_impulse(velocity * body.mass)
		if abs(speed) > 4:
			damage = min(100, damage + int(abs(speed) * 2))
			game.crash(body, self)
		speed *= -0.22
