extends CanvasLayer
const NEWS = preload("res://paper.gd").STORIES
const CREAM = Color("f6edcf")
const AMBER = Color("ffc65b")
const INK = Color("10292a")
var clean_view = false
var fishing
var crossing
var real_selection = "takeout"
const Desk = preload("res://news_desk.gd")
var game
var menu
var hud
var panel
var message
var prompt
var timer_bar
var live_special
var chain_panel
var chain_text
var fitted_chain = ""
var chain_page = false
var garage
var ride_page = false
var objective
var fitted_line = ""
var stats
var tutorial
var bearing
var radar
var details
var sheet = 0
var heat
var message_time = 0.0
var waiting = ""
var page = ""
var serif = SystemFont.new()
var sans = SystemFont.new()


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	serif.font_names = ["Georgia", "Liberation Serif", "Times New Roman"]
	serif.font_weight = 900
	sans.font_names = ["Bahnschrift", "DejaVu Sans", "Arial"]
	sans.font_weight = 700
	hud = Control.new()
	add_child(hud)
	radar = preload("res://radar.gd").new()
	radar.game = game
	hud.add_child(radar)
	radar.position = Vector2(1053, 499)
	radar.scale = Vector2(.84, .84)
	details = label(hud, "", 928, 450, 14, AMBER)
	details.size = Vector2(320, 45)
	details.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rect(hud, 28, 26, 535, 73, Color("10292aed"))
	rect(hud, 28, 26, 5, 73, AMBER)
	objective = label(hud, "", 45, 36, 16)
	timer_bar = rect(hud, 33, 96, 530, 3, AMBER)
	timer_bar.hide()
	live_special = label(hud, "", 46, 106, 16, AMBER)
	chain_panel = rect(hud, 28, 137, 535, 66, Color("10292aed"))
	rect(chain_panel, 0, 0, 5, 66, AMBER)
	chain_text = label(chain_panel, "", 17, 10, 16, CREAM)
	chain_text.size = Vector2(508, 50)
	chain_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	chain_text.add_theme_font_override("font", sans)
	chain_panel.hide()
	bearing = label(hud, "", 46, 138, 18, AMBER)
	stats = label(hud, "", 36, 655, 16)
	tutorial = label(hud, "", 40, 510, 17)
	heat = label(hud, "", 1030, 30, 26, AMBER)
	message = label(hud, "", 40, 554, 19, AMBER)
	prompt = label(hud, "", 40, 603, 18)
	menu = Control.new()
	add_child(menu)
	apply_video()
	home()


func rect(parent, x, y, w, h, color):
	var box = ColorRect.new()
	box.position = Vector2(x, y)
	box.size = Vector2(w, h)
	box.color = color
	parent.add_child(box)
	return box


func label(parent, words, x, y, sz, color = CREAM, font = null):
	var l = Label.new()
	l.position = Vector2(x, y)
	l.text = words
	l.add_theme_font_override("font", font if font else sans)
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", color)
	if parent == hud:
		l.add_theme_color_override("font_outline_color", Color("0e1919"))
		l.add_theme_constant_override("outline_size", 6)
	parent.add_child(l)
	return l


func button(words, x, y, callback, width = 352):
	var b = Button.new()
	b.text = words
	b.position = Vector2(x, y)
	b.custom_minimum_size = Vector2(width, 43)
	b.add_theme_font_override("font", sans)
	b.add_theme_font_size_override("font_size", 17)
	b.add_theme_color_override("font_color", CREAM)
	b.add_theme_color_override("font_hover_color", AMBER)
	for state in ["normal", "hover", "pressed", "focus"]:
		var style = StyleBoxFlat.new()
		style.bg_color = Color("20403f") if state == "normal" else Color("37605a")
		if state == "focus":
			style.bg_color = Color.TRANSPARENT
			style.border_width_left = 5
			style.border_color = AMBER
		b.add_theme_stylebox_override(state, style)
	b.pressed.connect(callback)
	panel.add_child(b)
	return b


func begin(next):
	garage = null
	if game.press:
		game.press.close()
	waiting = ""
	page = next
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.hide()
	if panel:
		menu.remove_child(panel)
		panel.queue_free()
	panel = rect(menu, 0, 0, 1280, 720, INK if not game.player else Color("081e20ec"))
	menu.show()


func home():
	begin("home")
	var landscape = preload("res://coast.gd").new()
	panel.add_child(landscape)
	label(panel, "B R E A K G O D    /    S T U D I O S", 76, 64, 15, AMBER)
	label(panel, "FLORIDA", 68, 114, 96, CREAM, serif)
	label(panel, "MAN", 68, 214, 106, AMBER, serif)
	label(panel, "GATOR CREEK     •     FREE ROAM", 78, 363, 17)
	var fresh = button("New Game", 78, 435, new_game)
	var existing = button("Continue", 78, 487, func(): game.start(true))
	existing.disabled = not game.Checkpoint.exists(game.SAVE)
	if existing.disabled:
		fresh.grab_focus()
	else:
		existing.grab_focus()
	button("Settings", 78, 539, settings)
	button("Quit", 78, 591, quit)


