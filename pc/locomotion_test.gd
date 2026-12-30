extends SceneTree
# Run independently of the much larger park scenario:
# godot --headless --fixed-fps 60 --script res://locomotion_test.gd
var failures = 0
var passed = 0
var game
var player


func _initialize():
	call_deferred("run_tests")


func check(condition: bool, label: String):
	if condition:
		passed += 1
		print("PASS ", label)
	else:
		failures += 1
		push_error("FAIL " + label)


func ticks(n: int):
	for i in n:
		await physics_frame


func run_tests():
	RenderingServer.render_loop_enabled = false
	seed(317)
	game = load("res://game.tscn").instantiate()
	game.SAVE = "user://phase13-locomotion-test.cfg"
	root.add_child(game)
	game.start(false)
	player = game.player
	var skin = player.skin
	# Long unobstructed lane, facing +Z. Use actual physics/controller inputs.
	player.position = Vector3(27, .12, -12)
	player.yaw = PI
	player.pivot.rotation.y = PI
	player.facing = Vector3.BACK
	player.skin.rotation.y = PI
	await ticks(20)
	Input.action_press("slow")
	Input.action_press("forward")
	var steps = 0
	var corrected = 0
	var worst_correction = 0.0
	var max_walk_mix = 0.0
	var raw_slide = 0.0
	var residual_slide = 0.0
	var begin = player.position
	for i in 150:
		await ticks(1)
		if skin.footfall:
			steps += 1
		for amount in skin.feet.correction:
			if amount > .003:
				corrected += 1
			worst_correction = maxf(worst_correction, amount)
		max_walk_mix = maxf(max_walk_mix, skin.mix)
		for side in 2:
			raw_slide += skin.feet.raw_slide[side]
			residual_slide += skin.feet.residual_slide[side]
	check(player.position.distance_to(begin) > 3., "slow walk moves the real capsule")
	check(max_walk_mix < .05, "slow walk never blends in the drunken run")
	check(steps >= 4 and steps <= 12, "walking has distinct foot contacts")
	print("Walk samples corrected: ", corrected, "; maximum ankle correction: ", worst_correction)
	check(corrected >= 30, "world-space stance solver is active")
	check(worst_correction < .27, "ankle correction remains bounded")
	print("Planted ankle horizontal error: ", raw_slide, " before, ", residual_slide, " after correction")
	check(raw_slide > .01 and residual_slide < raw_slide * .85, "foot planting reduces horizontal error")
	Input.action_release("slow")
	await ticks(35)
	check(skin.mix > .9, "jog blends into original run")
	var jog_mix = skin.mix
	var old_run_time = skin.run_time
	Input.action_press("run")
	await ticks(20)
	check(skin.mix >= jog_mix - .01 and skin.run_time != old_run_time, "sprint keeps advancing the imported clip")
	Input.action_release("run")
	Input.action_release("forward")
	await ticks(45)
	check(skin.mix == 0. and not skin.footfall, "idle stops run blend and footsteps")
	var stopped_phase = skin.run_time
	await ticks(25)
	check(is_equal_approx(stopped_phase, skin.run_time), "idle does not advance hidden clip")
	Input.action_press("forward")
	Input.action_press("duck")
	await ticks(35)
	check(skin.mix == 0. and player.crouched, "crouch keeps procedural locomotion")
	Input.action_release("duck")
	await ticks(15)
	Input.action_press("jump")
	await ticks(5)
	Input.action_release("jump")
	check(not player.is_on_floor() and not skin.footfall, "airborne steps are silent")
	check(not skin.feet.planted[0] and not skin.feet.planted[1], "jump releases both foot locks")
	Input.action_release("forward")
	await ticks(75)
	check(player.is_on_floor(), "jump lands normally")
	# A rapid turn cannot leave the old stance attached to scenery.
	Input.action_press("slow")
	Input.action_press("forward")
	await ticks(25)
	Input.action_release("forward")
	Input.action_press("back")
	await ticks(2)
	check(not skin.feet.planted[0] and not skin.feet.planted[1], "sharp reversal releases locks")
	Input.action_release("back")
	Input.action_release("slow")
	await ticks(20)
	check(player.stamina > 0., "animation changes do not consume extra stamina")
	# Match the park suite's dummy-mixer cleanup to retire footstep playback.
	game.set_physics_process(false)
	player.set_physics_process(false)
	for channel in game.audio.channels + [game.audio.engine]:
		channel.stop()
		channel.stream = null
	for i in 8:
		OS.delay_msec(32)
		await ticks(1)
	game.queue_free()
	await ticks(8)
	print(passed, " passed; ", failures, " failed")
	quit(1 if failures else 0)
