extends RigidBody3D
const TYPES = {
	"rubber gator": [1.3, .42, .32, .98],
	"flamingo": [2.0, 0.39, 1.02, 0.64],
	"bin": [12, 0.74, 1.05, 0.74],
	"chair": [5, 0.65, 0.95, 0.61],
	"cone": [3, 0.46, 0.72, 0.46],
	"trolley": [21, 0.72, 1.0, 1.1],
	"bottle": [0.45, 0.13, 0.35, 0.13],
	"tyre": [10, 0.83, 0.29, 0.83],
	"box": [6, 0.65, 0.58, 0.65]
}
var kind
var game
var hinge
var spring_speed = 0.
var last_throw = -10000


func _ready():
	collision_layer = 4
	collision_mask = 15
	continuous_cd = true
	contact_monitor = true
	max_contacts_reported = 5
	body_entered.connect(impact)
	var data = TYPES[kind]
	mass = data[0]
	var size = Vector3(data[1], data[2], data[3])
	Art.box(self, Vector3.ZERO, size)
	match kind:
		"rubber gator":
			preload("res://news_art.gd").rubber_toy(self)
		"flamingo":
			part(0, 0.11, 0, 0.33, 0.28, 0.57, "d46576", "egg")
			hinge = Art.joint(self, Vector3(0, .13, -.19))
			part(0, 0.28, -0.21, 0.09, 0.38, 0.1, "dc7686", "tube")
			part(0, 0.45, -0.23, 0.15, 0.13, 0.18, "ec8b96", "egg")
			part(0, 0.43, -0.34, 0.08, 0.064, 0.11, "252121")
			for node in get_children():
				if node is MeshInstance3D and node.position.y > .2:
					node.reparent(hinge, false)
					node.position -= hinge.position
			for x in [-0.07, 0.07]:
				part(x, -0.25, 0, 0.026, 0.53, 0.026, "413e39")
		"tyre":
			for i in 14:
				var a = TAU * i / 14
				part(sin(a) * 0.31, 0, cos(a) * 0.31, 0.19, 0.29, 0.19, "202121").rotation.y = a
		"chair", "trolley":
			var cart = kind == "trolley"
			var tint = "777672" if cart else "d6cba9"
			part(0, -0.06, 0, 0.64, 0.09, size.z, tint)
			part(0, 0.21, size.z * 0.44, 0.64, 0.51, 0.06, tint)
			for s in [-1, 1]:
				for f in [-1, 1]:
					part(0.27 * s, -0.26, f * size.z * 0.4, 0.06, 0.45, 0.06, tint)
					if cart:
						part(0.27 * s, -0.44, f * 0.44, 0.13, 0.13, 0.13, "242526", "egg")
				if cart:
					for i in 5:
						part(s * 0.31, i * 0.08, 0, 0.03, 0.035, 1, tint)
		"box":
			Art.piece(self, Vector3.ZERO, size, "ab8051")
			part(0, 0, 0, 0.13, 0.588, 0.656, "c4a06e")
		"bin":
			Art.piece(self, Vector3.ZERO, size, "365249", "tube")
			hinge = Art.joint(self, Vector3(0, .48, .36))
			Art.piece(hinge, Vector3(0, 0, -.36), Vector3(.83, .1, .83), "253a31", "tube")
			Art.piece(hinge, Vector3(0, .077, -.36), Vector3(.21, .063, .05), "283330")
		"cone":
			Art.piece(self, Vector3.ZERO, size, "ce5a21", "cone")
			part(0, 0, 0, 0.27, 0.12, 0.27, "e7e2ce", "tube")
			part(0, -0.33, 0, 0.48, 0.06, 0.48, "272726")
		"bottle":
			part(0, -0.05, 0, 0.13, 0.25, 0.13, "34532b", "tube")
			part(0, 0.12, 0, 0.06, 0.11, 0.06, "34532b", "tube")

	set_physics_process(hinge != null)


func _physics_process(dt):
	# Decorative joints follow the rigid body without changing its collision box.
	var bin = kind == "bin"
	var direction = basis.inverse() * linear_velocity
	var target = maxf(0., -basis.y.y) * 1.37 if bin else clampf(-direction.z * .026, -.34, .34)
	spring_speed += ((target - hinge.rotation.x) * (74. if bin else 166.) - spring_speed * 7.) * dt
	hinge.rotation.x = clampf(
		hinge.rotation.x + spring_speed * dt, -.001 if bin else -.49, 1.7 if bin else .49
	)
	if bin and hinge.rotation.x <= 0 and spring_speed < 0:
		spring_speed *= -.27


func part(x, y, z, w, h, d, tint, shape = "box"):
	return Art.piece(self, Vector3(x, y, z), Vector3(w, h, d), tint, shape)


func interact(player):
	game.crazy.flights.erase(self)
	game.market.moving.erase(self)
	player.carried = self
	player.skin.play("pickup", 0.45)
	add_collision_exception_with(player)
	sleeping = false
	gravity_scale = 0
	angular_velocity = Vector3.ZERO
	last_throw = -10000


func follow(goal, dt):
	linear_velocity = (goal - position).limit_length(1.2) * min(18, 1 / dt)
	angular_velocity = -rotation * 5
	if position.distance_to(game.player.position) > 3:
		game.player.release(false)


func launch_velocity(dir):
	return dir * (15.0 / sqrt(1 + mass * 0.19))


func release(dir):
	gravity_scale = 1
	linear_velocity = launch_velocity(dir)
	angular_velocity = Vector3(3, 1, 0) * dir.length()
	if dir != Vector3.ZERO:
		last_throw = Time.get_ticks_msec()
	# A challenge may retire the prop before this timer fires.
	get_tree().create_timer(0.25).timeout.connect(restore_collision)


func restore_collision():
	if game.player.carried != self:
		remove_collision_exception_with(game.player)


func impact(body):
	game.market.contact(self, body)
	if body in game.fleet and not body.driver and self in game.crazy.flights:
		game.crazy.landed(self, "dent", "air_dent")
		game.crazy.flights.erase(self)
		game.audio.cue("thump")
	if hinge:
		spring_speed += minf(7, linear_velocity.length() + angular_velocity.length() * .48)

	if Time.get_ticks_msec() - last_throw < 2300 and body.has_method("react"):
		last_throw = -10000
		game.impact.call_deferred(body, self)


func prompt():
	return "Carry " + kind
