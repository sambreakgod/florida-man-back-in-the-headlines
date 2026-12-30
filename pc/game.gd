extends Node3D
var SAVE = "user://test.cfg" if "--park-test" in OS.get_cmdline_user_args() else "user://gator.cfg"
const Checkpoint = preload("res://checkpoint.gd")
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
var fleet = []
var season = preload("res://season.gd").new()
var records = {}
var press
var weather
var backup
var sheriff
var residents = []
var props = []
var audio = preload("res://sound.gd").new()
var ui
var chapel
var market
var news
var crazy = preload("res://crazy.gd").new()
var articles = []
var clock = 0.0
var stars = 0
var combo_until = -1.0
var last_alert = -10.0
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
	var saved = null
	var recovered = false
	if resume:
		saved = Checkpoint.read(SAVE)
		if saved == null:
			saved = Checkpoint.read(SAVE + Checkpoint.BACKUP)
			if saved == null:
				ui.unreadable_save()
				return
			recovered = true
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
	fleet.append(truck)
	for spec in [
		["van", 27, -21],
		["sedan", 22, 33],
		["mower", -10, 30],
		["rocket", 30., 5.],
		["throne", -29., 31.]
	]:
		var car = preload("res://truck.tscn").instantiate()
		car.game = self
		car.model = spec[0]
		car.position = Vector3(spec[1], .1, spec[2])
		car.rotation.y = PI
		fleet.append(car)
		add_child(car)
	park.fence_broken.connect(on_breach)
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
	backup = preload("res://resident.tscn").instantiate()
	backup.game = self
	backup.deputy = true
	backup.title = "Deputy Jo"
	backup.position = Vector3(31, .1, 33)
	add_child(backup)
	residents.append(backup)
	for row in [
		["flamingo", 0, 4],
		["chair", 2, 4],
		["box", -2, 4],
		["bin", -4, 4],
		["trolley", 9, 4],
		["tyre", -3, 7],
		["bottle", 3, 4],
		["cone", 11.5, 4],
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
	weather = preload("res://weather.gd").new()
	add_child(weather)
	weather.setup(self)
	season.setup(self)
	press = preload("res://press_camera.gd").new()
	add_child(press)
	press.setup(self)
	crazy.setup(self)
	chapel = preload("res://chapel.gd").new()
	add_child(chapel)
	chapel.setup(self)
	market = preload("res://market.gd").new()
	add_child(market)
	market.setup(self)
	news = preload("res://real_challenges.gd").new()
	add_child(news)
	news.setup(self)
	if resume:
		restore(saved)
		if recovered:
			say("Recovered the last good backup. Save to repair your main file.", 8.)
	ui.resume()
	if not resume:
		say("Esc   /   Real headlines and garage     •     F2   /   Hide HUD", 6)
		save_game()


func _physics_process(dt):
	if not player:
		return
	clock += dt
	audio.update(player, dt)
	autosave += dt
	if autosave > 25:
		save_game()
	marker.hide()
	# Let a challenge see the whole throw segment before Crazy advances it.
	news.advance(dt)
	if get_tree().paused:
		return
	crazy.advance(dt)
	if flying:
		flight += dt
		if (
			abs(bird.position.x) < 5.4
			and bird.position.z >= 9
			and bird.position.z <= 11.6
			and bird.position.y < 3
		):
			flying = false
			crazy.landed(bird, "paradise", "air_bird")
			unlock("paradise")
		elif flight > 3:
			flying = false
	pool.advance(dt)
	weather.advance(dt)
	season.advance(dt)
	if news.active == "":
		season.show_waypoint()
	if stars:
		seen = (
			sheriff.position.distance_to(player.position) < 24
			and clear_line(sheriff.position, player.position)
		)
		if (
			stars >= 2
			and backup.position.distance_to(player.position) < 22
			and clear_line(backup.position, player.position)
		):
			seen = true
		if seen:
			last_seen = player.position
			search = balance.search_seconds
		else:
			search -= dt
			if search <= 0:
				stars = 0
				say("The sheriff lost your trail.")
				crazy.add("escape")
				season.record("escape")


func nearest():
	var best
	var score = 2.65
	for item in residents + props + fleet:
		var delta = item.position - player.position
		if item in fleet:
			var reach = .72 if item.open_seat else 1.9
			delta -= item.basis.z * clamp(delta.dot(item.basis.z), -reach, reach)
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
	var box = news.dispenser
	var to_box = box.READER - player.position
	to_box.y = 0
	var facing = to_box.normalized().dot(-player.pivot.basis.z)
	if (to_box.length() + .9 * (1. - facing) < score and facing > 0.
			and absf(player.position.y) < 1.7 and clear_line(player.position, box.READER)):
		return box
	return best


func clear_line(a, b):
	var query = PhysicsRayQueryParameters3D.create(a + Vector3.UP, b + Vector3.UP, 1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func say(message, seconds = 4):
	ui.message.text = message
	ui.message_time = seconds


func on_gesture(index):
	if index == 2:
		audio.cue("fart")
	var witness
	var closest = INF
	for actor in residents:
		var distance = actor.position.distance_to(player.position)
		if actor.deputy or actor.state not in ["idle", "walk"] or actor.stun > 0:
			continue
		if distance > 6 or not clear_line(actor.position, player.position):
			continue
		actor.state = "talk"
		actor.timer = 2.4
		actor.skin.play("disgust", 1.4)
		if distance < closest:
			witness = actor
			closest = distance
	if witness and ui.message_time <= 0:
		var lines = [
			"Find anything worth keeping?",
			"That's why we don't share lawn chairs.",
			"I thought they fixed the septic tank!"
		]
		say(witness.title + "   /   " + lines[index], 3)


func chat(actor, line):
	season.visit(actor)
	say(actor.title + "   /   " + line, 6)


func thrown(prop):
	audio.cue("launch")
	pool.launch(prop)
	crazy.toss(prop)
	market.track(prop, market.new_chain(prop.kind, "throw"), prop.linear_velocity)
	if prop == season.bottle:
		season.flight = 3
	if prop == bird:
		flying = true
		flight = 0
	if prop.kind in ["tyre", "trolley"]:
		unlock(prop.kind)


func strike(attack, direction):
	if market.swing(player.position, direction, attack):
		return
	if park.break_near(player.position, direction):
		audio.cue("thump")
		return
	for actor in residents + props:
		var offset = actor.position - player.position
		if (
			offset.length() < 2.05
			and offset.normalized().dot(direction) > 0.42
			and clear_line(player.position, actor.position)
		):
			audio.cue("thump")
			if actor in residents:
				crazy.add(attack)
				var finisher = clock < combo_until and attack == "kick"
				actor.react(player.position, 48 if finisher else (35 if attack == "kick" else 22))
				combo_until = clock + .98 if attack == "punch" else -1.0
				if finisher:
					say("ONE-TWO   /   Jimmy’s Sunday special")
				disturb(actor)
			else:
				var impulse = (direction + Vector3.UP * 0.35) * 18
				actor.apply_central_impulse(impulse)
				market.track(actor, market.new_chain(attack, "melee"), impulse / actor.mass)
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
	crazy.add("hit")
	actor.react(prop.position, int(clamp(prop.mass * 4, 10, 45)))
	disturb(actor)
	if prop != bird:
		unlock("hit")


func on_breach():
	crazy.add("fence")
	audio.cue("thump")
	alert(player.position)
	season.record("fence")


func crash(body, car):
	crazy.collision(body)
	audio.cue("thump")
	if body in residents:
		body.react(car.position, 48)
	alert(car.position)
	unlock("crash")


func alert(point):
	stars = min(3, stars + 1) if stars > 0 and clock - last_alert > 1.5 else max(1, stars)
	last_alert = clock
	season.reputation = max(-50, season.reputation - 2)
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
	news.clear()
	press.close()
	if player.vehicle:
		player.vehicle.exit(true)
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
	if id in press.shots or id in ["boot", "bass", "catfish"]:
		ui.reveal(id)


func save_game():
	autosave = 0
	var data = ConfigFile.new()
	data.set_value("checkpoint", "version", 1)
	var location = player.position
	if player.vehicle:
		location = Vector3.ZERO
	for pair in [
		["crazy", crazy.history],
		["last", crazy.last],
		["editions", crazy.editions],
		["headline_times", news.best_ms],
		["dress", crazy.dressed],
		["look", crazy.look],
		["ride", crazy.favorite],
		["articles", articles],
		["position", location],
		["yaw", player.yaw],
		["health", player.health],
		["truck", truck.transform],
		["damage", truck.damage],
		["cars", [[fleet[1].transform, fleet[1].damage], [fleet[2].transform, fleet[2].damage]]],
		["friends", season.friends],
		["reputation", season.reputation],
		["route", season.route],
		["hour", weather.hour],
		["photos", press.shots],
		["records", records],
		["broken", park.broken]
	]:
		data.set_value("park", pair[0], pair[1])
	if not Checkpoint.write(SAVE, data):
		say("Could not save progress. Check available disk space and try again.")
		return false
	return true


func restore(data):
	records = data.get_value("park", "records", {})
	press.shots = data.get_value("park", "photos", {})
	crazy.history = data.get_value("park", "crazy", [])
	crazy.editions = data.get_value("park", "editions", {})
	news.restore_times(data.get_value("park", "headline_times", {}))
	crazy.last = data.get_value("park", "last", {})
	var legacy = "dress" if data.get_value("park", "dress", false) else "shorts"
	crazy.wear(data.get_value("park", "look", legacy))
	var saved_ride = data.get_value("park", "ride", "rocket")
	if saved_ride in ["rocket", "throne", "mower"]:
		crazy.favorite = saved_ride
	articles = data.get_value("park", "articles", [])
	player.position = data.get_value("park", "position", Vector3.ZERO)
	player.yaw = data.get_value("park", "yaw", PI)
	player.pivot.rotation.y = player.yaw
	player.facing = -player.pivot.basis.z
	player.skin.rotation.y = player.yaw
	player.health = data.get_value("park", "health", 100)
	truck.transform = data.get_value("park", "truck", truck.transform)
	truck.damage = data.get_value("park", "damage", 0)

	season.friends = data.get_value("park", "friends", [])
	season.reputation = data.get_value("park", "reputation", 0)
	season.route = clampi(data.get_value("park", "route", 0), 0, 2)
	weather.hour = data.get_value("park", "hour", 7.2)
	for index in data.get_value("park", "broken", []):
		if index is int and index >= 0 and index < park.fences.size():
			park.break_fence(index, false)
	var cars = data.get_value("park", "cars", [])
	for i in cars.size():
		fleet[i + 1].transform = cars[i][0]
		fleet[i + 1].damage = cars[i][1]
	# The save has no live driver or flight timer. Ground vehicles saved mid-jump.
	for car in fleet:
		car.position.y = .1
