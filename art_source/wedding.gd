extends SceneTree
# Replay with the usual chase camera, driving and braking via input actions.
# Run with --fixed-fps 15 from pc on a graphical display.


func _initialize():
	run.call_deferred()


func run():
	seed(44)
	var game = load("res://game.tscn").instantiate()
	root.add_child(game)
	game.SAVE = "user://wedding_preview.cfg"
	game.start(false)
	root.size = Vector2i(800, 450)
	game.ui.pause_game()
	game.ui.change_outfit()
	game.ui.ride(true)
	var folder = "/tmp/gator-wedding/"
	DirAccess.make_dir_recursive_absolute(folder)
	Input.action_press("forward")
	for frame in 132:
		if game.player.vehicle.position.x > 10.5 and Input.is_action_pressed("forward"):
			Input.action_release("forward")
			Input.action_press("jump")
		if frame == 95:
			Input.action_release("jump")
			game.ui.book()
			game.ui.print_run()
			print("Wedding run scored ", game.crazy.last.score)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(folder + "%03d.png" % frame)
	# The paper pauses the park. Retire dummy audio streams before freeing it.
	for channel in game.audio.channels + [game.audio.engine]:
		channel.stop()
		channel.stream = null
	for i in 8:
		OS.delay_msec(32)
		await process_frame
	game.queue_free()
	await process_frame
	quit()
