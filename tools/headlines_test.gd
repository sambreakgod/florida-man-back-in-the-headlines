extends SceneTree
# Run with --headless --fixed-fps 60. Never uses the player's save.
var game
var ui
var p
var news
var passes = 0
var failures = 0
const SAVE = "user://real_headlines_test.cfg"


func _initialize():
	call_deferred("run")


func check(ok, name):
	if ok:
		passes += 1
		print("PASS ", name)
	else:
		failures += 1
		push_error("FAIL " + name)


func ticks(n):
	for frame in n:
		await physics_frame


func tap(action, n = 1):
	Input.action_press(action)
	await ticks(n)
	Input.action_release(action)
	await ticks(2)


func spawn(resume):
	game = load("res://game.tscn").instantiate()
	game.SAVE = SAVE
	root.add_child(game)
	game.start(resume)
	ui = game.ui
	p = game.player
	news = game.news
	await ticks(8)


func dispose():
	paused = false
	game.set_physics_process(false)
	p.set_physics_process(false)
	for channel in game.audio.channels + [game.audio.engine]:
		channel.stop()
		channel.stream = null
	for i in 8:
		OS.delay_msec(32)
		await ticks(1)
	game.queue_free()
	await ticks(8)


func start(id):
	ui.headlines(id)
	news.start(id)
	check(news.active == id, "start " + id)


func printed(id):
	check(id in game.crazy.editions and ui.page == "real_story" and
		game.crazy.last.get("edition") == id and news.active == "", "print " + id)
	ui.back()
	check(ui.page == "headlines" and ui.real_selection == id, "return to source " + id)
	ui.resume()


func catch_in_zone(f, zone):
	f.advance((zone + .5) / 3 / .62, true, true)
	f.advance(.6, false, false)
	f.advance(4, false, false)
	f.advance(.1, true, true)
	for tick in 600:
		f.advance(1. / 60, false, f.tension < .62)
		if f.state != f.REEL:
			break
	check(f.state == f.LANDED and f.zone == zone, "land street " + f.IDS[zone])
	f.advance(.5, true, true)


