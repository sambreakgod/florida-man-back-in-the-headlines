extends SceneTree


# From pc: godot --headless --script "$PWD/../art_source/bake.gd"
func save(img, id):
	img.generate_mipmaps()
	var err = ResourceSaver.save(
		ImageTexture.create_from_image(img),
		"res://media/" + id + ".res",
		ResourceSaver.FLAG_COMPRESS
	)
	assert(err == OK)


func tile(img):
	img.resize(544, 544, Image.INTERPOLATE_LANCZOS)
	for i in 544:
		for j in 32:
			var t = smoothstep(0, 32, j)
			img.set_pixel(j, i, img.get_pixel(512 + j, i).lerp(img.get_pixel(j, i), t))
	for i in 512:
		for j in 32:
			img.set_pixel(
				i, j, img.get_pixel(i, 512 + j).lerp(img.get_pixel(i, j), smoothstep(0, 32, j))
			)
	img.crop(512, 512)


func _initialize():
	var base = ProjectSettings.globalize_path("res://") + "../art_source/"
	var atlas = Image.load_from_file(base + "ground.png")
	for i in 4:
		var img = atlas.get_region(Rect2i(627 * (i % 2) + 7, 627 * (i / 2) + 7, 613, 613))
		tile(img)
		var id = ["sand", "lawn", "asphalt", "oxide"][i]
		save(img, id)
		img.bump_map_to_normal_map(1.7)
		save(img, id + "_n")
	atlas = Image.load_from_file(base + "housing.png")
	for i in 4:
		var img = atlas.get_region(Rect2i(627 * (i % 2) + 3, 627 * (i / 2) + 3, 621, 621))
		if i == 0:
			save(img, "window")
			continue
		tile(img)
		var id = ["", "boards", "tin", "cement"][i]
		save(img, id)
		img.bump_map_to_normal_map(1.45)
		save(img, id + "_n")
	atlas = Image.load_from_file(base + "trees.png")
	var cuts = {
		"oak": Rect2i(0, 0, 745, 665),
		"cypress": Rect2i(749, 0, 505, 660),
		"palm": Rect2i(0, 735, 676, 458),
		"tuft": Rect2i(693, 670, 561, 584)
	}
	for id in cuts:
		var img = atlas.get_region(cuts[id])
		img.fix_alpha_edges()
		save(img, id)
	save(Image.load_from_file(base + "sky.png"), "sky")
	quit()
