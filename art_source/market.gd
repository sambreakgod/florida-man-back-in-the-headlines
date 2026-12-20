extends SceneTree
# Swap meet at sunset, using the player camera and scripted inputs.
# Run with --fixed-fps 15 from pc on a graphical display.


func _initialize():
	run.call_deferred()


func run():
	seed(44)
	var game = load("res://game.tscn").instantiate()
	root.add_child(game)
	game.SAVE = "user://market_preview.cfg"
	game.start(false)
	root.size = Vector2i(800, 450)
	game.ui.pause_game()
	game.weather.hour = 18.37
	game.ui.visit_market()
	var folder = "/tmp/gator-market/"
	DirAccess.make_dir_recursive_absolute(folder)
	for frame in 132:
		if frame == 12:
			Input.action_press("use")
		if frame == 13:
			Input.action_release("use")
		if frame == 31:
			Input.action_press("toss")
		if frame == 32:
			Input.action_release("toss")
		if frame >= 36 and frame < 52:
			game.player.orbit(Vector2(.012, -.015) / game.get_node("/root/Controls").sensitivity)
		if frame == 92:
			game.ui.book()
			game.ui.print_run()
			print("Swap meet ", game.crazy.last)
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