func unreadable_save():
	begin("unreadable")
	label(panel, "Couldn’t load your save", 78, 135, 48, CREAM, serif)
	label(panel, "Neither copy could be read. Your files are unchanged.", 82, 235, 20)
	label(panel, "You can restore a copy of gator.cfg and try Continue again.", 82, 279, 19, AMBER)
	button("Back to title", 82, 362, home).grab_focus()


func new_game():
	if not game.Checkpoint.exists(game.SAVE):
		game.start(false)
		return
	begin("confirm")
	label(panel, "Replace the current save and scrapbook?", 80, 150, 32)
	button("Cancel", 80, 275, home).grab_focus()
	button("Start over", 80, 330, func(): game.start(false))


func resume():
	if page == "garage":
		menu.remove_child(panel)
		panel.queue_free()
		panel = null
		garage = null
	page = ""
	menu.hide()
	hud.visible = not clean_view
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func pause_game():
	begin("pause")
	label(panel, "Gator Creek", 78, 90, 72, CREAM, serif)
	button("Resume", 80, 250, resume).grab_focus()
	var desk = button("Real headlines", 485, 188, headlines)
	desk.get_theme_stylebox("normal").bg_color = Color("96532c")
	var gear = button("Garage & wardrobe", 485, 452, open_garage)
	gear.get_theme_stylebox("normal").bg_color = Color("96532c")
	button(
		"Change into dress   ×4" if not game.crazy.dressed else "Change into shorts",
		485,
		250,
		change_outfit
	)
	button("Leopard mower   ×40", 485, 305, ride).disabled = not game.press.ready_to_shoot()
	label(panel, "NORTH ROAD    /    JUST MOWED", 875, 206, 15, AMBER)
	var wedding = button("Wedding run   ×40", 875, 250, ride.bind(true), 325)
	wedding.disabled = not game.press.ready_to_shoot()
	label(panel, "Drive through the arch. Jump the", 875, 316, 16)
	label(panel, "cake. Smash the divorce papers.", 875, 341, 16)
	label(panel, "Stop in the gold bay for ×9.", 875, 371, 16, AMBER)
	var market = button("Swap meet", 875, 420, visit_market, 325)
	market.disabled = not game.press.ready_to_shoot()
	label(
		panel,
		"Throw, kick or ram a stall." if not market.disabled else "Travel when safe on foot.",
		875,
		476,
		16,
		AMBER
	)
	button("Special editions", 875, 525, archive, 325)
	label(
		panel,
		(
			"%d of %d front pages collected"
			% [game.crazy.editions.size(), game.crazy.Editions.total()]
		),
		875,
		582,
		16,
		AMBER
	)
	label(panel, "Drive off the pier. Aim for the gator.", 485, 365, 17, AMBER)
	label(panel, "Burning barrel   ×5 for nine seconds.", 485, 396, 17)
	button(
		"Save game",
		80,
		305,
		func():
			game.save_game()
			resume()
	)
	button("Crazy scores", 80, 360, book)
	button("Settings", 80, 415, settings)
	button("Waypoints   /   M", 80, 470, destinations)
	button("Swamp assignment", 80, 525, field_desk)
	button("Save & quit", 80, 580, quit)
	var fish = button("Pier fishing", 485, 525, start_fishing)
	fish.disabled = not game.press.ready_to_shoot()
	label(
		panel,
		"On foot, empty hands, no pursuit." if fish.disabled else "Cast for three local stories.",
		485,
		582,
		17,
		AMBER
	)


func visit_market():
	if not game.press.ready_to_shoot():
		return
	var p = game.player
	game.crazy.file()
	game.season.waypoint = ""
	game.news.clear()
	p.position = game.market.START
	p.velocity = Vector3.ZERO
	p.yaw = -PI / 2
	p.pitch = -.31
	p.pivot.rotation.y = p.yaw
	p.arm.rotation.x = p.pitch
	p.facing = Vector3.RIGHT
	p.skin.rotation.y = p.yaw
	game.say("SWAP MEET    /    Kick a stall or throw something at the melons.", 4.)
	resume()


func open_garage():
	begin("garage")
	garage = preload("res://garage.gd").new()
	panel.add_child(garage)
	garage.setup(self)


func change_outfit():
	game.crazy.file()
	game.crazy.wear("shorts" if game.crazy.dressed else "dress")
	pause_game()


func ride(wedding = false):
	if game.press.ready_to_shoot():
		var pad = "Chapel" if wedding else "Pier"
		if can_start("mower", pad):
			game.crazy.file()
			launch_ride("mower", pad)
		else:
			game.say("Starting spot blocked. Move the vehicle or use the garage.")
			resume()


func pad_position(pad):
	match pad:
		"Chapel":
			return game.chapel.START
		"Poolside":
			return Vector3(16, .1, 34.45)
	return Vector3(-13, .1, 30)


func can_start(model, pad):
	var point = pad_position(pad)
	for other in game.fleet:
		if (
			other.model != model
			and point.distance_to(other.position) < (2.3 if other.open_seat else 3.65)
		):
			return false
	return true