func run():
	seed(260)
	RenderingServer.render_loop_enabled = false
	await spawn(false)
	var c = game.crazy
	ui.book()
	var opened = false
	for b in ui.panel.get_children():
		if b is Button and b.text == "Real headlines":
			b.pressed.emit()
			opened = true
			break
	check(opened and ui.page == "headlines", "desk opens from scoreboard")
	check(c.Editions.total() == 30 and news.Desk.SOURCES.size() == 5, "five new tracked editions")
	for id in news.Desk.SOURCES:
		var source = news.Desk.SOURCES[id]
		check(source[3].begins_with("https://") and c.Editions.story(id)[3] != source[0],
			"attributed report and separate in-game headline " + id)
		ui.headlines(id)
		await ticks(2)
		var fits = true
		for child in ui.panel.get_children():
			if child is ColorRect:
				for line in child.get_children():
					if line is Label and line.autowrap_mode != TextServer.AUTOWRAP_OFF:
						var limit = 204 if line.position.y < 200 else 380
						fits = fits and line.position.y + line.get_minimum_size().y <= limit
		check(fits, "report and objective fit " + id)
	game.stars = 1
	news.start("crossing")
	check(news.active.is_empty(), "pursuit blocks fast travel")
	game.stars = 0
	var props = game.props.size()
	start("takeout")
	await ticks(12)
	check(p.target == news.item, "spawn facing rubber gator")
	await tap("use")
	await ticks(25)
	check(p.carried == news.item, "rubber gator is a physical prop")
	await tap("use")
	await ticks(18)
	check(not "takeout" in c.editions, "dropping a toy does not score")
	await tap("use")
	await ticks(30)
	p.pitch = -.88
	p.arm.rotation.x = p.pitch
	await tap("toss")
	await ticks(110)
	check(news.active == "takeout" and not c.editions.has("takeout"), "low throw misses")
	check(news.item.position.distance_to(news.TOY) < .7, "missed throw resets the toy")
	start("takeout")
	await ticks(16)
	await tap("use")
	await ticks(32)
	await tap("toss")
	await ticks(40)
	printed("takeout")
	check(game.props.size() == props and not p.carried, "temporary toy removed")
	start("recycle")
	await ticks(14)
	await tap("use")
	await ticks(25)
	check(p.carried == news.item, "bin collected")
	Input.action_press("forward")
	for i in 120:
		await ticks(1)
		if news.near_gator():
			break
	Input.action_release("forward")
	await tap("use")
	check(news.caught and p.carried and not "recycle" in c.editions, "scoop alone does not print")
	Input.action_press("forward")
	for i in 240:
		await ticks(1)
		if p.position.distance_to(news.RELEASE) < 1.1:
			break
	Input.action_release("forward")
	await tap("use")
	printed("recycle")
	check(not p.carried and game.props.size() == props, "release restores free hands")
	start("street_bass")
	var f = ui.fishing
	check(f.street and f.camera.current and paused, "street camera owns fishing")
	catch_in_zone(f, 0)
	check(not "street_bass" in c.editions and f.state == f.AIM, "wrong catch retries")
	catch_in_zone(f, 1)
	printed("street_bass")
	check(game.records.is_empty() and not ui.fishing and p.skin.visible, "pier records unaffected")
	start("crossing")
	var w = ui.crossing
	await ticks(3)
	await tap("forward", 12)
	check(w.running and w.craft.position.z < 0 and paused, "run the wheel using movement input")
	w.advance(24., 1., 0.)
	check(w.failed and not "crossing" in c.editions, "crossing times out")
	await tap("jump")
	check(not w.failed and w.gate == 0, "retry the wheel with jump")
	for i in 500:
		w.advance(1. / 60, 1., 0.)
	check(w.failed and w.gate == 1, "straight line misses second gate")
	w.reset()
	for i in 1000:
		var goal = w.BUOYS[w.gate].x
		w.advance(1. / 60., 1., clampf((goal - w.craft.position.x) * 2., -1., 1.))
		if not ui.crossing or w.failed:
			break
	check(not ui.crossing and p.get_node("Pivot/Arm/Camera").current, "return to Jimmy's camera")
	printed("crossing")
	start("slow_lane")
	await ticks(5)
	check(p.vehicle == news.mower and news.gate == 0, "mower starts before gates")
	news.mower.position = Vector3(31., .1, -7.)
	news.patrol(.1)
	check(news.gate == 0, "missed gate does not count")
	start("slow_lane")
	await ticks(5)
	Input.action_press("forward")
	for i in 350:
		await ticks(1)
		if news.mower.position.z > 22.35:
			break
	Input.action_release("forward")
	check(news.gate == 3 and not "slow_lane" in c.editions, "three gates still need a stop")
	await tap("jump", 95)
	printed("slow_lane")
	check(c.editions.size() == 5, "all five saved")
	check(news.can_start("slow_lane"), "replay from the stopped mower")
	var best = c.editions.duplicate(true)
	if p.vehicle:
		p.vehicle.exit(true)
	await ticks(15)
	start("crossing")
	ui.crossing.leave()
	check(ui.page == "headlines" and news.active == "" and c.editions == best, "leave without reward")
	start("takeout")
	await ticks(10)
	await tap("use")
	ui.headlines()
	news.abandon()
	await ticks(5)
	check(game.props.size() == props and not p.carried and news.active == "", "abandon while holding toy")
	game.save_game()
	await dispose()
	await spawn(true)
	check(game.crazy.editions == best and news.active == "", "records survive Continue")
	ui.read_real("takeout")
	check(ui.page == "real_story", "previous edition is readable")
	await dispose()
	print(passes, " passed, ", failures, " failed")
	quit(1 if failures else 0)
