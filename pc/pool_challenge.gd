extends Node3D
# A portable challenge. Completion lives in the scrapbook, attempts are transient.
const RING = Vector3(3, .18, 25)
const RACK = Vector3(5, .49, 19.5)
const RADIUS = 1.36
var game
var cone
var remaining = 0.0
var active = false
var target
var ring
var objective = ""


func setup(owner_game):
	game = owner_game
	cone = preload("res://prop.tscn").instantiate()
	cone.game = game
	cone.kind = "cone"
	cone.position = RACK
	game.props.append(cone)
	game.add_child(cone)
	ring = Art.joint(self, RING)
	for i in 32:
		var a = i * TAU / 32
		var point = Vector3(sin(a) * RADIUS, 0, cos(a) * RADIUS)
		Art.piece(ring, point, Vector3(.31, .17, .19), "ce4a26" if i % 8 < 6 else "f4e6b8").rotation.y = a
	for side in [-1, 1]:
		Art.piece(self, Vector3(3 + side * 1.4, .07, 20.5), Vector3(.12, .03, 1.28), "e5ca83")
	Art.piece(self, Vector3(3, .07, 21.12), Vector3(2.9, .03, .1), "e5ca83")
	for i in 3:
		Art.piece(
			self, Vector3(-1.4 + i * .32, .42, 28.35), Vector3(.05, .78, .05), "777672", "tube"
		)
	Art.piece(self, Vector3(-1.08, .81, 28.35), Vector3(.69, .06, .06), "777672")
	var board = Vector3(7, 1.18, 20.85)
	Art.piece(self, board, Vector3(2.6, 1.32, .13), "2c524c")
	Art.piece(self, board - Vector3.UP * .7, Vector3(.16, 1.05, .08), "805537")
	Art.sign(self, board - Vector3(0, 0, .09), "NO DIVING\nNO REFUNDS", .006).rotation.y = PI


func launch(item):
	if active and item == cone:
		remaining = 2.6


func reset_cone():
	remaining = 0
	cone.linear_velocity = Vector3.ZERO
	cone.angular_velocity = Vector3.ZERO
	cone.rotation = Vector3.ZERO
	cone.position = RACK
	cone.sleeping = false
	game.say("June   /   That's why we don't have a diving team. Try again.")


func advance(dt):
	active = game.stage == 3 and not "pool" in game.articles
	if not active:
		return
	var held = game.player.carried == cone
	if held:
		remaining = 0
	target = RING if held or remaining > 0 else cone.position
	objective = "Grab the cone behind Burt’s trailer."
	if held:
		objective = "Throw the cone into the floating ring."
	if remaining > 0:
		objective = "Wait for the splash…"
		remaining -= dt
		var delta = cone.position - RING
		if (
			delta.y < .48
			and delta.y > -.2
			and Vector2(delta.x, delta.z).length() < RADIUS - .12
			and cone.linear_velocity.y < 0
		):
			active = false
			remaining = 0
			game.marker.visible = false
			game.unlock("pool")
			return
		if remaining <= 0:
			reset_cone()
	elif not held and (cone.position.distance_to(RACK) > 5 or cone.position.y < -.5):
		reset_cone()
	game.marker.visible = true
	game.marker.text = "▼   BULLSEYE" if held or remaining > 0 else "▼   POOL CONE"
	game.marker.position = target + Vector3.UP * 1.2