func launch_ride(model, pad):
	game.news.clear()
	var car = game.fleet.filter(func(v): return v.model == model).front()
	car.position = pad_position(pad)
	car.rotation = Vector3(0, {"Chapel": -PI / 2, "Poolside": 0., "Pier": PI}[pad], 0)
	car.damage = 0
	car.turn = 0
	car.suspension.offset = Vector3.ZERO
	car.suspension.impulse = Vector3.ZERO
	car.suspension.last_speed = 0.
	car.velocity = Vector3.ZERO
	car.speed = 0
	car.air = 0
	if car.power:
		car.power.reset()
	game.season.waypoint = ""
	if pad == "Chapel":
		game.chapel.reset_course()
		game.say("WEDDING RUN    /    Hold ↑ through the arch and over the cake.", 2.1)
	if model == "rocket":
		game.say(
			(
				Controls.hint("toss")
				+ "    /    Boost now. "
				+ Controls.hint("jump")
				+ " cuts the engine."
			),
			3.
		)
	if model == "throne":
		game.say(Controls.hint("toss") + "    /    Flush at a stall from up to 5 m away.", 3.)
	game.player.position = car.position
	car.interact(game.player)
	game.player.pivot.rotation.y = game.player.yaw
	resume()


func start_crossing():
	begin("crossing")
	panel.color = Color.TRANSPARENT
	crossing = preload("res://atlantic.gd").new()
	game.news.stage.add_child(crossing)
	crossing.setup(game)


func start_fishing(street = false):
	if not game.press.ready_to_shoot():
		return
	if not street:
		game.news.clear()
	begin("fish")
	panel.color = Color.TRANSPARENT
	fishing = preload("res://fishing.gd").new()
	panel.add_child(fishing)
	fishing.setup(game, street)


func quit():
	if game.player:
		game.crazy.file()
		if not game.save_game():
			begin("save_failed")
			label(panel, "Couldn’t save before quitting", 80, 132, 43, CREAM, serif)
			label(panel, "Check disk space and try again, or keep playing.", 82, 220, 19)
			button("Return to game", 82, 305, resume).grab_focus()
			button("Retry save and quit", 82, 362, quit)
			button("Quit without saving", 82, 419, func(): get_tree().quit())
			return
	get_tree().quit()


func back():
	if page in ["real_story", "sunday"]:
		headlines(real_selection)
	elif page == "headlines":
		book()
	elif page in ["settings", "confirm", "garage", "unreadable"]:
		if game.player:
			pause_game()
		else:
			home()
	elif page == "special":
		archive(chain_page, ride_page)
	elif page in ["article", "archive"]:
		book()
	elif game.player:
		resume()


func _input(event):
	Controls.note_input(event)
	if game.press and game.press.exposing:
		return
	if not event.is_pressed() or event.is_echo():
		return
	var cancel = (
		(event.is_action_pressed("ui_cancel") and (page != "" or event is InputEventKey))
		or (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_START)
	)
	if crossing:
		if cancel:
			crossing.leave()
		get_viewport().set_input_as_handled()
		return
	if fishing:
		if cancel:
			fishing.finish()
		get_viewport().set_input_as_handled()
		return
	if game.press and game.press.active and page == "":
		if cancel:
			game.press.close()
			get_viewport().set_input_as_handled()
			return
		if (
			event is InputEventMouseButton
			and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]
		):
			game.press.cycle_zoom(1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
			return
	if page == "" and event is InputEventKey and event.keycode == KEY_F2 and not game.press.active:
		clean_view = not clean_view
		hud.visible = not clean_view
		game.player.get_node("Pivot/Arm/Camera").set_cull_mask_value(2, not clean_view)
		get_viewport().set_input_as_handled()
		return
	if waiting != "":
		if (
			cancel
			or (
				event is InputEventKey
				and (event.keycode in Controls.ARROWS.values() or event.keycode in [KEY_M, KEY_F2])
			)
		):
			settings()
		elif (
			event is InputEventKey
			or event is InputEventMouseButton
			or (event is InputEventJoypadButton and waiting in Controls.PAD)
		):
			var other = Controls.conflict(waiting, event)
			if other == "":
				Controls.bind(waiting, event)
				settings()
			else:
				settings()
				label(panel, "Already assigned to %s. Choose another input." % other.capitalize(),
					515, 625, 17, AMBER)
		get_viewport().set_input_as_handled()
		return
	if cancel:
		if page == "":
			pause_game()
		else:
			back()
		get_viewport().set_input_as_handled()
	elif game.player and event is InputEventKey and event.keycode == KEY_M:
		if page == "":
			destinations()
		elif page == "map":
			resume()
	elif game.player and event.is_action_pressed("book"):
		if page == "":
			book()
		elif page == "book":
			resume()
		else:
			return
		get_viewport().set_input_as_handled()


func apply_video():
	var cfg = Controls.prefs
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(
			(
				DisplayServer.WINDOW_MODE_FULLSCREEN
				if cfg.get_value("video", "full", false)
				else DisplayServer.WINDOW_MODE_WINDOWED
			)
		)
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
			DisplayServer.window_set_size(cfg.get_value("video", "size", Vector2i(1280, 720)))
	get_viewport().msaa_3d = (
		Viewport.MSAA_2X if cfg.get_value("video", "high", true) else Viewport.MSAA_DISABLED
	)
	if game.park:
		var high = cfg.get_value("video", "high", true)
		game.park.sun.shadow_enabled = high
		get_viewport().scaling_3d_scale = 1.0 if high else .78


func video(key, value):
	Controls.prefs.set_value("video", key, value)
	Controls.save()
	apply_video()
	settings()


func settings():
	begin("settings")
	label(panel, "Settings", 70, 45, 54, AMBER, serif)
	var cfg = Controls.prefs
	(
		button(
			"Fullscreen   /   " + str(cfg.get_value("video", "full", false)),
			72,
			165,
			func(): video("full", not cfg.get_value("video", "full", false))
		)
		. grab_focus()
	)
	button(
		"Graphics   /   " + ("High" if cfg.get_value("video", "high", true) else "Performance"),
		72,
		220,
		func(): video("high", not cfg.get_value("video", "high", true))
	)
	for i in 3:
		var size = [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080)][i]
		button(str(size), 72, 275 + i * 55, func(): video("size", size))
	button("Sound   /   %d%%" % (game.audio.volume * 100), 72, 515, volume)
	button("Look speed   /   %.2f ×" % Controls.sensitivity, 72, 460, cycle)
	label(panel, "Select an action, then press a key or button", 515, 95, 18)
	var i = 0
	for a in Controls.KEYS:
		button(
			a.capitalize() + "   /   " + Controls.key_hint(a) + "   /   " + Controls.pad_hint(a),
			515 + 355 * (i / 8),
			153 + 55 * (i % 8),
			func(): rebind(a),
			337
		)
		i += 1
	button("Back", 72, 610, back)


