extends Node3D
var SAVE = "user://test.cfg" if "--park-test" in OS.get_cmdline_user_args() else "user://gator.cfg"
const CAST = [
	[
		"Burt",
		0,
		10,
		"fight",
		"Man of the Month, baby. Bet you can't even toss that pink bird into my yard!"
	],
	["Darla", -6, 6, "report", "I run the park watch. My binoculars have a payment plan."],
	["Skip", 13, 4, "flee", "Don't tell the bar I'm good for it."],
	["Moe", -16, 10, "fight", "A dent is just a signature. Need a truck fixed?"],
	["June", 4, -6, "report", "Pool's closed. Even the mosquitoes got a rash."],
	["Sheriff Ray", 19, 8, "report", "Keep it uneventful, Jimmy."]
]
var balance = preload("res://balance.gd").new()
var park
var player
var truck
var sheriff
var residents = []
var props = []
var audio = preload("res://sound.gd").new()
var ui
var stage = 0
var articles = []
var clock = 0.0
var stars = 0
var seen = false
var last_seen = Vector3.ZERO
var search = 0.0
var pool
var bird
var flying = false
var flight = 0.0
var marker
var autosave = 0.0


func _ready():
	add_child(audio)
	ui = preload("res://interface.tscn").instantiate()
	ui.game = self
	add_child(ui)


func start(resume):
	park = preload("res://park.tscn").instantiate()
	add_child(park)
	ui.apply_video()
	player = preload("res://jimmy.tscn").instantiate()
	player.game = self
	player.position = Vector3(0, 0.12, -0.5)
	player.yaw = PI
	add_child(player)
	player.pivot.rotation.y = PI
	player.facing = Vector3.BACK
	player.skin.rotation.y = PI
	truck = preload("res://truck.tscn").instantiate()
	truck.game = self
	truck.position = Vector3(6, 0.1, 7)
	truck.rotation.y = -PI / 2
	add_child(truck)
	for row in CAST:
		var actor = preload("res://resident.tscn").instantiate()
		actor.game = self
		actor.position = Vector3(row[1], 0.08, row[2])
		actor.title = row[0]
		actor.temper = row[3]
		actor.line = row[4]
		actor.deputy = row == CAST.back()
		residents.append(actor)
		add_child(actor)
	sheriff = residents.back()
	for row in [
		["flamingo", 0, 4],
		["chair", 2, 4],
		["box", -2, 4],
		["bin", -4, 4],
		["trolley", 9, 4],
		["tyre", -3, 7],
		["bottle", 3, 4],
		["cone", 10, 4],
		["bin", 32, 2],
		["chair", 34, 20],
		["flamingo", 15, 11],
		["tyre", -28, -27],
		["box", -29, -26]
	]:
		var prop = preload("res://prop.tscn").instantiate()
		prop.game = self
		prop.kind = row[0]
		prop.position = Vector3(row[1], 0.72, row[2])
		props.append(prop)
		add_child(prop)
	bird = props[0]
	pool = preload("res://pool_challenge.gd").new()
	add_child(pool)
	pool.setup(self)
	marker = Art.sign(self, Vector3.ZERO, "", 0.006)
	marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	if resume:
		restore()
	ui.resume()
	if not resume:
		say("7:12 AM    /    Burt won Florida Man of the Month?! I want that title.", 6)
		save_game()


func _physics_process(dt):
	if not player:
		return
	clock += dt
	audio.update(player, dt)
	autosave += dt
	if autosave > 25:
		save_game()
	marker.visible = stage < 3
	if stage == 0:
		residents[0].timer = 5
		marker.position = residents[0].position + Vector3.UP * 2.65
		marker.text = "▼   MONTHLY CHAMP"
	elif stage == 1 and player.carried != bird:
		marker.position = bird.position + Vector3.UP
		marker.text = "▼   BURT'S FLAMINGO"
	else:
		marker.position = Vector3(0, 1.45, 10)
		marker.text = "▼   BURT'S YARD"
	if stage in [1, 2]:
		if player.carried == bird:
			stage = 2
		if flying:
			flight += dt
			if (
				abs(bird.position.x) < 5.4
				and bird.position.z >= 9.0
				and bird.position.z <= 11.6
				and bird.position.y < 3
			):
				stage = 3
				flying = false
				unlock("paradise")
			elif flight > 3:
				reset_bird()
		elif (
			player.carried != bird
			and (stage == 2 or bird.position.distance_to(Vector3(0, 0.5, 4)) > 7)
		):
			reset_bird()
	pool.advance(dt)
	if stars:
		seen = (
			sheriff.position.distance_to(player.position) < 24
			and clear_line(sheriff.position, player.position)
		)
		if seen:
			last_seen = player.position
			search = balance.search_seconds
		else:
			search -= dt
			if search <= 0:
				stars = 0
				say("The sheriff lost your trail.")


