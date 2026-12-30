extends Control

# The UI runs while the park is paused. All distances are fractions of the cast meter.
const IDS = ["boot", "bass", "catfish"]
const CATCHES = ["Work boot", "Largemouth bass", "Channel catfish"]
const BASE_KG = [0.6, 1.8, 4.5]
enum { AIM, FLIGHT, WAIT, BITE, REEL, LOST, LANDED }
var state = AIM
var elapsed = 0.0
var rod_load = 0.
var rod_rate = 0.
var ripple_time = 0.
var power = 0.0
var bite_time = 0.0
var zone = 0
var tension = 0.0
var progress = 0.0
var mass = 0.0
var game
var title
var hint
var key
var exit_label
var camera
var armed = false
var random = RandomNumberGenerator.new()
var street = false
var cast_time = 0.


func setup(world, on_road = false):
	game = world
	var ui = game.ui
	street = on_road
	if not street:
		game.press.move_to_pier()
	game.player.skin.hide()
	camera = Camera3D.new()
	game.add_child(camera)
	camera.position = game.player.position + Vector3.UP * 1.55
	camera.rotation = Vector3(-.29, PI, 0)
	camera.fov = 44
	camera.set_cull_mask_value(2, false)
	camera.make_current()
	key = Controls.hint("jump")
	ui.rect(self, 0, 0, 1280, 74, Color("0b2224ee"))
	ui.label(self, "FLOODED HIGHWAY    /    CATCH A BASS" if street else "GATOR CREEK    /    PIER FISHING", 48, 24, 19, ui.AMBER)
	exit_label = ui.label(self, "Start   Leave" if Controls.using_pad else "Esc   Leave", 1056, 24, 18)
	title = ui.label(self, "", 55, 526, 32, ui.CREAM, ui.serif)
	hint = ui.label(self, "", 56, 578, 19)
	change(AIM, "Choose your cast", "Press %s in a zone to cast. Wait for the float to dip." % key)


func finish():
	game.player.get_node("Pivot/Arm/Camera").make_current()
	game.player.skin.show()
	camera.queue_free()
	game.ui.fishing = null
	set_physics_process(false)
	if street:
		if state == LANDED and IDS[zone] == "bass":
			game.news.finish(cast_time)
		else:
			game.news.clear()
			game.ui.headlines("street_bass")
		return
	game.ui.resume()
	if state == LANDED and not IDS[zone] in game.articles:
		game.unlock(IDS[zone])


func change(next, words, tip):
	state = next
	elapsed = 0
	title.text = words
	hint.text = tip


func _physics_process(dt):
	var new_key = Controls.hint("jump")
	if new_key != key:
		hint.text = hint.text.replace(" " + key + " ", " " + new_key + " ")
		hint.text = hint.text.replace(" " + key + ".", " " + new_key + ".")
		key = new_key
	exit_label.text = "Start   Leave" if Controls.using_pad else "Esc   Leave"
	var held = Input.is_action_pressed("jump")
	# Ignore the button that selected the menu item.
	if not held:
		armed = true
	if armed:
		advance(dt, Input.is_action_just_pressed("jump"), held)
	queue_redraw()


func advance(dt, pressed, held):
	if street and state in [FLIGHT, WAIT, BITE, REEL]:
		cast_time += dt
	elapsed += dt
	ripple_time += dt
	var pull = 0.
	if state == REEL:
		pull = tension * (1. + .14 * sin(elapsed * 11))
	elif state == BITE:
		pull = .43 + .21 * sin(elapsed * 18.)
	elif state == FLIGHT:
		pull = -.72 * sin(elapsed * TAU / .55)
	var step = minf(dt, .033)
	rod_rate += (144. * (pull - rod_load) - 14. * rod_rate) * step
	rod_load += rod_rate * step
	match state:
		AIM:
			power = pingpong(elapsed * .62, 1.0)
			if pressed:
				cast_time = 0.
				zone = mini(2, int(power * 3))
				bite_time = 2.25 if street else random.randf_range(1.4, 3.6)
				mass = snappedf(BASE_KG[zone] * random.randf_range(.85, 1.65), .01)
				change(FLIGHT, "Casting…", CATCHES[zone])
		FLIGHT:
			if elapsed >= .55:
				change(WAIT, "Watch the float", "Wait for a bite before pressing %s." % key)
		WAIT:
			if elapsed >= bite_time:
				change(BITE, "Bite!", "Press %s now to set the hook!" % key)
			elif pressed:
				lose("Too soon. You pulled the bait away.")
		BITE:
			if elapsed > 1.4:
				lose("The bait is gone.")
			elif pressed:
				tension = .38
				progress = 0
				change(
					REEL,
					CATCHES[zone],
					"Hold %s to reel. Release to ease off. Keep tension in the green." % key
				)
		REEL:
			tension += dt * ((.36 + zone * .09 if held else -.52) + .18 * sin(elapsed * 4))
			if tension >= 1:
				lose("Line snapped!")
			elif tension <= 0:
				lose("Too much slack. It got away.")
			else:
				if held and tension >= .22 and tension <= .79:
					progress = minf(1, progress + dt / (1.4 + zone * .6))
				title.text = "%s    /    %d%% reeled in" % [CATCHES[zone], floori(progress * 100)]
				if progress >= 1:
					land()
		LOST, LANDED:
			if pressed and elapsed > .3:
				if state == LANDED and (IDS[zone] == "bass" if street else not IDS[zone] in game.articles):
					finish()
				else:
					change(
						AIM, "Choose your cast", "Press %s to cast in the highlighted zone." % key
					)