func volume():
	game.audio.set_level(fmod(game.audio.volume + .25, 1.25))
	Controls.prefs.set_value("sound", "volume", game.audio.volume)
	Controls.save()
	game.audio.cue("press")
	settings()


func cycle():
	Controls.sensitivity += 0.25
	if Controls.sensitivity > 2.0:
		Controls.sensitivity = 0.25
	Controls.save()
	settings()


func rebind(a):
	waiting = a
	label(panel, "Waiting for " + a + " input …", 515, 625, 21, AMBER)


func book():
	begin("book")
	var c = game.crazy
	label(panel, "The Gator Creek Gazette", 76, 21, 47, CREAM, serif)
	label(panel, "CRAZY SCORE    /    BEST   %d" % c.best(), 80, 100, 17, AMBER)
	button("Real headlines", 551, 90, headlines, 190)
	if c.actions:
		button("Print now", 756, 90, print_run, 140)
	button(
		"Special editions    %d / %d" % [c.editions.size(), c.Editions.total()],
		912,
		90,
		archive,
		276
	)
	if c.last.is_empty():
		label(panel, "Your front page is blank.", 80, 198, 36, CREAM, serif)
		label(
			panel,
			"Throw a flamingo, jump in a storm or crash a van. Each new stunt multiplies your score.",
			80,
			275,
			19
		)
		label(
			panel,
			"Esc opens the garage and wardrobe. Go 12 seconds without a new stunt to file.",
			80,
			318,
			19
		)
	else:
		var rows = [c.last]
		for story in c.history:
			if story != c.last:
				rows.append(story)
		for i in rows.size():
			var story = rows[i]
			var text = (
				("LATEST   /   " if i == 0 else "") + str(story.score) + "    " + story.headline
			)
			var b = button(text, 80, 168 + i * 68, read_story.bind(story), 1110)
			b.clip_text = true
			b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button("Return to park", 80, 620, resume).grab_focus()
	button("Local clippings", 465, 620, clippings)
	button("Swamp photos", 850, 620, field_desk)


func print_run():
	game.crazy.file()
	read_story(game.crazy.last)


