extends Node
# The display lives in a separate 3D world. Changing a selection can't move
# Jimmy or his vehicles until the player commits to an outfit or a drive.
const RIDES = ["rocket", "throne", "mower"]
const LOOKS = ["shorts", "dress", "chicken", "king"]
const PADS = ["Chapel", "Poolside", "Pier"]
var ui
var game
var look
var ride
var pad
var groups = {}
var summary
var ride_copy
var outfit_copy
var stage
var camera
var body
var rider
var ride_root
var spin = .84
var drag = false
var show_ride = true
var view_toggle
var status
var preview


func setup(layer):
	ui = layer
	game = ui.game
	look = game.crazy.look
	ride = game.crazy.favorite
	pad = "Poolside" if ride == "throne" else "Chapel"
	ui.panel.color = Color("0d2223")
	ui.label(ui.panel, "BREAKGOD   /   GATOR CREEK     •     CUSTOMS", 54, 27, 14, ui.AMBER)
	ui.label(ui.panel, "Moe’s garage", 51, 43, 53, ui.CREAM, ui.serif)
	ui.button("Back", 1060, 47, ui.pause_game, 165).grab_focus()
	ui.rect(ui.panel, 54, 117, 1170, 2, Color("47605a"))
	make_preview()
	summary = ui.label(ui.panel, "", 56, 588, 19, ui.CREAM)
	ui.button("↶", 55, 636, rotate_view.bind(-.61), 74)
	ui.button("↷", 137, 636, rotate_view.bind(.61), 74)
	view_toggle = ui.button("View outfit", 224, 636, toggle, 217)
	ui.label(ui.panel, "DRAG TO TURN", 466, 648, 14, ui.AMBER)
	choices(
		"ride",
		"01     /     RIDE",
		RIDES,
		["Rocket trolley", "Porcelain throne", "Leopard mower"],
		144
	)
	ride_copy = description(236)
	choices("look", "02     /     OUTFIT", LOOKS, ["Cut-offs", "Dress", "Chicken", "King"], 314)
	outfit_copy = description(410)
	choices("pad", "03     /     START AT", PADS, PADS, 482)
	status = ui.label(ui.panel, "", 640, 578, 15, ui.AMBER)
	ui.button("Wear outfit only", 640, 636, apply.bind(false), 273)
	var drive = ui.button("Drive out    →", 926, 636, apply.bind(true), 298)
	drive.get_theme_stylebox("normal").bg_color = Color("96532c")
	refresh()


func choices(group, caption, ids, names, y):
	ui.label(ui.panel, caption, 640, y, 15, ui.AMBER)
	groups[group] = {}
	var width = 592. / ids.size()
	for i in ids.size():
		var b = ui.button(names[i], 640 + i * width, y + 30, pick.bind(group, ids[i]), width - 8.)
		b.add_theme_font_size_override("font_size", 16)
		groups[group][ids[i]] = b


func description(y):
	var line = ui.label(ui.panel, "", 641, y, 17)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.size = Vector2(582, 68)
	return line


func pick(group, id):
	if not groups.has(group) or not groups[group].has(id):
		return
	set(group, id)
	if group == "ride":
		show_ride = true
	refresh()


func refresh():
	var c = game.crazy
	for group in groups:
		for id in groups[group]:
			var b = groups[group][id]
			var selected = get(group) == id
			b.get_theme_stylebox("normal").bg_color = (
				Color("edbd69") if selected else Color("20403f")
			)
			b.get_theme_stylebox("hover").bg_color = (
				Color("ffd087") if selected else Color("37605a")
			)
			b.add_theme_color_override("font_color", ui.INK if selected else ui.CREAM)
			b.add_theme_color_override("font_hover_color", ui.INK if selected else ui.AMBER)
			b.queue_redraw()
	var rating = c.VEHICLES[ride][0]
	var clothes = c.LOOKS[look]
	summary.text = (
		"%s   ×%d    /    %s   ×%d"
		% [c.VEHICLES[ride][1].capitalize(), rating, clothes[0], clothes[1]]
	)
	var key = Controls.hint("toss")
	match ride:
		"rocket":
			ride_copy.text = (
				key
				+ "   /   Boost   •   6 s recharge\nHit a ramp or smash a stall under boost for ×7."
			)
		"throne":
			ride_copy.text = (
				key
				+ "   /   Flush   •   3 s recharge\nBlast a stall within 5 m for ×8. Try Poolside."
			)
		"mower":
			ride_copy.text = "A two-stroke classic in leopard print.\nHit the wedding arch or launch from the pier."
	outfit_copy.text = clothes[2]
	if not game.press.ready_to_shoot():
		status.text = "Stop on foot with empty hands and no pursuit."
	elif not ui.can_start(ride, pad):
		status.text = "Start blocked. Move the vehicle or pick another spot."
	elif c.actions:
		status.text = "Changing gear files your current run."
	else:
		status.text = "Choose a starting point or stay on foot."
	rider.clothes.wear(rider, look)
	if not body or body.model != ride:
		if body:
			ride_root.remove_child(body)
			body.queue_free()
		body = preload("res://truck.tscn").instantiate()
		body.process_mode = Node.PROCESS_MODE_DISABLED
		body.model = ride
		ride_root.add_child(body)
	pose()


