extends Node3D
const Desk = preload("res://news_desk.gd")
const SetArt = preload("res://news_art.gd")
const WINDOW = Vector3(34., 0., -5.55)
const TOY = Vector3(29.3, .32, -5.55)
const RELEASE = Vector3(-9., .13, 36.)
const MOWER_START = Vector3(27., .1, -15.)
const GATES = [Vector3(27., 0, -8.), Vector3(27., 0, 3.), Vector3(27., 0, 14.)]
const STOP = Vector3(27., 0, 27.)
var game
var active = ""
var stage
var item
var gator
var case
var caught = false
var elapsed = 0.
# Scores and times are independent. A fast run should never replace a
# higher-scoring front page, and an older save may have scores but no times.
var best_ms = {}
var result_line = ""
var gate = 0
var stopped = 0.
var hint = ""
var last_position = Vector3.ZERO
var mower
var dispenser


func setup(world):
	game = world
	mower = game.fleet[3]
	dispenser = preload("res://news_box.gd").new()
	add_child(dispenser)
	dispenser.setup(game)


func restore_times(saved):
	best_ms.clear()
	if not saved is Dictionary:
		return
	for id in Desk.SOURCES:
		var value = saved.get(id)
		if value is int and value > 0 and id in game.crazy.editions:
			best_ms[id] = value


func record_time(id, seconds):
	var ms = maxi(1, roundi(seconds * 1000.))
	var improved = not id in best_ms or ms < best_ms[id]
	if improved:
		best_ms[id] = ms
	result_line = "%s   /   %s" % [Desk.duration(ms),
		"NEW BEST TIME" if improved else "BEST  " + Desk.duration(best_ms[id])]


func block_reason(id):
	var p = game.player
	if game.stars or p.stagger > 0 or p.dodging > 0 or p.cooldown > 0:
		return "Lose the sheriff and finish your current action to travel."
	if p.carried and p.carried != item:
		return "Put down the item first."
	if p.vehicle:
		if p.vehicle != mower:
			return "Step out of the vehicle first."
		if absf(mower.speed) > 1. or mower.air > 0.:
			return "Brake to a stop before restarting or switching challenges."
	if id == "slow_lane":
		for car in game.fleet:
			if car != mower and car.position.distance_to(MOWER_START) < 3.65:
				return "Another vehicle is on the start line. Move it before driving."
	return ""


func can_start(id):
	return id in Desk.SOURCES and block_reason(id) == ""


func start(id):
	if not can_start(id):
		return
	if game.player.vehicle:
		mower.exit(true)
	clear()
	game.crazy.file()
	game.season.waypoint = ""
	game.ui.message_time = 0.
	active = id
	result_line = ""
	stage = Art.joint(self, Vector3.ZERO)
	match id:
		"takeout":
			place(Vector3(28., .12, WINDOW.z), -PI / 2, -.15)
			SetArt.window(stage, WINDOW)
			item = game.market.prop("rubber gator", TOY)
			hint = "Pick up the rubber gator and face the drive-thru."
		"recycle":
			place(Vector3(-9., .12, 25.4), PI, -.26)
			item = game.market.prop("bin", Vector3(-9., .61, 26.8))
			gator = game.press.wildlife.animals.gator.duplicate()
			stage.add_child(gator)
			gator.scale = Vector3.ONE * .38
			SetArt.ring(stage, RELEASE, 1.64)
			hint = "Grab the bin. Get close to the wandering gator."
		"slow_lane":
			SetArt.road(stage, GATES, STOP)
			case = SetArt.soda(mower)
			mower.position = MOWER_START
			mower.rotation = Vector3(0, PI, 0)
			mower.speed = 0.
			mower.turn = 0.
			mower.velocity = Vector3.ZERO
			mower.air = 0.
			mower.damage = 0
			last_position = mower.position
			place(MOWER_START, PI, -.26)
			mower.interact(game.player)
			hint = "Drive south through the three orange gates."
		"street_bass":
			place(Vector3(27., .12, -6.1), PI, -.29)
			SetArt.flood(stage)
			game.ui.start_fishing(true)
			return
		"crossing":
			game.ui.start_crossing()
			return
	game.ui.resume()


func place(at, yaw, pitch):
	var p = game.player
	p.position = at
	p.velocity = Vector3.ZERO
	p.yaw = yaw
	p.pitch = pitch
	p.pivot.rotation.y = yaw
	p.arm.rotation.x = pitch
	p.skin.rotation.y = yaw
	p.facing = -p.pivot.basis.z
	p.target = null
	p.skin.idle.reset()


func abandon():
	clear()
	game.ui.resume()


func clear():
	if active == "":
		return
	if item:
		if game.player.carried == item:
			# The temporary prop leaves the world, so it needs no drop or throw.
			game.player.carried = null
			game.player.guide.hide()
		if game.player.target == item:
			game.player.target = null
		game.crazy.flights.erase(item)
		game.market.moving.erase(item)
		game.props.erase(item)
		item.queue_free()
	if case:
		case.queue_free()
	stage.queue_free()
	item = null
	case = null
	stage = null
	gator = null
	active = ""
	hint = ""
	gate = 0
	stopped = 0.
	caught = false
	elapsed = 0.
	game.marker.hide()