func archive(chains = false, rides = false):
	ride_page = rides
	chain_page = chains
	begin("archive")
	var c = game.crazy
	var catalog = (
		c.Editions.RIDE_STORIES
		if rides
		else (c.Editions.CHAIN_STORIES if chains else c.Editions.STORIES)
	)
	var collected = 0
	for id in catalog:
		if id in c.editions:
			collected += 1
	label(
		panel,
		"Garage editions" if rides else ("Chain reactions" if chains else "Special editions"),
		68,
		25,
		52,
		CREAM,
		serif
	)
	button("Stunts", 633, 42, archive, 158)
	button("Chain reactions", 804, 42, archive.bind(true), 219)
	button("Garage", 1036, 42, archive.bind(false, true), 161)
	label(
		panel,
		"GATOR CREEK GAZETTE    /    %02d OF %02d IN PRINT" % [collected, catalog.size()],
		72,
		98,
		16,
		AMBER
	)
	label(
		panel,
		(
			"Choose a ride and outfit in the garage. Use your throw button for its special move."
			if rides
			else (
				"Start with one hit. Each extra stand doubles the chain bonus up to ×32."
				if chains
				else "Chain up to six different stunts. Print now or wait 12 seconds after the last one."
			)
		),
		72,
		130,
		17
	)
	for i in catalog.size():
		var id = catalog.keys()[i]
		var entry = catalog[id]
		var rows = 4 if chains or rides else 5
		var x = 72 + 580 * (i / rows)
		var y = 177 + 84 * (i % rows)
		var story = c.editions.get(id)
		var card = rect(panel, x, y, 558, 74, CREAM if story else Color("1b3939"))
		rect(card, 0, 0, 5, 74, Color("9d372b") if story else Color("58716a"))
		label(
			card,
			"%02d    %s" % [i + (19 if rides else (11 if chains else 1)), entry[1]],
			15,
			8,
			19,
			INK if story else AMBER
		)
		label(card, entry[2], 15, 41, 15, INK if story else CREAM)
		if story:
			var read = button(
				"Read   /   %d" % story.score, x + 318, y + 4, read_story.bind(story, true), 235
			)
			read.custom_minimum_size.y = 34
			read.size.y = 34
		elif id in c.matches:
			label(card, "IN PROGRESS", 409, 11, 14, AMBER)
	if rides:
		label(panel, "ESC    /    GARAGE & WARDROBE", 72, 535, 16, AMBER)
		label(
			panel,
			"Try a chicken at the chapel, or take a king and a porcelain throne to the pool.",
			72,
			566,
			18
		)
	if chains:
		label(panel, "ESC    /    SWAP MEET", 72, 535, 16, AMBER)
		label(
			panel,
			"Aim through the melons. Soda hits nearby stalls. Fireworks have a short fuse.",
			72,
			566,
			18
		)
	button("Real headlines", 1010, 108, headlines, 187)
	button("Back to scores", 72, 626, book, 305).grab_focus()
	button("Return to park", 392, 626, resume, 305)
	if c.actions:
		button("Print now    /    %d" % c.score(), 712, 626, print_run, 350)


func headlines(id = ""):
	begin("headlines")
	if id != "":
		real_selection = id
	elif game.news.active != "":
		real_selection = game.news.active
	Desk.draw(self, real_selection)


func sunday():
	if Desk.next_story(game.crazy.editions, real_selection) != "":
		return
	begin("sunday")
	Desk.sunday(self)


func read_real(id, current = {}, result = ""):
	real_selection = id
	read_story(current if current else game.crazy.editions[id], false, true)
	var upcoming = Desk.next_story(game.crazy.editions, id)
	var progress = 0
	for key in Desk.SOURCES:
		if key in game.crazy.editions:
			progress += 1
	if result == "" and id in game.news.best_ms:
		result = "BEST TIME   " + Desk.duration(game.news.best_ms[id])
	label(panel, "%d / %d IN PRINT     •     %s" % [progress, Desk.SOURCES.size(),
		Desk.STORIES[id][1].to_upper()], 134, 15, 16, AMBER)
	label(panel, result, 786, 15, 16, AMBER)
	var next
	if upcoming == "":
		next = button("Sunday edition", 417, 625, sunday, 248)
	else:
		next = button("Next   /   " + Desk.STORIES[upcoming][1], 417, 625,
			headlines.bind(upcoming), 248)
	next.get_theme_stylebox("normal").bg_color = Color("97472c")
	if current:
		next.grab_focus()


func read_story(story, from_archive = false, real = false):
	begin("real_story" if real else ("special" if from_archive else "article"))
	var page_rect = rect(panel, 130, 52, 1020, 542, CREAM)
	label(page_rect, "The Gator Creek Gazette", 48, 22, 55, INK, serif)
	rect(page_rect, 48, 106, 924, 4, INK)
	var section = "BREAKING NEWS"
	if story.has("edition"):
		section = (
			"SPECIAL EDITION    •    " + game.crazy.Editions.story(story.edition)[1].to_upper()
		)
	label(
		page_rect,
		"%s     /     %d CRAZY POINTS" % [section, story.score],
		48,
		126,
		19,
		Color("913524")
	)
	var title = label(page_rect, "", 48, 173, 30, INK, serif)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.size = Vector2(924, 202)
	title.text = story.headline
	var breakdown = label(page_rect, "", 48, 389, 18, INK)
	breakdown.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	breakdown.size = Vector2(924, 128)
	breakdown.text = story.detail
	if story.has("chain"):
		label(page_rect, story.chain, 48, 371, 17, Color("913524"))
		breakdown.position.y = 405
		breakdown.add_theme_font_size_override("font_size", 16)
	rect(page_rect, 48, 361, 924, 2, INK)
	var quote = label(page_rect, "", 48, 292, 21, INK, serif)
	quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quote.size = Vector2(924, 65)
	quote.text = story.get("quote", "")
	if story.headline.length() > 120:
		quote.hide()
	(
		button(
			"Real headlines" if real else ("Back to editions" if from_archive else "Back to scores"),
			680 if real else 464,
			625,
			headlines if real else (archive.bind(chain_page, ride_page) if from_archive else book),
			223 if real else 352
		)
		. grab_focus()
	)
	if real:
		button("Return to park", 918, 625, resume, 232)
		var play = button("Replay", 130, 625, game.news.start.bind(real_selection), 272)
		play.disabled = not game.news.can_start(real_selection)
		play.tooltip_text = game.news.block_reason(real_selection)
	page_rect.pivot_offset = page_rect.size * .5
	page_rect.scale = Vector2.ONE * .82
	page_rect.rotation = -.063
	var reveal = page_rect.create_tween().set_parallel()
	(
		reveal
		. tween_property(page_rect, "scale", Vector2.ONE, .32)
		. set_trans(Tween.TRANS_BACK)
		. set_ease(Tween.EASE_OUT)
	)
	reveal.tween_property(page_rect, "rotation", 0., .27)


