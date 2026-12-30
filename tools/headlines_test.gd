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


func press_button(prefix):
	for child in ui.panel.get_children():
		if child is Button and not child.disabled and child.text.begins_with(prefix):
			child.pressed.emit()
			return true
	return false


func check_buttons(screen):
	var seen = []
	var fits = true
	for child in ui.panel.get_children():
		if child is Button:
			var box = Rect2(child.position, child.custom_minimum_size.max(child.get_minimum_size()))
			fits = fits and Rect2(0, 0, 1280, 720).encloses(box)
			for previous in seen:
				if previous.intersects(box):
					print("Overlapping button: ", child.text)
					fits = false
			seen.append(box)
	check(fits, "buttons fit " + screen)


func printed(id):
	check(id in game.crazy.editions and ui.page == "real_story" and
		game.crazy.last.get("edition") == id and news.active == "", "print " + id)
	check(news.best_ms.get(id, 0) > 0, "timed result " + id)
	check_buttons("printed " + id)
	var following = news.Desk.next_story(game.crazy.editions, id)
	if following != "":
		check(press_button("Next") and ui.page == "headlines" and
			ui.real_selection == following, "next unfinished from " + id)
		ui.read_real(id)
	else:
		check(press_button("Sunday edition") and ui.page == "sunday", "unlock Sunday special")
		check_buttons("Sunday")
		ui.back()
		check(ui.page == "headlines", "Sunday back to desk")
		ui.read_real(id)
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


func damage_primary():
	var incomplete = ConfigFile.new()
	incomplete.set_value("checkpoint", "version", 1)
	incomplete.set_value("park", "position", Vector3.ZERO)
	check(incomplete.save(SAVE) == OK, "simulate interrupted save")


func blocked_continue():
	# A bad primary with no good backup must never start free roam.
	for path in [SAVE, SAVE + ".bak", SAVE + ".pending"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	var old = ConfigFile.new()
	old.set_value("park", "position", Vector3.ONE)
	old.save(SAVE)
	var store = load("res://checkpoint.gd")
	check(store.read(SAVE) != null, "legacy checkpoint without version can load")
	damage_primary()
	var before = FileAccess.get_file_as_string(SAVE)
	game = load("res://game.tscn").instantiate()
	game.SAVE = SAVE
	root.add_child(game)
	game.start(true)
	await ticks(4)
	check(game.player == null and game.ui.page == "unreadable", "block Continue on damaged file")
	check(FileAccess.get_file_as_string(SAVE) == before, "no fresh autosave over damaged file")
	game.ui.back()
	check(game.ui.page == "home", "return safely from damaged file warning")
	game.queue_free()
	paused = false
	await ticks(4)


func inputs():
	var controls = root.get_node("Controls")
	var keyboard = InputEventKey.new()
	keyboard.physical_keycode = KEY_E
	keyboard.keycode = KEY_E
	keyboard.pressed = true
	var pad = InputEventJoypadButton.new()
	pad.pressed = true
	pad.button_index = JOY_BUTTON_Y
	var mouse = InputEventMouseButton.new()
	mouse.pressed = true
	mouse.button_index = MOUSE_BUTTON_LEFT
	controls.note_input(pad)
	check(controls.hint("use") == "Y" and controls.hint("toss") == "RB", "controller hints")
	check(controls.hint("forward") == "LS ↑", "stick hint for wheel")
	controls.note_input(keyboard)
	check(controls.hint("use") == "E", "keyboard prompts return")
	check(controls.conflict("jump", keyboard) == "use", "duplicate keyboard binding")
	check(controls.conflict("kick", pad) == "use", "duplicate gamepad binding")
	check(controls.conflict("use", mouse) == "punch", "duplicate mouse binding")
	check(controls.conflict("use", keyboard) == "", "same action can reuse a binding")
	ui.settings()
	check_buttons("settings")
	ui.rebind("jump")
	ui._input(keyboard)
	check(ui.waiting == "" and controls.hint("jump") != "E", "duplicate input leaves settings intact")
	ui.resume()


func run():
	seed(260)
	RenderingServer.render_loop_enabled = false
	await blocked_continue()
	await spawn(false)
	var c = game.crazy
	inputs()
	ui.destinations()
	check_buttons("map")
	check(press_button("Gazette") and game.season.waypoint == "Gazette", "map to dispenser")
	await ticks(3)
	check(game.marker.visible, "Gazette waypoint visible")
	news.place(news.dispenser.READER + Vector3(0., .12, 1.16), 0., -.3)
	await ticks(12)
	check(p.target == news.dispenser, "Gazette box reachable outside trailer")
	await tap("use")
	check(ui.page == "headlines" and ui.real_selection == "takeout", "use box to open first story")
	ui.sunday()
	check(ui.page == "headlines", "Sunday edition stays locked before five wins")
	check_buttons("empty desk")
	ui.pause_game()
	check_buttons("pause")
	ui.book()
	check_buttons("scores")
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
	var times = news.best_ms.duplicate()
	check(times.size() == 5 and times.crossing < 23000, "crossing clock counts only successful try")
	news.record_time("takeout", times.takeout / 1000. + 1.)
	check(news.best_ms == times, "slower attempt preserves time")
	news.record_time("takeout", .15)
	check(news.best_ms.takeout == 150 and c.editions == best, "faster time preserves high score")
	news.restore_times(times)
	ui.headlines()
	check_buttons("completed desk")
	check(press_button("Read Sunday") and ui.page == "sunday", "Sunday edition reopens")
	ui.resume()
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
	check(press_button("Resume challenge") and ui.page == "" and p.carried == news.item,
		"resume a replay without dropping item")
	ui.headlines()
	news.abandon()
	await ticks(5)
	check(game.props.size() == props and not p.carried and news.active == "", "abandon while holding toy")
	check(game.save_game() and game.save_game(), "write consecutive checkpoints")
	await dispose()
	var original = FileAccess.get_file_as_string(SAVE + ".bak")
	damage_primary()
	await spawn(true)
	check("backup" in ui.message.text, "Continue falls back to backup")
	check(game.save_game() and game.Checkpoint.read(SAVE) != null, "save repairs primary")
	check(FileAccess.get_file_as_string(SAVE + ".bak") == original, "recovery preserves backup")
	check(game.crazy.editions == best and news.active == "", "records survive Continue")
	check(news.best_ms == times, "times survive Continue")
	news.dispenser.interact(p)
	check(ui.page == "sunday", "dispenser shows Sunday after reload")
	news.restore_times({})
	ui.sunday()
	check(news.best_ms.is_empty() and game.crazy.editions == best, "old untimed copies still unlock Sunday")
	news.restore_times({"takeout": -4, "unknown": 5, "crossing": "error"})
	check(news.best_ms.is_empty(), "unusable time entries ignored")
	ui.read_real("takeout")
	check(ui.page == "real_story", "previous edition is readable")
	game.SAVE = "user://not-a-real-headlines-folder/missing/game.cfg"
	ui.quit()
	check(ui.page == "save_failed", "failed write cancels Save and quit")
	check(press_button("Return to game") and not paused, "failed save can resume")
	game.SAVE = SAVE
	await dispose()
	print(passes, " passed, ", failures, " failed")
	quit(1 if failures else 0)
