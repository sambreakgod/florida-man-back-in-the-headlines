extends Node3D
# The park stays paused, like pier fishing. This camera follows a temporary
# ocean set, keeping the real player and all save coordinates inside the park.
const BUOYS = [Vector2(0., 7.), Vector2(-3., 18.), Vector2(2., 32.)]
const LIMIT = 23.
const HALF_GATE = 1.85
var game
var craft
var wheel
var jimmy
var camera
var label
var hint
var timer
var progress
var exit_label
var reason_text = ""
var gate = 0
var speed = 0.
var drift = 0.
var time = 0.
var failed = false
var running = false
var armed = false


func setup(world):
	game = world
	process_mode = Node.PROCESS_MODE_ALWAYS
	position = Vector3(0., 0., 220.)
	var water = ShaderMaterial.new()
	water.shader = preload("res://creek_water.gdshader")
	water.set_shader_parameter("waves", Art.grain)
	Art.piece(self, Vector3(0, -.1, -22), Vector3(230, .2, 195), "507778").material_override = water
	for i in BUOYS.size():
		var mark = BUOYS[i]
		for s in [-1, 1]:
			var pole = Vector3(mark.x + s * HALF_GATE, 0, -mark.y)
			Art.piece(self, pole, Vector3(.72, .76, .72), "d9522b", "egg")
			Art.piece(self, pole + Vector3.UP * .91, Vector3(.13, 1.76, .13), "f7db91", "tube")
			Art.piece(self, pole + Vector3(.35 * s, 1.6, 0), Vector3(.8, .45, .055), "e7562a")
		var text = Art.sign(self, Vector3(mark.x, 2.5, -mark.y), "LONDON" if i == 2 else str(i+1), .007)
		text.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	craft = Art.joint(self, Vector3.ZERO)
	wheel = Art.joint(craft, Vector3.UP * 1.25)
	for side in [-1, 1]:
		var rim = preload("res://news_art.gd").ring(wheel, Vector3(side * .85, 0, 0), 1.42)
		rim.scale.y = 2.4
		rim.rotation.z = PI / 2
		for i in 10:
			var a = i * TAU / 10
			var float_at = Vector3(side * .85, 1.33 * sin(a), 1.33 * cos(a))
			Art.piece(wheel, float_at, Vector3(.32, .44, .25),
				"ef5a29" if i % 2 else "fff2bd", "tube").rotation.x = -a
	for i in 28:
		var a = i * TAU / 28
		var rung = Vector3(0, 1.22 * sin(a), 1.22 * cos(a))
		Art.piece(wheel, rung, Vector3(1.76, .052, .13), "777672").rotation.x = -a
	jimmy = preload("res://jimmy_visual.gd").new()
	craft.add_child(jimmy)
	jimmy.clothes.wear(jimmy, game.crazy.look)
	jimmy.position.y = .07
	camera = Camera3D.new()
	add_child(camera)
	camera.fov = 55
	camera.make_current()
	var ui = game.ui
	ui.rect(ui.panel, 0, 0, 1280, 83, ui.INK)
	ui.label(ui.panel, "LONDON CALLING", 38, 24, 23, ui.AMBER)
	label = ui.label(ui.panel, "", 406, 27, 19)
	timer = ui.label(ui.panel, "", 855, 27, 19, ui.AMBER)
	exit_label = ui.label(ui.panel, "", 1111, 27, 17)
	progress = ui.rect(ui.panel, 0, 80, 1, 4, ui.AMBER)
	ui.rect(ui.panel, 0, 637, 1280, 83, ui.INK)
	hint = ui.label(ui.panel, "", 38, 664, 19)
	reset()


func reset():
	craft.position = Vector3.ZERO
	wheel.rotation.x = 0.
	gate = 0
	speed = 0.
	drift = 0.
	time = 0.
	failed = false
	running = false
	armed = false
	display(0.)


func fail(reason):
	reason_text = reason
	failed = true
	running = false
	game.audio.cue("splash")
	hint.text = reason + "    /    " + Controls.hint("jump") + "   Retry"


func _physics_process(dt):
	exit_label.text = "Start   Leave" if Controls.using_pad else "Esc   Leave"
	if failed:
		hint.text = reason_text + "    /    " + Controls.hint("jump") + "   Retry"
		if Input.is_action_just_pressed("jump"):
			reset()
		return
	var throttle = Input.get_action_strength("forward")
	var steer = Input.get_axis("left", "right")
	if not armed:
		armed = throttle < .1
		return
	advance(dt, throttle, steer)


func advance(dt, throttle, steer):
	if failed or gate >= BUOYS.size():
		return
	if throttle > .1:
		running = true
	if running:
		time += dt
		if time > LIMIT:
			fail("The tide beat you.")
			return
		speed = move_toward(speed, throttle * 3.7, dt * 4.5)
		drift = move_toward(drift, steer * 3.3 + .43 * sin(time * 1.8), dt * 9.)
		craft.position.x = clampf(craft.position.x + drift * dt, -6.5, 6.5)
		craft.position.z -= speed * dt
		wheel.rotation.x -= speed * dt / 1.22
		var next = BUOYS[gate]
		if -craft.position.z >= next.y:
			if absf(craft.position.x - next.x) > HALF_GATE:
				fail("Missed buoy gate %d." % (gate + 1))
				return
			game.audio.cue("splash")
			gate += 1
			if gate == BUOYS.size():
				leave(true)
				return
	display(dt)


func display(dt):
	craft.position.y = .1 + .055 * sin(time * 4.)
	craft.rotation.z = -.037 * drift
	jimmy.animate(dt, speed)
	camera.position = craft.position + Vector3(1.3, 3.75, 5.4)
	camera.look_at(craft.global_position + Vector3(0, .87, -2.5))
	var gap = BUOYS[gate].x - craft.position.x
	var direction = "Straight" if absf(gap) < 1.25 else ("Left" if gap < 0 else "Right")
	label.text = "Gate %d / 3     •     %s     •     %d m" % [gate + 1, direction,
		ceili(BUOYS[gate].y + craft.position.z)]
	timer.text = "%.1f s" % (LIMIT - time)
	progress.size.x = 1280 * clampf(-craft.position.z / BUOYS.back().y, 0., 1.)
	hint.text = "Hold %s to run. Steer with %s and %s. Pass between the flags." % [
		Controls.hint("forward"), Controls.hint("left"), Controls.hint("right")]


func leave(won = false):
	set_physics_process(false)
	game.player.get_node("Pivot/Arm/Camera").make_current()
	game.ui.crossing = null
	if won:
		game.news.finish(time)
	else:
		game.news.clear()
		game.ui.headlines("crossing")
