extends SceneTree
# Two consecutive garage runs with the regular camera and scripted controls.
# Run from pc with --fixed-fps 15 and a graphical display.


func _initialize():
	run.call_deferred()


func showroom(ui, ride, outfit, pad):
	ui.pause_game()
	ui.open_garage()
	var garage = ui.garage
	garage.pick("ride", ride)
	garage.pick("look", outfit)
	garage.pick("pad", pad)
	return garage


func run():
	seed(44)
	var game = load("res://game.tscn").instantiate()
	root.add_child(game)
	game.SAVE = "user://garage_preview.cfg"
	game.start(false)
	root.size = Vector2i(800, 450)
	var ui = game.ui
	var garage = showroom(ui, "rocket", "chicken", "Chapel")
	var folder = "/tmp/gator-garage/"
	DirAccess.make_dir_recursive_absolute(folder)
	await RenderingServer.frame_post_draw
	for frame in 183:
		if frame < 24:
			garage.rotate_view(-.047)
		if frame == 24 or frame == 122:
			garage.apply(true)
		if frame == 29 or frame == 126:
			Input.action_press("toss")
		if frame == 30 or frame == 127:
			Input.action_release("toss")
		if frame > 55 and frame < 97 and game.player.vehicle.position.x >= 8.:
			Input.action_press("jump")
		if frame == 97:
			Input.action_release("jump")
			print("Chapel ", game.crazy.score(), " ", game.crazy.matches)
			game.player.vehicle.exit()
			garage = showroom(ui, "throne", "king", "Poolside")
		if frame >= 97 and frame < 122:
			garage.rotate_view(.056)
		if frame == 151:
			ui.book()
			ui.print_run()
			print("Poolside ", game.crazy.last)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(folder + "%03d.png" % frame)
	for channel in game.audio.channels + [game.audio.engine]:
		channel.stop()
		channel.stream = null
	for i in 8:
		OS.delay_msec(32)
		await process_frame
	game.queue_free()
	await process_frame
	quit()