func apply(driving):
	if not game.press.ready_to_shoot():
		status.text = "Stop on foot with empty hands and no pursuit."
		return
	if driving and not ui.can_start(ride, pad):
		status.text = "Start blocked. Move the vehicle or pick another spot."
		return
	game.crazy.file()
	game.crazy.wear(look)
	game.crazy.favorite = ride
	game.save_game()
	if driving:
		ui.launch_ride(ride, pad)
	else:
		ui.resume()


func toggle():
	show_ride = not show_ride
	pose()


func pose():
	view_toggle.text = "View outfit" if show_ride else "View ride"
	body.visible = show_ride
	rider.ride_mower(show_ride)
	rider.position = Vector3(0, 0, .46) if show_ride else Vector3.ZERO
	camera.fov = 33. if show_ride else 26.
	rotate_view(0.)


func rotate_view(amount):
	spin += amount
	camera.position = Vector3(sin(spin) * 5., 2.28 if show_ride else 1.43, -cos(spin) * 5.)
	camera.look_at(Vector3(0, 1.01, 0))


func drag_view(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		drag = event.pressed
	if event is InputEventMouseMotion and drag:
		rotate_view(-.009 * event.relative.x)


func _process(dt):
	if rider and ui.page == "garage":
		rider.animate(dt, 0.)


func make_preview():
	preview = SubViewport.new()
	preview.size = Vector2i(664, 526)
	preview.own_world_3d = true
	preview.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	preview.msaa_3d = Viewport.MSAA_2X
	add_child(preview)
	var window = TextureRect.new()
	window.texture = preview.get_texture()
	window.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	window.size = Vector2(546, 431)
	window.position = Vector2(55, 143)
	window.gui_input.connect(drag_view)
	ui.panel.add_child(window)
	stage = Node3D.new()
	preview.add_child(stage)
	camera = Camera3D.new()
	stage.add_child(camera)
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("233838")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d7e8ef")
	env.ambient_light_energy = .58
	camera.environment = env
	for key in [true, false]:
		var lamp = DirectionalLight3D.new()
		lamp.rotation_degrees = Vector3(-48, 135, 0) if key else Vector3(-27, -45, 0)
		lamp.light_color = Color("ffe5c8") if key else Color("b8dfed")
		lamp.light_energy = 1.55 if key else 1.07
		lamp.shadow_enabled = key
		lamp.directional_shadow_max_distance = 9
		stage.add_child(lamp)
	Art.piece(stage, Vector3(0, -.21, 0), Vector3(36, .1, 36), "253b39")
	for tier in 3:
		Art.piece(
			stage,
			Vector3(0, -.14 + .053 * tier, 0),
			Vector3(3.26 - .053 * tier, .054, 3.26 - .053 * tier),
			["343d42", "d7a656", "57584f"][tier],
			"tube"
		)
	for i in 28:
		var angle = i * TAU / 28.
		Art.piece(stage, Vector3(sin(angle) * 1.42, -.004, cos(angle) * 1.42), Vector3(.104, .006, .027), "e6bd77").rotation.y = angle
	ride_root = Art.joint(stage, Vector3.ZERO)
	rider = preload("res://jimmy_visual.gd").new()
	stage.add_child(rider)