func clippings():
	begin("book")
	var season = game.season
	var winner = season.rank_place() == 1
	label(panel, "Florida Man of the Year" if winner else "The Scrapbook", 76, 37, 50, CREAM, serif)
	label(
		panel,
		(
			"%d / %d STORIES    •    FAME  %d    •    LOCAL REP  %+d"
			% [game.articles.size(), NEWS.size(), season.fame(), season.reputation]
		),
		80,
		122,
		17,
		AMBER
	)
	var count = maxi(1, ceili(game.articles.size() / 7.0))
	sheet = clampi(sheet, 0, count - 1)
	for i in range(sheet * 7, mini(sheet * 7 + 7, game.articles.size())):
		var id = game.articles[i]
		button(NEWS[id][0], 80, 172 + (i % 7) * 55, func(): reveal(id, true), 773)
	if game.articles.is_empty():
		label(panel, "No clippings yet. Go talk to Burt.", 80, 255, 22)
	label(panel, "COUNTY STANDINGS", 905, 166, 19, AMBER)
	var scores = season.SCORES.duplicate()
	scores.Jimmy = season.fame()
	var names = scores.keys()
	names.sort_custom(
		func(a, b):
			return (
				scores[a] > scores[b] or (scores[a] == scores[b] and a == "Jimmy" and b != "Jimmy")
			)
	)
	for i in names.size():
		var who = names[i]
		label(
			panel,
			"%d   %s" % [i + 1, who],
			908,
			210 + i * 47,
			20,
			AMBER if who == "Jimmy" else CREAM
		)
		label(panel, str(scores[who]), 1120, 210 + i * 47, 20)
	button("Previous", 80, 575, flip.bind(-1), 162).disabled = sheet == 0
	label(panel, "%d / %d" % [sheet + 1, count], 265, 585, 18)
	button("Next", 336, 575, flip.bind(1), 152).disabled = sheet == count - 1
	button("Return to park", 80, 638, resume).grab_focus()
	button("Swamp assignment", 468, 638, field_desk)


func destinations():
	begin("map")
	label(panel, "Gator Creek", 78, 50, 56, CREAM, serif)
	label(panel, "Choose a waypoint    /    Gold ring marks your destination", 80, 134, 19, AMBER)
	var season = game.season
	var i = 0
	for place in season.PLACES:
		var distance = game.player.position.distance_to(season.PLACES[place])
		var b = button(
			"%s     %d m" % [place, distance],
			80 + 380 * (i / 6),
			196 + (i % 6) * 55,
			travel.bind(place)
		)
		if i == 0:
			b.grab_focus()
		i += 1
	button("Clear waypoint", 80, 538, travel.bind(""))
	label(panel, "Green square   /   Gazette box", 465, 550, 17, Color("71edbd"))
	button("Back", 80, 600, resume)
	var big = preload("res://radar.gd").new()
	big.game = game
	panel.add_child(big)
	big.position = Vector2(850, 200)
	big.scale = Vector2.ONE * 1.55


