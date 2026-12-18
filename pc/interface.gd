extends CanvasLayer
const NEWS = preload("res://paper.gd").STORIES
const CREAM = Color("f6edcf")
const AMBER = Color("ffc65b")
const INK = Color("10292a")
var game
var menu
var hud
var panel
var message
var prompt
var objective
var stats
var tutorial
var bearing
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
	rect(hud, 28, 26, 625, 84, Color("10292aed"))
	rect(hud, 28, 26, 5, 84, AMBER)
	objective = label(hud, "", 49, 36, 18)
	bearing = label(hud, "", 46, 121, 18, AMBER)
	stats = label(hud, "", 36, 655, 20)
	tutorial = label(hud, "", 40, 510, 17)
	heat = label(hud, "", 992, 30, 30, AMBER)
	message = label(hud, "", 40, 554, 19, AMBER)
	prompt = label(hud, "", 40, 603, 20)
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
	label(panel, "GATOR CREEK     •     PHASE 2", 78, 363, 17)
	button("New Game", 78, 435, new_game).grab_focus()
	button("Continue", 78, 487, func(): game.start(true)).disabled = not FileAccess.file_exists(
		game.SAVE
	)
	button("Settings", 78, 539, settings)
	button("Quit", 78, 591, quit)


func new_game():
	if not FileAccess.file_exists(game.SAVE):
		game.start(false)
		return
	begin("confirm")
	label(panel, "Replace the current save and scrapbook?", 80, 150, 32)
	button("Cancel", 80, 275, home).grab_focus()
	button("Start over", 80, 330, func(): game.start(false))


func resume():
	page = ""
	menu.hide()
	hud.show()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func pause_game():
	begin("pause")
	label(panel, "Gator Creek", 78, 90, 72, CREAM, serif)
	button("Resume", 80, 250, resume).grab_focus()
	button(
		"Save game",
		80,
		305,
		func():
			game.save_game()
			resume()
	)
	button("Scrapbook", 80, 360, book)
	button("Settings", 80, 415, settings)
	button("Save & quit", 80, 470, quit)


func quit():
	if game.player:
		game.save_game()
	get_tree().quit()


func back():
	if page == "settings" or page == "confirm":
		if game.player:
			pause_game()
		else:
			home()
	elif page == "article":
		book()
	elif game.player:
		resume()


func _input(event):
	if not event.is_pressed() or event.is_echo():
		return
	var cancel = (
		(event.is_action_pressed("ui_cancel") and (page != "" or event is InputEventKey))
		or (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_START)
	)
	if waiting != "":
		if cancel:
			settings()
		elif (
			event is InputEventKey
			or event is InputEventMouseButton
			or (event is InputEventJoypadButton and waiting in Controls.PAD)
		):
			Controls.bind(waiting, event)
			settings()
		get_viewport().set_input_as_handled()
		return
	if cancel:
		if page == "":
			pause_game()
		else:
			back()
		get_viewport().set_input_as_handled()
	elif game.player and event.is_action_pressed("book"):
		if page == "":
			book()
		elif page == "book":
			resume()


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
		game.park.sun.shadow_enabled = cfg.get_value("video", "high", true)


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
		"Shadows + AA   /   " + str(cfg.get_value("video", "high", true)),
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
			a.capitalize() + "   /   " + Controls.hint(a),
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
	label(panel, "The Scrapbook", 76, 44, 60, CREAM, serif)
	label(
		panel,
		"%d  /  %d     •     ROAD TO FLORIDA MAN OF THE YEAR" % [game.articles.size(), NEWS.size()],
		80,
		136,
		17,
		AMBER
	)
	var i = 0
	for id in game.articles:
		button(NEWS[id][0], 80, 213 + i * 57, func(): reveal(id, true), 1010)
		i += 1
	if not i:
		label(panel, "No clippings yet. Go talk to Burt.", 80, 255, 22)
	button("Return to park", 80, 615, resume).grab_focus()


func reveal(id, reading = false):
	begin("article" if reading else "reveal")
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
	rect(paper, 42, 486, 774, 2, INK)
	label(paper, "BREAKGOD PRESS     /     GATOR CREEK, FL", 44, 505, 16, INK)
	button("Back" if reading else "Keep clipping", 464, 648, back).grab_focus()
	paper.scale = Vector2.ONE * 0.16
	paper.rotation = -1.2
	var tween = create_tween().set_parallel()
	tween.tween_property(paper, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(
		Tween.EASE_OUT
	)
	tween.tween_property(paper, "rotation", -0.026, 0.39)


func _process(dt):
	if not game.player or page != "":
		return
	var p = game.player
	tutorial.text = ""
	if game.clock < 18 and game.stage == 0:
		tutorial.text = (
			"Move  %s %s %s %s    /    Mouse to look    /    %s  Sprint    /    Esc  Pause"
			% [
				Controls.hint("forward"),
				Controls.hint("left"),
				Controls.hint("back"),
				Controls.hint("right"),
				Controls.hint("run")
			]
		)
	message_time -= dt
	message.visible = message_time > 0
	var steps = [
		"Walk outside and speak to Burt across the lane.",
		"Pick up the pink flamingo by your front door.",
		"Face Burt's yard from the lane. Throw the bird!",
		"Explore Gator Creek   •   %d / %d headlines" % [game.articles.size(), NEWS.size()]
	]
	objective.text = (
		("ANOTHER DAY IN PARADISE" if game.stage < 3 else "FLORIDA MAN OF THE YEAR")
		+ "\n"
		+ steps[game.stage]
	)
	if game.pool.active:
		objective.text = "THE GATOR CREEK OPEN\n" + game.pool.objective
	bearing.text = ""
	if game.marker.visible:
		var offset = p.pivot.global_basis.inverse() * (game.marker.position - p.position)
		var angle = atan2(offset.x, -offset.z)
		var heading = ["↑", "↗", "→", "↘", "↓", "↙", "←", "↖"][posmod(roundi(angle * 4 / PI), 8)]
		bearing.text = (
			"%s   %d m   /   %s"
			% [heading, Vector2(offset.x, offset.z).length(), game.marker.text.trim_prefix("▼   ")]
		)
	heat.text = "★".repeat(game.stars) + "☆".repeat(5 - game.stars)
	stats.text = (
		"HEALTH   %d      /      STAMINA   %d      /      %s   SCRAPBOOK"
		% [p.health, p.stamina, Controls.hint("book")]
	)
	prompt.text = ""
	if p.vehicle:
		prompt.text = (
			"Pickup   •   %d km/h    /    Damage %d%%    /    %s  Brake    %s  Exit"
			% [
				abs(p.vehicle.speed) * 3.6,
				p.vehicle.damage,
				Controls.hint("jump"),
				Controls.hint("use")
			]
		)
	elif p.carried:
		prompt.text = (
			Controls.hint("toss") + "   Throw      /      " + Controls.hint("use") + "   Drop"
		)
	elif p.target:
		prompt.text = Controls.hint("use") + "   " + p.target.prompt()