func finish(seconds = -1.):
	if active == "":
		return
	var id = active
	record_time(id, elapsed if seconds < 0. else seconds)
	clear()
	# An already full stunt combo must never silently swallow a clipping.
	if game.crazy.actions.size() >= game.crazy.LIMIT:
		game.crazy.file()
	game.crazy.add(id)
	game.crazy.file()
	game.ui.real_selection = id
	game.ui.read_real(id, game.crazy.last, result_line)


func advance(dt):
	if active == "":
		return
	elapsed += dt
	match active:
		"takeout":
			drive_thru()
		"recycle":
			bin_run()
		"slow_lane":
			patrol(dt)


func drive_thru():
	if item in game.crazy.flights:
		# track_throws keeps the last simulated position until it updates.
		var before = game.crazy.flights[item].from
		var now = item.position
		if before.x < WINDOW.x and now.x >= WINDOW.x:
			var through = before.lerp(now, (WINDOW.x - before.x) / (now.x - before.x))
			if absf(through.z - WINDOW.z) < 1.2 and through.y > .84 and through.y < 2.54:
				game.audio.cue("salute")
				finish()
				return
		if game.crazy.flights[item].time < 1.45:
			return_toy()
	elif game.player.carried != item and item.position.distance_to(TOY) > 10.:
		return_toy()
	if game.player.carried == item:
		hint = "Aim through the serving window. %s to throw." % Controls.hint("toss")
		game.season.marker(WINDOW + Vector3.UP * 2.1, "SNAP SHACK")
	else:
		hint = "Pick up the rubber gator. A dropped toy won’t count."
		game.season.marker(item.position, "RUBBER GATOR")


func return_toy():
	game.crazy.flights.erase(item)
	game.market.moving.erase(item)
	item.position = TOY
	item.linear_velocity = Vector3.ZERO
	item.angular_velocity = Vector3.ZERO
	item.rotation = Vector3.ZERO
	item.sleeping = false
	game.say("Missed! The rubber gator is back at the start.", 2.)


func near_gator():
	var offset = gator.global_position - game.player.position
	offset.y = 0.
	return offset.length() < 2.2 and offset.dot(-game.player.pivot.basis.z) > .0


func bin_run():
	var p = game.player
	if not caught:
		gator.position = Vector3(-9. + 1.1 * sin(elapsed * 1.5), .14, 30.5 + .45 * cos(elapsed * 2.))
		gator.rotation.y = -PI / 2 + .8 * sin(elapsed * 1.5)
		if p.carried != item:
			game.season.marker(item.position, "GREEN BIN")
			hint = "Pick up the green bin."
		else:
			game.season.marker(gator.position, "GATOR")
			hint = "Walk up to the gator and face it."
			if near_gator():
				hint = "%s   Scoop up the gator" % Controls.hint("use")
	else:
		if p.carried != item:
			gator.reparent(stage, false)
			gator.scale = Vector3.ONE * .38
			caught = false
			return
		item.hinge.rotation.x = 1.36
		gator.position.y = .36 + .035 * sin(elapsed * 9)
		game.season.marker(RELEASE, "RELEASE")
		hint = "Carry the bin into the gold ring by the water."
		if p.position.distance_to(RELEASE) < 1.75:
			hint = "%s   Release the gator" % Controls.hint("use")


func bin_action():
	if active != "recycle" or game.player.carried != item:
		return false
	if caught:
		if Input.is_action_just_pressed("use") and game.player.position.distance_to(RELEASE) < 1.75:
			game.audio.cue("splash")
			finish()
		return true
	if Input.is_action_just_pressed("use") and near_gator():
		caught = true
		game.audio.cue("thump")
		gator.reparent(item, false)
		gator.scale = Vector3.ONE * .26
		gator.position = Vector3(0, .36, .16)
		gator.rotation = Vector3(.37, 0, 0)
		return true
	return false


func patrol(dt):
	if game.player.vehicle != mower:
		clear()
		game.say("You left the mower. Restart from Real headlines.")
		return
	var now = mower.position
	if gate < GATES.size():
		var point = GATES[gate]
		if last_position.z < point.z and now.z >= point.z and absf(now.x - point.x) <= 2.5:
			gate += 1
			game.audio.cue("press")
		if gate < GATES.size():
			game.season.marker(GATES[gate], "GATE %d / 3" % (gate + 1))
			hint = "Drive south through gate %d of 3." % (gate + 1)
			if now.z >= GATES[gate].z:
				hint = "Missed gate! Reverse past it and drive through facing south."
	last_position = now
	if gate < GATES.size():
		return
	game.season.marker(STOP, "SHERIFF CHECK")
	var inside = absf(now.x - STOP.x) < 2.65 and absf(now.z - STOP.z) < 4.5
	var brake = Controls.hint("jump")
	hint = "Hold %s to stop inside the gold bay." % brake
	if now.z > STOP.z + 4.5:
		hint = "Overshot! Reverse into the gold bay."
	elif now.z + mower.speed * mower.speed / (2. * mower.BRAKE) > STOP.z - 3. and not inside:
		hint = "%s    /    BRAKE NOW" % brake
	stopped = stopped + dt if inside and absf(mower.speed) < .45 else 0.
	if stopped >= .55:
		finish()