func reveal(id, reading = false):
	begin("article" if reading else "reveal")
	if not reading:
		sheet = (game.articles.size() - 1) / 7
	var paper = rect(panel, 211, 73, 858, 556, Color("efe4c8"))
	paper.pivot_offset = paper.size / 2
	label(paper, "The Gator Creek Gazette", 42, 23, 57, INK, serif)
	rect(paper, 42, 114, 774, 4, INK)
	label(
		paper,
		"VOL.  87     /     LOCAL NEWS                                    FLORIDA     •     75¢",
		44,
		129,
		17,
		INK
	)
	rect(paper, 42, 166, 774, 2, INK)
	var headline = label(paper, "", 42, 185, 44, INK, serif)
	headline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	headline.size = Vector2(772, 157)
	headline.text = NEWS[id][0]
	var copy = label(paper, "", 44, 350, 25, INK, serif)
	copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	copy.size = Vector2(764, 130)
	copy.text = NEWS[id][1]
	if id in game.press.shots:
		headline.add_theme_font_size_override("font_size", 36)
		headline.position.y = 175
		headline.size = Vector2(770, 90)
		copy.position = Vector2(466, 272)
		copy.size = Vector2(342, 200)
		copy.add_theme_font_size_override("font_size", 21)
		photograph(paper, id, Vector2(42, 263), Vector2(386, 215))
	rect(paper, 42, 486, 774, 2, INK)
	label(paper, "BREAKGOD PRESS     /     GATOR CREEK, FL", 44, 505, 16, INK)
	button("Back" if reading else "Keep clipping", 464, 648, back).grab_focus()
	paper.scale = Vector2.ONE * 0.16
	paper.rotation = -1.2
	label(
		panel,
		"COUNTY RANK  #%d    •    %d FAME" % [game.season.rank_place(), game.season.fame()],
		452,
		14,
		18,
		AMBER
	)
	var tween = paper.create_tween().set_parallel()
	tween.tween_property(paper, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(
		Tween.EASE_OUT
	)
	tween.tween_property(paper, "rotation", -.026, .39)
	var stamp = label(
		paper, "#%02d  •  FILED" % (game.articles.find(id) + 1), 628, 504, 18, Color("933526")
	)
	stamp.pivot_offset = Vector2(83, 14)
	stamp.scale = Vector2.ZERO
	(
		paper
		. create_tween()
		. tween_property(stamp, "scale", Vector2.ONE, .19)
		. set_delay(.4)
		. set_trans(Tween.TRANS_BACK)
		. set_ease(Tween.EASE_OUT)
	)


func _process(dt):
	if not game.player or page != "" or game.press.active:
		return
	var p = game.player
	tutorial.text = ""
	if game.clock < 12 and game.crazy.remaining <= 0 and not p.vehicle and message_time <= 0:
		tutorial.text = (
			"Walk  ↑ ↓ ← →    /    Jog  %s %s %s %s    /    Mouse to look    /    %s  Sprint    /    F2  Hide HUD"
			% [
				Controls.hint("forward"),
				Controls.hint("left"),
				Controls.hint("back"),
				Controls.hint("right"),
				Controls.hint("run")
			]
		)
		if Controls.using_pad:
			tutorial.text = "Left stick   Move      /      Right stick   Look      /      %s   Sprint      /      Start   Pause" % Controls.hint("run")
	message_time -= dt
	message.visible = message_time > 0
	var c = game.crazy
	objective.text = (
		"FREE ROAM    /    BEST   %d\nChain stunts to multiply your crazy score." % c.best()
	)
	timer_bar.visible = c.remaining > 0
	timer_bar.size.x = 530. * clampf(c.remaining / c.WINDOW, 0, 1)
	chain_panel.visible = c.chain_length >= 2
	bearing.position.y = 214 if chain_panel.visible else 138
	if chain_panel.visible:
		if c.chain_line != fitted_chain:
			fitted_chain = c.chain_line
			var width = sans.get_string_size(fitted_chain, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
			chain_text.add_theme_font_size_override(
				"font_size", min(16, int(16 * 500 / maxf(1, width)))
			)
		chain_text.text = (
			"CHAIN REACTION    /    %d STANDS    ×%d\n%s"
			% [c.chain_length, c.factors.Chain, c.chain_line]
		)
	live_special.text = ""
	if c.matches:
		live_special.text = (
			"SPECIAL EDITION    /    " + c.Editions.story(c.matches[0])[1].to_upper()
		)
	if c.remaining > 0:
		objective.text = (
			"CRAZY   %d    /    %.1f s    /    BEST   %d\n%s"
			% [c.score(), c.remaining, c.best(), c.live_line()]
		)
	elif not c.last.is_empty():
		objective.text = (
			"LAST   %d    /    BEST   %d\n%s" % [c.last.score, c.best(), c.last.headline.left(42)]
		)
	var line = objective.text.get_slice("\n", 1)
	if line != fitted_line:
		fitted_line = line
		var width = sans.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		objective.add_theme_font_size_override("font_size", min(16, int(16 * 500 / maxf(1, width))))
	radar.queue_redraw()
	var hour = game.weather.hour
	details.text = (
		"%02d:%02d   /   %s   /   M  MAP"
		% [
			int(hour),
			int(hour * 60) % 60,
			"STORM" if game.weather.storm else ("NIGHT" if game.weather.night else "CLEAR")
		]
	)
	var modifiers = []
	if p.vehicle:
		modifiers.append("Ride ×%d" % c.VEHICLES[p.vehicle.model][0])
	if c.look != "shorts":
		modifiers.append("%s ×%d" % [c.look.capitalize(), c.LOOKS[c.look][1]])
	if c.burn > 0:
		modifiers.append("Fire ×5")
	details.text += "\n" + "   ".join(modifiers)
	bearing.text = ""
	if game.marker.visible:
		var offset = p.pivot.global_basis.inverse() * (game.marker.position - p.position)
		var angle = atan2(offset.x, -offset.z)
		var heading = ["↑", "↗", "→", "↘", "↓", "↙", "←", "↖"][posmod(roundi(angle * 4 / PI), 8)]
		bearing.text = (
			"%s   %d m   /   %s"
			% [heading, Vector2(offset.x, offset.z).length(), game.marker.text.trim_prefix("▼   ")]
		)
	heat.visible = game.stars > 0
	heat.text = "★".repeat(game.stars) + "☆".repeat(5 - game.stars)
	stats.text = (
		"HEALTH   %d      /      STAMINA   %d      /      %s   SCRAPBOOK"
		% [p.health, p.stamina, Controls.hint("book")]
	)
	prompt.text = ""
	if p.vehicle:
		if (
			"divorce" in c.actions
			and not "suite" in c.actions
			and p.vehicle.position.distance_to(game.chapel.BAY) < 14
		):
			var gap = game.chapel.BAY.x - p.vehicle.position.x
			var braking_distance = p.vehicle.speed * p.vehicle.speed / (2. * p.vehicle.BRAKE)
			if absf(gap) < 2.9:
				tutorial.text = "Hold %s    /    Stop in the gold bay   ×9" % Controls.hint("jump")
			elif gap > 0 and gap <= braking_distance + 3.6 and p.vehicle.velocity.x > 0:
				tutorial.text = (
					"%s    /    BRAKE NOW    •    Honeymoon parking   ×9" % Controls.hint("jump")
				)
			else:
				tutorial.text = "Stop in the gold honeymoon bay   ×9"
		prompt.text = (
			"%s   •   %d km/h    /    Damage %d%%    /    %s  Brake    %s  Exit"
			% [
				p.vehicle.title(),
				abs(p.vehicle.speed) * 3.6,
				p.vehicle.damage,
				Controls.hint("jump"),
				Controls.hint("use")
			]
		)
		if p.vehicle.power:
			prompt.text += "    /    " + p.vehicle.power.hint()
	elif p.carried:
		if (
			p.carried.kind == "tyre"
			and p.position.distance_to(game.market.spare.position) < 3.
			and p.position.distance_to(Vector3(-21, 0, 29)) < 7.
		):
			tutorial.text = "Drop the tyre in the gold ring. Then start a chain at the melons."
		prompt.text = (
			Controls.hint("toss") + "   Throw      /      " + Controls.hint("use") + "   Drop"
		)
	elif p.target:
		prompt.text = Controls.hint("use") + "   " + p.target.prompt()
	if game.news.active != "":
		tutorial.text = game.news.hint
		if c.remaining <= 0:
			var active = game.news.active
			var fastest = game.news.best_ms.get(active, 0)
			var best = "Best  " + Desk.duration(fastest) if fastest else "No time yet"
			objective.text = "%s    /    %.1f s\n%s    •    %s  Headlines" % [
				Desk.STORIES[active][1].to_upper(), game.news.elapsed, best, Controls.hint("book")]
		if game.news.active == "recycle" and p.carried == game.news.item:
			if game.news.caught or game.news.near_gator():
				prompt.text = ""


func flip(delta):
	sheet += delta
	clippings()


func travel(place):
	game.season.waypoint = place
	resume()


func photograph(parent, id, at, size):
	var texture = game.press.texture(id)
	if not texture:
		return
	var image_rect = TextureRect.new()
	image_rect.texture = texture
	image_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image_rect.size = size
	image_rect.position = at
	parent.add_child(image_rect)


func field_desk():
	begin("desk")
	var press = game.press
	label(panel, "THE GATOR CREEK GAZETTE    /    PHOTO DESK", 74, 44, 17, AMBER)
	label(panel, "Swamp assignment", 70, 72, 62, CREAM, serif)
	label(
		panel,
		"File three wildlife portraits. The Gazette keeps your best shot of each animal.",
		76,
		166,
		19
	)
	var index = 0
	for id in press.FIELDS.NAMES:
		var card = rect(panel, 74 + index * 384, 229, 360, 278, CREAM)
		var dark = rect(card, 12, 12, 336, 189, INK)
		if id in press.shots:
			photograph(card, id, Vector2(12, 12), Vector2(336, 189))
			label(card, "ON FILE   /   %d POINTS" % press.shots[id].score, 14, 244, 14, INK)
		else:
			label(dark, "0%d" % (index + 1), 144, 54, 46, AMBER, serif)
			label(card, press.FIELDS.TIPS[id], 14, 244, 15, INK)
		label(card, press.FIELDS.NAMES[id], 14, 209, 21, INK)
		index += 1
	var hint = (
		"Aim with the mouse. Zoom with %s. Shoot with %s. Press %s to lower the camera."
		% [Controls.hint("use"), Controls.hint("jump"), Controls.hint("photo")]
	)
	if not press.ready_to_shoot():
		hint = "Travel on foot with empty hands after the sheriff calls off the search."
	label(panel, hint, 74, 535, 18, AMBER)
	var travel_button = button("Go to the pier", 74, 608, press.visit)
	travel_button.disabled = not press.ready_to_shoot()
	var leave = button("Return to park", 458, 608, resume)
	if travel_button.disabled:
		leave.grab_focus()
	else:
		travel_button.grab_focus()