func lose(reason):
	change(LOST, reason, "Press %s to cast again." % key)


func land():
	var id = IDS[zone]
	if street:
		if id == "bass":
			change(LANDED, "Highway bass   /   %.2f kg" % mass, "Press %s to print your edition." % key)
		else:
			change(LANDED, CATCHES[zone], "Press %s to try again. Aim for the middle zone." % key)
		return
	var record = mass > game.records.get(id, 0.0)
	game.records[id] = maxf(mass, game.records.get(id, 0.0))
	var first = not id in game.articles
	if not first:
		game.save_game()
	change(
		LANDED,
		"%s   /   %.2f kg%s" % [CATCHES[zone], mass, "   •   New record" if record else ""],
		"Press %s to %s." % [key, "read tomorrow’s front page" if first else "cast again"]
	)


func _draw():
	var ui = game.ui
	var amber = ui.AMBER
	var cream = ui.CREAM
	var ink = ui.INK
	draw_rect(Rect2(0, 510, 1280, 210), Color("0b2224f5"))
	var handle = Vector2(1190, 520)
	var tip = Vector2(910. - 77. * rod_load, 191. + 98. * rod_load + sin(ripple_time * 3.) * 3.)
	if state == FLIGHT:
		tip.x += 105 * sin(elapsed / .55 * PI)
	var bend = Vector2(1065 + 87 * rod_load, 305 - 44 * rod_load)
	var previous = handle
	for n in range(1, 21):
		var f = n / 20.
		var point = handle.bezier_interpolate(Vector2(1141, 421), bend, tip, f)
		draw_line(previous, point, Color("201e18"), 13. - 9. * f, true)
		draw_line(previous, point, Color("99744b"), 6. - 4. * f, true)
		if n % 4 == 0:
			draw_arc(point, 6. - 2. * f, 0, TAU, 12, cream, 2., true)
		previous = point
	var bob = Vector2(635 + sin(elapsed * 2) * 9, 402 - power * 132 + sin(elapsed * 5) * 3)
	if state == FLIGHT:
		bob = (tip + Vector2(0, 93)).lerp(bob, elapsed / .55)
		bob.y -= 98 * sin(elapsed / .55 * PI)
	if state in [AIM, LOST, LANDED]:
		bob = tip + Vector2(-15, 144)
	elif state != FLIGHT:
		if state == BITE:
			bob.y += 35 + sin(elapsed * 19) * 6
		if state == REEL:
			bob += Vector2(sin(elapsed * 5) * 45, progress * 86)
		for i in 2:
			var f = fmod(elapsed * 1.3 + i * .5, 1.)
			draw_set_transform(bob, 0, Vector2(1, .26))
			draw_arc(Vector2.ZERO, 16 + f * 60, 0, TAU, 48, Color(cream, 1 - f), 3, true)
			draw_set_transform(Vector2.ZERO)
	var slack = 1. - clampf(rod_load * 1.6, 0., 1.)
	var line = PackedVector2Array([tip])
	for n in range(1, 17):
		var f = n / 16.
		line.append(
			tip.lerp(bob, f) + Vector2(sin(f * PI) * slack * 6., f * (1. - f) * slack * 105.)
		)
	draw_polyline(line, Color(cream, .85), 1.5, true)
	draw_circle(bob, 10, cream)
	draw_circle(bob - Vector2(0, 6), 9, Color("bd492d"))
	if state == REEL or state == BITE:
		draw_rect(Rect2(56, 640, 1168, 23), Color("a44a39"))
		draw_rect(Rect2(56 + 1168 * .22, 640, 1168 * .57, 23), Color("5cae87"))
		if state == BITE:
			draw_rect(Rect2(56, 640, 1168 * (1 - elapsed / 1.4), 23), amber)
		else:
			draw_rect(Rect2(52 + 1168 * tension, 632, 8, 39), cream)
	else:
		for i in 3:
			var chosen = i == (mini(2, int(power * 3)) if state == AIM else zone)
			var x = 56 + i * 389
			draw_rect(Rect2(x, 636, 384, 38), amber if chosen else Color("28514e"))
			var best = 0. if street else game.records.get(IDS[i], 0.)
			var score = "   /   %.2f kg" % best if best else ""
			draw_string(
				ui.sans,
				Vector2(x + 14, 661),
				CATCHES[i] + score,
				HORIZONTAL_ALIGNMENT_LEFT,
				360,
				17,
				ink if chosen else cream
			)
		if state == AIM:
			draw_rect(Rect2(52 + 1167 * power, 628, 7, 54), cream)