func reset_bird():
	flying = false
	stage = 1
	bird.position = Vector3(0, 0.65, 4)
	bird.rotation = Vector3.ZERO
	bird.linear_velocity = Vector3.ZERO
	bird.angular_velocity = Vector3.ZERO


func nearest():
	var best
	var score = 2.65
	for item in residents + props + [truck]:
		var delta = item.position - player.position
		if item == truck:
			delta -= truck.basis.z * clamp(delta.dot(truck.basis.z), -1.9, 1.9)
		delta.y = 0
		var dot = delta.normalized().dot(-player.pivot.basis.z)
		var cost = delta.length() + 0.9 * (1 - dot)
		if (
			cost < score
			and abs(item.position.y - player.position.y) < 2.35
			and clear_line(player.position, item.position)
		):
			best = item
			score = cost
	return best


func clear_line(a, b):
	var query = PhysicsRayQueryParameters3D.create(a + Vector3.UP, b + Vector3.UP, 1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func say(message, seconds = 4):
	ui.message.text = message
	ui.message_time = seconds


func chat(actor, line):
	if actor == residents[0] and stage == 0:
		stage = 1
		reset_bird()
		save_game()
	say(actor.title + "   /   " + line, 6)


func thrown(prop):
	audio.cue("launch")
	pool.launch(prop)
	if prop == bird and stage == 2:
		flying = true
		flight = 0
	if prop.kind in ["tyre", "trolley"]:
		unlock(prop.kind)


func strike(attack, direction):
	for actor in residents + props:
		var offset = actor.position - player.position
		if (
			offset.length() < 2.05
			and offset.normalized().dot(direction) > 0.42
			and clear_line(player.position, actor.position)
		):
			audio.cue("thump")
			if actor in residents:
				actor.react(player.position, 35 if attack == "kick" else 22)
				disturb(actor)
			else:
				actor.apply_central_impulse((direction + Vector3.UP * 0.35) * 18)
			return


func disturb(victim):
	for actor in residents:
		if (
			actor != victim
			and actor.position.distance_to(player.position) < 9
			and clear_line(actor.position, player.position)
		):
			actor.react(player.position)
	alert(player.position)


func impact(actor, prop):
	actor.react(prop.position, int(clamp(prop.mass * 4, 10, 45)))
	disturb(actor)
	if prop != bird:
		unlock("hit")


func crash(body):
	audio.cue("thump")
	if body in residents:
		body.react(truck.position, 48)
	alert(truck.position)
	unlock("crash")


func alert(point):
	stars = 1
	search = balance.search_seconds
	last_seen = point
	sheriff.repath = 0


func arrest():
	respawn()
	player.position = Vector3(32, 0.15, 34)
	unlock("arrest")
	say("Released outside the sheriff's office.")
	save_game()


func respawn():
	if player.vehicle:
		truck.exit(true)
	player.release(false)
	player.position = Vector3(0, 0.12, 0)
	player.health = 100
	player.skin.play("idle", 0.1)
	player.velocity = Vector3.ZERO
	player.stagger = 0
	stars = 0
	for actor in residents:
		actor.state = "idle"
		actor.timer = 3


func unlock(id):
	if articles.has(id):
		return
	audio.cue("splash" if id == "pool" else "press")
	articles.append(id)
	save_game()
	ui.reveal(id)


func save_game():
	autosave = 0
	var data = ConfigFile.new()
	var location = player.position
	if player.vehicle:
		location = Vector3.ZERO
	for pair in [
		["stage", min(stage, 1) if stage < 3 else 3],
		["articles", articles],
		["position", location],
		["yaw", player.yaw],
		["health", player.health],
		["truck", truck.transform],
		["damage", truck.damage]
	]:
		data.set_value("park", pair[0], pair[1])
	if data.save(SAVE) != OK:
		say("Could not save progress.")


func restore():
	var data = ConfigFile.new()
	if data.load(SAVE) != OK:
		say("Save unreadable. Starting fresh.")
		return
	stage = data.get_value("park", "stage", 0)
	articles = data.get_value("park", "articles", [])
	player.position = data.get_value("park", "position", Vector3.ZERO)
	player.yaw = data.get_value("park", "yaw", PI)
	player.pivot.rotation.y = player.yaw
	player.facing = -player.pivot.basis.z
	player.skin.rotation.y = player.yaw
	player.health = data.get_value("park", "health", 100)
	truck.transform = data.get_value("park", "truck", truck.transform)
	truck.damage = data.get_value("park", "damage", 0)
